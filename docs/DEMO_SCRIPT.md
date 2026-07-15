# Janyatra — Pitch Walkthrough

**Read this before you go on. Everything below has been run against the live
Firebase project; none of it is aspirational.**

---

## 0. Setup, 15 minutes before you present

Four terminals. Start them in this order and leave them running.

```bash
# 1. Settlement worker — the brain. Turns taps into trips, fares, credit, fraud.
cd ~/Documents/App/yatri-demo/scripts && .venv/bin/python settlement_worker.py

# 2. Mock validator — simulates the ESP32 hardware tapping cards.
cd ~/Documents/App/yatri-demo/scripts && .venv/bin/python mock_validator.py

# 3. Operator dashboard
cd ~/Documents/App/yatri-demo/operator_dashboard && npm run dev     # localhost:3000

# 4. Passenger / crew app
cd ~/Documents/App/yatri-demo/flutter_app
CHROME_EXECUTABLE=/usr/bin/google-chrome-stable flutter run -d chrome --release
```

**Use `--release`.** Debug mode is ~10× slower and will look sluggish on stage.

### Logins (all are Firebase test numbers — no real SMS needed)

| Who | Phone | OTP |
|---|---|---|
| You (passenger) | `9815864822` | `888888` |
| Ram Bahadur Thapa (driver) | `9800000001` | `111111` |
| Sita Kumari Rai (conductor) | `9800000002` | `222222` |

Demo card UID to type on the link-card screen: **`04A1B2C3D4`**

### Pre-flight checklist

- [ ] Settlement worker printed `loaded 10 stops, 3 routes`
- [ ] Mock validator is printing `[TAP_IN] …` lines
- [ ] Dashboard shows a bus on the map and trips ticking up
- [ ] You are **logged out** of the app (so you can demo signup live)
- [ ] Laptop on mains power, notifications off

---

## 1. The problem (30 seconds — say this, don't show it)

> "In Kathmandu, fares are cash-only. Passengers argue with conductors over
> price. There's no ticket, no receipt, no travel history. Nobody knows where
> the buses are. Women and students have no way to report harassment.
> And the operator has no idea how much money the system actually took today —
> because the money never touches a system."

**One line to land it:** *Every one of those problems is the same problem — there
is no data.*

---

## 2. The passenger (90 seconds)

1. **Sign up.** Phone `9815864822`, OTP `888888`, name, user type. Pick
   **Student** — it matters in 40 seconds.
2. **Link the card.** Type `04A1B2C3D4`. *"In production you tap the physical
   card. Same UID."*
3. **You're in.** Point at the balance card.
4. **Top up ₨500.** Wallet → 500 → eSewa → Pay. *"Mock gateway — eSewa merchant
   approval takes weeks. The money movement is real."*

### The moment that wins it

5. Go back to Home and **just wait**, watching the balance.

   The mock validator is tapping cards. Within seconds, the settlement worker
   charges a fare, and **the balance counts itself down on screen.** Nobody
   touched the phone.

   > "That deduction did not come from this app. It came from a bus. The card
   > tapped, the system worked out where you got on, where you got off, how far
   > that actually is along the route — and took the money. Automatically."

6. **Trips tab.** Show the trip that just landed: `Ratna Park → Koteshwor,
   4.8 km, ₨22`.

   > "Regular fare would be ₨44. You're a student, so it's ₨22. **The 50%
   > concession is automatic.** No one has to ask a conductor for a discount and
   > be told no."

---

## 3. The AI assistant (45 seconds)

Assistant tab. Type — don't tap a suggestion, type it, so it reads as real:

> **"why was I charged that?"**

It answers with the actual breakdown: the two stops, the real distance, base +
per-km, and the concession applied.

> "This runs **entirely on the phone**. No API call, no server, no internet.
> A bus stop in Kathmandu doesn't have wifi. Neither does this conference." *(pause)*

Then ask: **"how much from Ratna Park to Koteshwor?"** → it quotes ₨22, the same
number it just charged you. **That's the point — it cannot quote a fare the
system wouldn't actually take.**

---

## 4. Safety + AI complaint triage (45 seconds)

1. Safety tab → **hold SOS**. Switch to the dashboard → **Alerts**. Your alert
   is there with live location, bus number, and *the driver's name*.
2. Back in the app: Safety → **Report a problem**. Type, slowly, so they watch
   it happen:

   > **"the driver was speeding and shouted at me"**

   As you type, the category appears: **Reckless driving**, tagged **URGENT**,
   and it also notices *Driver behaviour* underneath.

3. Dashboard → **Complaints** tab. It's already there, pre-triaged, urgent at
   the top.

   > "The passenger wrote a sentence. The operator got a categorised,
   > prioritised, routed complaint. Nobody read it in between."

---

## 5. The driver (45 seconds) — the "this is a system, not an app" beat

**Sign out. Log in as `9800000001` / `111111`.**

The entire app turns **flag blue**.

> "Same app. Same login screen. But this is Ram — he's a driver. He doesn't get
> a wallet. He gets a bus."

1. **Start shift** → pick `bus_001`. 
2. **Passengers appear on his board** as the validator taps them in — live.
3. **Occupancy:** tap *Standing only*.
4. **Route tab:** current stop → next stop → terminus, from the bus's GPS.
5. **Report tab:** driver's own SOS + breakdown/accident reporting.

Log in as the **conductor** (`9800000002` / `222222`) if you have time — she
gets an extra **Check** tab. Type `04A1B2C3D4` → instant verdict: who holds it,
their balance, and whether the system has flagged them.

---

## 6. Anti-fraud (30 seconds) — the one they won't expect

Dashboard → **Fraud** tab. It's already populated, because the validator has
been running the whole time.

> "We detect three things nobody asked us for:
> - **Missing tap-out** — we infer where you got off from the bus's GPS trail and
>   charge you anyway. You can't ride free by forgetting.
> - **Rapid re-tap** — same card twice in seconds.
> - **Card sharing** — one card with an open trip on bus A, tapping on bus B.
>   A card can't be on two buses at once."

**Then the closer:**

> "Revenue leakage is the number one reason state transit subsidies disappear.
> We don't just collect fares — we can prove which ones didn't get collected."

---

## 7. Smart Fare Credit (30 seconds) — the social one

If a demo user hits ₨0 mid-ride, the settlement worker advances up to **₨100**
rather than stranding them. Repay ₨102 within 60 days; the card suspends if not.

> "A garment worker's card runs out at 6am on the way to a shift. Under a normal
> system, she doesn't get to work. Under ours, she rides, and pays back ₨102 on
> payday. The state carries ₨2 of risk to keep someone employed."

*(This is the line that gets remembered. Say it slowly.)*

---

## Questions you will get, and the honest answers

**"Does the hardware exist?"**
The ESP32 firmware is written (`firmware/src/main.cpp`) — RFID, GPS, OLED, TLS
to Firebase. Today the mock validator plays its role and speaks the identical
JSON protocol. Swapping in the board changes nothing above it.

**"What about people without smartphones?"**
The card works without one. The phone is optional — it's for balance, history
and safety. Tapping a card needs no phone at all. That's deliberate.

**"What if there's no internet on the bus?"**
Offline QR tickets, HMAC-signed, verifiable by a conductor with no connection.
The validator queues taps and syncs when it reconnects.

**"Can't someone just not tap out?"**
That's the missing-tap-out detection. We infer the exit from GPS and charge for
it, and the trip is flagged for the operator.

**"How much does it cost?"**
See the business case — ~$9,800 hardware for 100 buses, and it pays back in
under 4 months on recovered leakage alone.

---

## If something breaks on stage

| Symptom | Do this |
|---|---|
| Balance not moving | Check terminal 1 — is the settlement worker printing? |
| App won't start | `CHROME_EXECUTABLE=/usr/bin/google-chrome-stable` prefix is required |
| Grey screen | It now prints the real error on screen — read it out, own it, move on |
| Dashboard blank | Anonymous sign-in must be enabled in Firebase console |
| Wifi dies | **The assistant still works.** Lead with that — it's a feature, not a save. |
