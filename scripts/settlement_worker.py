"""Turns validator tap events into trips, fares, credit and fraud flags.

The ESP32 firmware and mock_validator.py both push raw taps to
/validators/{id}/events. Nothing else in the system reads them, so without this
worker no trip is ever written and no fare is ever charged.

It implements four things the hardware cannot decide on its own:

  * Two-step tracking  - entry tap opens a trip, exit tap closes and prices it.
  * Smart fare credit  - a Rs 100 advance rather than stranding a passenger
                         whose balance ran out. Repay Rs 102 within 60 days.
  * Anti-fraud         - missing tap-out, rapid re-tap, card sharing.
  * Forgot to tap out  - infer the exit stop from the bus's GPS trail and close
                         the trip, instead of leaving it open forever.

Run it alongside the mock validator:

    cd scripts && .venv/bin/python settlement_worker.py

In production this belongs in a Cloud Function triggered on event write, not a
laptop process holding an admin key.
"""

import os
import signal
import sys
import threading
import time
import uuid

import firebase_admin
from firebase_admin import credentials, db

from fare import fare_for_trip, haversine_km

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
DATABASE_URL = "https://loldk-bd348-default-rtdb.firebaseio.com/"

VALIDATOR_IDS = ["val_001"]

# ------------------------------------------------------------------ policy

CREDIT_LIMIT = 100.0        # Rs advanced when the balance cannot cover a fare
CREDIT_REPAY_AMOUNT = 102.0  # Rs owed back
CREDIT_REPAY_DAYS = 60

# A wallet may not hold more than this until the holder's identity is verified.
# Mirrors KycLimits in the Flutter app, but enforced HERE, server-side, so a
# client cannot lift its own cap. Balance only ever moves through this worker.
UNVERIFIED_BALANCE_CAP = 2000.0
VERIFIED_BALANCE_CAP = 100000.0

# A second tap from the same card inside this window is a bounce (the reader
# double-read) or someone trying to game entry, not a real journey.
RAPID_RETAP_SECONDS = 20

# A trip still open this long after tap-in gets auto-closed from the bus's GPS
# trail. Kept short so it is demonstrable on stage; a real deployment would use
# hours, or close the trip when the bus reaches its terminus.
ABANDONED_TRIP_SECONDS = 180
SWEEP_INTERVAL_SECONDS = 30


def now_ms():
    return int(time.time() * 1000)


def init_firebase():
    cred_path = os.path.join(SCRIPT_DIR, "serviceAccountKey.json")
    if not os.path.exists(cred_path):
        sys.exit(f"Missing {cred_path} - download it from the Firebase console.")
    cred = credentials.Certificate(cred_path)
    firebase_admin.initialize_app(cred, {"databaseURL": DATABASE_URL})


class Settler:
    def __init__(self, validator_id):
        self.validator_id = validator_id
        self.events_ref = db.reference(f"/validators/{validator_id}/events")
        # Stops and routes are seeded once and effectively static; caching them
        # keeps each tap from costing two extra round trips.
        self.stops = db.reference("/stops").get() or {}
        self.routes = db.reference("/routes").get() or {}
        print(f"[{validator_id}] loaded {len(self.stops)} stops, "
              f"{len(self.routes)} routes")

    # ---------------------------------------------------------------- helpers

    def _stop(self, stop_id):
        return self.stops.get(stop_id) or {}

    def _tap_event(self, event):
        """Shapes a raw tap into the TapEvent the Dart model expects."""
        stop = self._stop(event.get("stopId"))
        return {
            "stopId": event.get("stopId") or "unknown",
            "stopName": stop.get("name", "Unknown"),
            "stopNameNe": stop.get("nameNe", "अज्ञात"),
            "lat": event["lat"],
            "lng": event["lng"],
            # The firmware sends millis() (uptime), not wall-clock time, so its
            # `ts` is unusable. Stamp arrival time instead.
            "timestamp": now_ms(),
        }

    def _trips_for_card(self, card_uid):
        return (
            db.reference("/trips")
            .order_by_child("cardUid")
            .equal_to(card_uid)
            .get()
            or {}
        )

    def _active_trip_for_card(self, card_uid):
        active = [
            (tid, t)
            for tid, t in self._trips_for_card(card_uid).items()
            if t.get("status") == "active"
        ]
        if not active:
            return None, None
        # Most recent, in case an older trip was never closed.
        active.sort(key=lambda kv: kv[1].get("createdAt", 0))
        return active[-1]

    def _raise_alert(self, kind, card_uid, detail, **extra):
        """Anti-fraud findings go to the operator dashboard, not just stdout."""
        db.reference("/alerts/fraud").push(
            {
                "kind": kind,
                "cardUid": card_uid,
                "detail": detail,
                "timestamp": now_ms(),
                "status": "open",
                **extra,
            }
        )
        print(f"  ⚠ FRAUD [{kind}] {card_uid}: {detail}")

    def _write_trip(self, trip_id, owner_uid, obj):
        """Writes a new trip to the global ledger AND the owner's private mirror.

        Passengers are denied /trips by the security rules and read only
        /user_trips/<their-uid>, so each of a user's trips has to be fanned out
        to their mirror here — otherwise their history would be empty.
        """
        db.reference(f"/trips/{trip_id}").set(obj)
        if owner_uid:
            db.reference(f"/user_trips/{owner_uid}/{trip_id}").set(
                dict(obj, id=trip_id)
            )

    def _update_trip(self, trip_id, owner_uid, updates):
        """Applies the same update to the global ledger and the owner's mirror."""
        db.reference(f"/trips/{trip_id}").update(updates)
        if owner_uid:
            db.reference(f"/user_trips/{owner_uid}/{trip_id}").update(updates)

    # ------------------------------------------------------------ anti-fraud

    def _check_rapid_retap(self, card_uid, trip):
        """Same card tapped again within seconds of its last tap."""
        last = trip.get("tapIn", {}).get("timestamp", 0)
        gap_s = (now_ms() - last) / 1000
        if gap_s < RAPID_RETAP_SECONDS:
            self._raise_alert(
                "rapid_retap",
                card_uid,
                f"Tapped again {gap_s:.0f}s after boarding",
                tripId=trip.get("id", ""),
            )
            return True
        return False

    def _check_card_sharing(self, card_uid, trip, event):
        """One card, an open trip on one bus, now tapping on a different bus.

        A card cannot be on two buses at once, so someone is passing it around.
        """
        open_bus = trip.get("busId")
        this_bus = event.get("busId")
        if open_bus and this_bus and open_bus != this_bus:
            self._raise_alert(
                "card_shared",
                card_uid,
                f"Open trip on {open_bus} but tapped on {this_bus}",
                tripId=trip.get("id", ""),
            )
            return True
        return False

    # ----------------------------------------------------------------- taps

    def _handle_tap_in(self, card, card_uid, event):
        if card.get("suspendedForCredit"):
            print(f"  ! {card_uid} suspended for unpaid credit; ride refused")
            return

        existing_id, existing = self._active_trip_for_card(card_uid)
        if existing_id:
            existing = dict(existing, id=existing_id)
            # An open trip plus another tap_in is one of two frauds, or simply
            # a passenger who forgot to tap out on a previous ride.
            if self._check_card_sharing(card_uid, existing, event):
                return
            if self._check_rapid_retap(card_uid, existing):
                return
            print(f"  ! {card_uid} already riding (trip {existing_id[:8]}); "
                  f"closing it as abandoned first")
            self._close_abandoned(existing_id, existing)

        trip_id = str(uuid.uuid4())
        tap_in = self._tap_event(event)
        self._write_trip(
            trip_id,
            card["ownerUid"],
            {
                "userId": card["ownerUid"],
                "cardUid": card_uid,
                "busId": event.get("busId", "unknown"),
                "tapIn": tap_in,
                "status": "active",
                "createdAt": tap_in["timestamp"],
                "flags": [],
            },
        )
        print(f"  + trip {trip_id[:8]} started at {tap_in['stopName']}")

    def _handle_tap_out(self, card, card_uid, event):
        trip_id, trip = self._active_trip_for_card(card_uid)
        if not trip_id:
            self._raise_alert(
                "exit_without_entry",
                card_uid,
                "Tapped out with no open trip",
            )
            return

        # An exit tap seconds after boarding is a reader bounce, not a journey.
        if self._check_rapid_retap(card_uid, dict(trip, id=trip_id)):
            return

        tap_out = self._tap_event(event)
        self._settle(trip_id, trip, card, card_uid, tap_out, estimated=False)

    # ------------------------------------------------------------- settling

    def _settle(self, trip_id, trip, card, card_uid, tap_out, estimated):
        """Prices a trip, charges it, and closes it."""
        tap_in = trip["tapIn"]
        user_type = card.get("type", "regular")
        owner_uid = trip.get("userId") or card.get("ownerUid")

        # A student/senior concession only applies once the holder's identity is
        # verified. Registering as a student is not enough — otherwise anyone
        # would ride at half price by picking "student" at sign-up. The gate is
        # enforced here, server-side, where the client cannot reach it.
        user = db.reference(f"/users/{owner_uid}").get() or {}
        concession_allowed = user.get("kycStatus") == "verified"

        distance_km, _raw, fare, _route = fare_for_trip(
            self.stops, self.routes,
            tap_in["stopId"], tap_out["stopId"],
            tap_in, tap_out,
            user_type=user_type,
            concession_allowed=concession_allowed,
        )

        charged, credit_used, balance = self._charge(owner_uid, fare)

        flags = list(trip.get("flags") or [])
        if estimated:
            flags.append("missing_tap_out")

        status = "incomplete" if estimated else "completed"
        if not charged:
            # The fare outran both the balance and the credit limit. The trip
            # physically happened, so record it rather than hiding the shortfall.
            status = "flagged"
            flags.append("unpaid")

        self._update_trip(
            trip_id,
            owner_uid,
            {
                "tapOut": tap_out,
                "distanceKm": distance_km,
                "fare": fare,
                "status": status,
                "completedAt": tap_out["timestamp"],
                "exitEstimated": estimated,
                "creditUsed": credit_used,
                "flags": flags,
            },
        )

        note = ""
        if estimated:
            note += "  (EXIT ESTIMATED)"
        if credit_used:
            note += f"  (CREDIT रु {credit_used:.0f})"
        if not charged:
            note += "  (UNPAID)"

        print(
            f"  - trip {trip_id[:8]} {tap_in['stopName']} -> "
            f"{tap_out['stopName']}  {distance_km:.2f}km  रु {fare:.0f}  "
            f"balance रु {balance:.0f}{note}"
        )

        if estimated:
            self._raise_alert(
                "missing_tap_out",
                card_uid,
                f"No exit tap; exit inferred as {tap_out['stopName']}",
                tripId=trip_id,
            )

    def _charge(self, user_uid, fare):
        """Deducts the fare, drawing on emergency credit if the balance is short.

        Returns (charged, credit_used, new_balance). Runs as a transaction on
        the whole user record, so a concurrent top-up from the app cannot race
        the deduction.
        """
        outcome = {}

        def txn(user):
            if user is None:
                return user
            balance = float(user.get("balance") or 0)
            outstanding = float(user.get("outstandingCredit") or 0)

            if balance >= fare:
                user["balance"] = balance - fare
                outcome.update(charged=True, credit_used=0.0,
                               balance=user["balance"])
                return user

            # Short. Advance credit — but only to a KYC-verified passenger. You
            # cannot lend money to an account whose holder you have not
            # identified; that is the entire reason verification exists here.
            verified = user.get("kycStatus") == "verified"
            shortfall = fare - balance
            headroom = CREDIT_LIMIT - outstanding

            if not verified or shortfall > headroom:
                outcome.update(charged=False, credit_used=0.0, balance=balance,
                               reason="unverified" if not verified else "limit")
                return user  # leave balance untouched; trip is flagged unpaid

            user["balance"] = 0.0
            user["outstandingCredit"] = outstanding + shortfall
            if not user.get("creditDueAt"):
                user["creditDueAt"] = now_ms() + CREDIT_REPAY_DAYS * 86400_000
            outcome.update(charged=True, credit_used=shortfall, balance=0.0)
            return user

        db.reference(f"/users/{user_uid}").transaction(txn)
        return (
            outcome.get("charged", False),
            outcome.get("credit_used", 0.0),
            outcome.get("balance", 0.0),
        )

    # ------------------------------------------------- forgot to tap out

    def _infer_exit_stop(self, trip):
        """Best guess at where a passenger got off, from the bus's last position.

        Not a measurement — the trip is marked `exitEstimated` and flagged so an
        operator can see the fare was inferred, not observed.
        """
        bus_id = trip.get("busId")
        bus = db.reference(f"/buses/{bus_id}").get() or {}
        loc = bus.get("location") or {}
        lat, lng = loc.get("lat"), loc.get("lng")
        if lat is None or lng is None:
            return None

        nearest, best = None, None
        for stop_id, stop in self.stops.items():
            d = haversine_km(lat, lng, stop["lat"], stop["lng"])
            if best is None or d < best:
                nearest, best = stop_id, d

        if nearest is None:
            return None
        stop = self.stops[nearest]
        return {
            "stopId": nearest,
            "stopName": stop["name"],
            "stopNameNe": stop["nameNe"],
            "lat": stop["lat"],
            "lng": stop["lng"],
            "timestamp": now_ms(),
        }

    def _close_abandoned(self, trip_id, trip):
        card_uid = trip["cardUid"]
        card = db.reference(f"/cards/{card_uid}").get() or {}
        tap_out = self._infer_exit_stop(trip)

        if tap_out is None:
            # No GPS to infer from: close it out at the boarding stop so the
            # passenger is not billed for a journey we cannot substantiate.
            tap_out = dict(trip["tapIn"], timestamp=now_ms())

        self._settle(trip_id, trip, card, card_uid, tap_out, estimated=True)

    def sweep_abandoned(self):
        """Closes trips whose passenger never tapped out."""
        cutoff = now_ms() - ABANDONED_TRIP_SECONDS * 1000
        trips = db.reference("/trips").order_by_child("status") \
                  .equal_to("active").get() or {}

        for trip_id, trip in trips.items():
            if trip.get("createdAt", 0) > cutoff:
                continue
            print(f"  ⏱ trip {trip_id[:8]} abandoned; inferring exit")
            try:
                self._close_abandoned(trip_id, trip)
            except Exception as exc:
                print(f"  ! could not close {trip_id[:8]}: {exc}")

    # ---------------------------------------------------------------- dispatch

    def handle(self, event_key, event):
        if not isinstance(event, dict) or event.get("processed"):
            return
        if "uid" not in event or "event" not in event:
            return

        card_uid = event["uid"]
        card = db.reference(f"/cards/{card_uid}").get()

        if not card or not card.get("ownerUid"):
            self._raise_alert(
                "unknown_card", card_uid, "Tapped but linked to no user"
            )
        elif card.get("status") != "active":
            print(f"  ! card {card_uid} is {card.get('status')}; ignoring")
        elif event["event"] == "tap_in":
            self._handle_tap_in(card, card_uid, event)
        elif event["event"] == "tap_out":
            self._handle_tap_out(card, card_uid, event)
        else:
            print(f"  ! unknown event type {event['event']!r}; ignoring")

        # Mark handled so a restart does not replay the whole event log.
        self.events_ref.child(event_key).update({"processed": True})

    def on_stream(self, message):
        path, data = message.path, message.data
        try:
            if path == "/":
                # Initial snapshot, or a wholesale overwrite: every child at once.
                for key, event in (data or {}).items():
                    self.handle(key, event)
            elif path.count("/") == 1:
                self.handle(path.strip("/"), data)
        except Exception as exc:  # keep the stream alive through a bad event
            print(f"  ! error handling {path}: {exc}")

    def listen(self):
        return self.events_ref.listen(self.on_stream)


class WalletProcessor:
    """Applies passenger top-up and repay requests to their balance.

    Clients can no longer write /users/<uid>/balance (the rules forbid it), so
    money only ever moves through here. Each request is applied exactly once,
    inside a transaction that cannot race a concurrent fare deduction, and then
    marked processed so a restart does not replay it.

    In production the top-up step would confirm the payment with the eSewa /
    Khalti server before crediting; here the mock payment is trusted, but the
    KYC balance cap is still enforced so an unverified wallet cannot be inflated
    past its limit — the client-side cap in the app is now backed by a real one.
    """

    def __init__(self):
        self.ref = db.reference("/wallet_requests")

    @staticmethod
    def _cap_for(user):
        verified = user.get("kycStatus") == "verified"
        return VERIFIED_BALANCE_CAP if verified else UNVERIFIED_BALANCE_CAP

    def _process(self, uid, req_id, req):
        if not isinstance(req, dict) or req.get("processed"):
            return
        req_ref = self.ref.child(uid).child(req_id)
        req_type = req.get("type")
        if req_type == "topup":
            self._topup(uid, float(req.get("amount") or 0), req_ref)
        elif req_type == "repay":
            self._repay(uid, req_ref)
        else:
            req_ref.update({"processed": True, "status": "rejected",
                            "reason": "unknown type", "processedAt": now_ms()})

    def _topup(self, uid, amount, req_ref):
        outcome = {}

        def txn(user):
            if user is None:
                return user  # no such user: abort
            balance = float(user.get("balance") or 0)
            cap = self._cap_for(user)
            if amount <= 0 or balance + amount > cap:
                outcome.update(status="rejected", reason="cap", balance=balance)
                return user  # unchanged
            user["balance"] = balance + amount
            outcome.update(status="applied", balance=user["balance"])
            return user

        db.reference(f"/users/{uid}").transaction(txn)
        req_ref.update({
            "processed": True,
            "status": outcome.get("status", "rejected"),
            "reason": outcome.get("reason"),
            "appliedBalance": outcome.get("balance"),
            "processedAt": now_ms(),
        })
        print(f"  ₹ topup {uid[:8]} +{amount:.0f} -> {outcome.get('status')}")

    def _repay(self, uid, req_ref):
        outcome = {}

        def txn(user):
            if user is None:
                return user
            outstanding = float(user.get("outstandingCredit") or 0)
            if outstanding <= 0:
                outcome.update(status="rejected", reason="nothing owed")
                return user
            owed = outstanding * (CREDIT_REPAY_AMOUNT / CREDIT_LIMIT)
            balance = float(user.get("balance") or 0)
            if balance < owed:
                outcome.update(status="rejected", reason="insufficient balance")
                return user
            user["balance"] = balance - owed
            user["outstandingCredit"] = 0
            user["creditDueAt"] = None
            user["suspended"] = False
            outcome.update(status="applied", balance=user["balance"],
                           cards=user.get("cardUids") or [])
            return user

        db.reference(f"/users/{uid}").transaction(txn)
        if outcome.get("status") == "applied":
            # Un-suspend the cards the credit sweep locked.
            for card_uid in outcome.get("cards", []):
                db.reference(f"/cards/{card_uid}").update(
                    {"suspendedForCredit": False}
                )
        req_ref.update({
            "processed": True,
            "status": outcome.get("status", "rejected"),
            "reason": outcome.get("reason"),
            "appliedBalance": outcome.get("balance"),
            "processedAt": now_ms(),
        })
        print(f"  ₹ repay {uid[:8]} -> {outcome.get('status')}")

    def on_stream(self, message):
        data = message.data
        try:
            if message.path == "/":
                # Initial snapshot / wholesale overwrite: {uid: {reqId: req}}.
                for uid, reqs in (data or {}).items():
                    for req_id, req in (reqs or {}).items():
                        self._process(uid, req_id, req)
                return
            parts = message.path.strip("/").split("/")
            if len(parts) == 2:
                # A single request was pushed: /uid/reqId.
                self._process(parts[0], parts[1], data)
            elif len(parts) == 1 and isinstance(data, dict):
                # A user's whole subtree arrived at once.
                for req_id, req in data.items():
                    self._process(parts[0], req_id, req)
            # Deeper paths are our own processed/status writes; ignore them.
        except Exception as exc:  # keep the stream alive through a bad request
            print(f"  ! wallet error {message.path}: {exc}")

    def listen(self):
        return self.ref.listen(self.on_stream)


def suspend_overdue_credit():
    """Suspends cards whose emergency credit went unpaid past its due date."""
    users = db.reference("/users").get() or {}
    for uid, user in users.items():
        outstanding = float(user.get("outstandingCredit") or 0)
        due = user.get("creditDueAt")
        if outstanding <= 0 or not due or now_ms() < due:
            continue
        if user.get("suspended"):
            continue

        db.reference(f"/users/{uid}").update({"suspended": True})
        for card_uid in (user.get("cardUids") or []):
            db.reference(f"/cards/{card_uid}").update(
                {"suspendedForCredit": True}
            )
        print(f"  ⛔ {user.get('name', uid)} suspended: रु {outstanding:.0f} "
              f"credit unpaid past due")


def main():
    init_firebase()
    print("🚌 Janyatra Settlement Worker")
    print(f"   credit limit रु {CREDIT_LIMIT:.0f} · repay रु "
          f"{CREDIT_REPAY_AMOUNT:.0f} in {CREDIT_REPAY_DAYS} days")
    print(f"   abandoned trips closed after {ABANDONED_TRIP_SECONDS}s")
    print("Listening for validator taps. Press Ctrl+C to stop.\n")

    settlers = [Settler(vid) for vid in VALIDATOR_IDS]
    listeners = [s.listen() for s in settlers]

    # Balance is server-authoritative: top-up and repay requests are applied
    # here, never by the client.
    wallet = WalletProcessor()
    listeners.append(wallet.listen())
    print("   wallet requests: top-up / repay applied server-side")

    stop = threading.Event()

    def sweeper():
        while not stop.wait(SWEEP_INTERVAL_SECONDS):
            try:
                for settler in settlers:
                    settler.sweep_abandoned()
                suspend_overdue_credit()
            except Exception as exc:
                print(f"  ! sweep failed: {exc}")

    threading.Thread(target=sweeper, daemon=True).start()

    def shutdown(*_):
        print("\n👋 Settlement worker stopped")
        stop.set()
        for listener in listeners:
            listener.close()
        sys.exit(0)

    signal.signal(signal.SIGINT, shutdown)
    signal.signal(signal.SIGTERM, shutdown)
    signal.pause()


if __name__ == "__main__":
    main()
