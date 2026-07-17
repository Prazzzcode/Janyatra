# Janyatra — Security Audit & Hardening

**Scope:** the whole repository — Flutter passenger app, React operator dashboard,
Python settlement worker/scripts, ESP32 firmware, and the Firebase Realtime
Database rules.
**Audit date:** 2026-07-16
**Verdict before hardening:** **CRITICAL — the database was effectively world
readable and writable.** A government transit deployment on the code as-was would
have leaked every citizen's identity documents and let anyone ride for free or
tamper with safety alerts.
**Status:** the findings below are remediated in this branch (see *Fix* on each,
and the *Operational checklist* you must still complete in the Firebase console).

---

## 1. The core of the problem

Janyatra has **no application backend**. The ESP32, the Flutter app and the React
dashboard all talk **directly** to one Firebase Realtime Database. That means:

> **`database.rules.json` is the entire server-side security boundary.**
> There is nothing else between an attacker and the data.

Two facts turned that boundary into an open door:

1. **The dashboard signed in anonymously** (`signInAnonymously`) and **every rule
   was gated on `auth != null`.** The Firebase web config (project `loldk-bd348`)
   ships in the client bundle — it always does; it is a public identifier, not a
   secret. So *anyone on the internet* could run one line of JavaScript, obtain an
   anonymous token, and satisfy every rule.
2. **Nearly every node was `".read"/".write": "auth != null"`.** Once you had that
   anonymous token, you could read and write almost everything.

Net effect: **"authenticated" meant "anybody", and "anybody" could do almost
anything.** Every finding below is an instance or consequence of that.

---

## 2. Findings (severity-ranked)

Severity uses CVSS-style qualitative bands. "Fix" states what was changed in this
branch.

### 🔴 CRITICAL

#### C1 — Anonymous access = full access (the master key)
- **Where:** `operator_dashboard/src/services/firebase.ts` (anonymous sign-in) +
  every `auth != null` rule in `database.rules.json`.
- **Exploit:** initialise the public config and call `signInAnonymously()`; you
  now hold a token that satisfies every rule below.
- **Impact:** root cause that amplifies C2–H5.
- **Fix:** rules rewritten to **deny-by-default** and to grant each sensitive path
  only to a named identity (owner / crew / operator custom-claim). The dashboard
  now signs in as a real **operator account** (`AuthGate.tsx`,
  `set_operator_claim.py`). **You must disable Anonymous sign-in** in the console.

#### C2 — Infinite balance / free rides (client wrote its own balance)
- **Where:** rule `users/$uid/.write = "$uid === auth.uid"`; balance lives at
  `/users/$uid/balance`; `FirebaseService.updateBalance/creditBalance` wrote it.
- **Exploit:** a signed-in user writes `/users/<self>/balance = 999999`. The
  `balanceCap` / "NRB compliance" check in `wallet_screen.dart` is **client-side
  only** and trivially bypassed. The same write path let a user set
  `kycStatus = "verified"` and clear `suspended` / `outstandingCredit`.
- **Impact:** total loss of fare-revenue integrity; escape from credit suspension;
  self-granted higher wallet cap.
- **Fix:** `balance`, `outstandingCredit`, `creditDueAt`, `suspended`, `kycStatus`
  are pinned by `.validate` rules — a client write must leave them unchanged.
  Money now moves only through **`/wallet_requests`**, applied server-side by the
  settlement worker (`WalletProcessor`) within the KYC balance cap. Client
  `updateBalance/creditBalance/repayCredit` removed.

#### C3 — Mass PII / national-ID + home-address breach
- **Where:** rule `kyc/.read = kyc/.write = "auth != null"`.
- **Data exposed:** the KYC redesign stores full name, DOB, gender, occupation,
  **complete residential address** (province/district/municipality/ward/tole) and
  the **government ID number** (citizenship / passport / national ID / licence).
- **Exploit:** any anonymous user reads all of `/kyc` — a dump of every
  registered citizen's identity and where they live. Writable too → an attacker
  could self-approve or corrupt records.
- **Impact:** catastrophic for a government system; data-protection violation;
  enables doxxing/targeting.
- **Fix:** `/kyc/$uid` readable only by the **owner or an operator**; a client may
  submit its own record but may only ever write `status: "pending"` — an operator
  makes the verified/rejected decision. The document photo is (still) never
  uploaded.

#### C4 — Cross-account card takeover
- **Where:** rule `cards/.write = "auth != null"`.
- **Exploit:** any user rewrites any `/cards/<uid>`: reassign `ownerUid` (steal a
  card), flip a `lost`/`blocked` card back to `active`, or clear
  `suspendedForCredit`.
- **Impact:** ride on someone else's balance; reactivate a stolen card; escape
  suspension.
- **Fix:** a card is readable/writable only by its **owner or an operator**;
  ownership is immutable once set; a passenger may only report their own card
  `lost`; reactivation/blocking and `suspendedForCredit` are operator/server-only.

#### C5 — Privilege escalation to read every user record
- **Where:** rule `crew/.write = "auth != null"` combined with the `/users` read
  rule that trusted `/crew`.
- **Exploit:** a phone-registered passenger writes `/crew/<their-own-phone>` and is
  now "crew" — which the `/users/$uid` read rule honoured, letting them read
  **every** user record (balances, phones, KYC status) and unlock crew screens
  (start shifts, mark buses, `checkCard` → read any owner's PII).
- **Impact:** horizontal + vertical privilege escalation from any passenger.
- **Fix:** crew records are **operator-seeded** and a passenger cannot create one
  (`crew/$phone/.write` requires `data.exists()`); "is-crew" now means the seeded
  record's `uid` equals the caller's `auth.uid`, and identity fields (name/role/
  licence) are immutable to the crew member.

### 🟠 HIGH

#### H1 — No operator role (dashboard == passenger)
- **Where:** whole dashboard authenticated anonymously; no privileged claim.
- **Impact:** anyone could read all trips, revenue, SOS locations, fraud,
  complaints and KYC — the entire operational feed.
- **Fix:** operator identity is now a **custom claim**; the privileged reads are
  granted only to it; the dashboard signs in as an operator.

#### H2 — SOS can be silenced; alerts forgeable
- **Where:** rule `alerts/.read = alerts/.write = "auth != null"`.
- **Exploit:** read every SOS (victim's live location); **delete/overwrite an
  in-progress SOS** to hide an emergency; flood fake fraud/complaint/incident
  alerts to bury real ones.
- **Impact:** direct safety risk — the opposite of what the SOS feature promises.
- **Fix:** alerts are **create-only** for signed-in users (push a new one, never
  read/modify/delete others'); only operators (and crew, read-only) see the queue;
  only operators resolve items. Basic `.validate` size/shape limits added.

#### H3 — Forgeable offline QR tickets (hardcoded HMAC secret)
- **Where:** `qr_ticket_service.dart` —
  `_secret = 'janyatra-demo-hmac-secret-2024-change-in-prod'`, committed.
- **Exploit:** anyone reading the repo (or decompiling the app) signs valid
  tickets for **any** card/user with any expiry → unlimited free rides.
- **Fix:** the key is now injected at build time
  (`--dart-define=QR_HMAC_SECRET=…`), never committed; the service **refuses to
  sign or verify** if it is absent, rather than falling back to a public key.
  *Residual:* an offline HMAC ticket is only as strong as a shared key — production
  must sign server-side / with an asymmetric key (documented in code).

#### H4 — Forge taps against a victim
- **Where:** rule `validators/.write = "auth != null"`.
- **Exploit:** push a fake `tap_in`/`tap_out` for **someone else's** cardUid → open
  or close trips on the victim's card, drain their balance/credit, or trip the
  "card sharing" / "rapid re-tap" fraud detectors against them.
- **Fix:** `/validators` is operator-only for clients; real devices write with a
  privileged credential that bypasses rules, so a passenger can no longer inject
  taps.

#### H5 — Spoof the live fleet / hijack the safety chain
- **Where:** rule `buses/.write = "auth != null"`.
- **Exploit:** move buses on the operator map, flip `status`, rewrite occupancy, or
  overwrite the `crew` record the SOS flow uses to name the driver.
- **Fix:** `/buses` is writable only by **crew and operators**; the device writes
  GPS with a privileged credential. Buses stay world-*readable* (the live map is
  non-sensitive).

### 🟡 MEDIUM

#### M1 — Fare-class fraud (self-selected concession)
- **Where:** `UserType` (student/senior → 50% off) chosen at sign-up with no check;
  `settlement_worker` applied the multiplier from `card.type`.
- **Fix:** the concession now applies **only when `kycStatus == "verified"`**,
  enforced server-side (`fare.py` `concession_allowed`, wired in
  `settlement_worker._settle`). A student stays full-fare until an operator
  verifies their student ID. Test added in `test_fare.py`.

#### M2 — Firmware ships a single shared full-admin secret
- **Where:** `firmware/src/main.cpp` — `FIREBASE_AUTH` = legacy database secret,
  which **bypasses all rules**.
- **Fix:** credentials moved to a gitignored `firmware/src/secrets.h`
  (`secrets.h.example` committed); code documents the required move to per-device
  credentials + App Check + flash encryption before production.

#### M3 — Trips client-writable (fabricate/erase revenue)
- **Fix:** `/trips` is **operator-write-only** (the worker writes them);
  passengers read a per-user mirror `/user_trips/$uid`, so one passenger can no
  longer read or forge another's trips.

#### M4 — Stored-XSS anti-pattern in the dashboard map
- **Where:** `LiveMap.tsx` set marker/popup HTML from DB-derived `bus.id`,
  `bus.routeId`, `stop.*` via `innerHTML` / `setHTML`.
- **Fix:** markers use `textContent`; popup interpolations are HTML-escaped. With
  the new rules those fields are also crew/operator-write-only, closing the vector
  from both ends.

### ⚪ LOW / hardening

- **L1 — No `.validate` rules:** added shape/size limits (name/text/note lengths,
  numeric lat/lng, amount ≤ cap) to blunt storage-abuse and type-confusion writes.
- **L2 — No Firebase App Check:** nothing binds DB access to *your* app. **Enable
  App Check** (see checklist) so a raw script cannot talk to the DB even with the
  public config.
- **L3 — Committed config values:** project id / DB URL / sender id are in
  `.env.example` and `README`. These are *not* secrets, but the `.env.example`
  now says so and points at rules + App Check as the real defence.
- **L4 — Client KYC auto-verify:** the on-device engine now only advises; the
  authoritative decision is server/operator-made.

---

## 3. What changed in this branch (summary)

| Area | File(s) | Change |
|------|---------|--------|
| **Rules** | `database.rules.json` | Full rewrite: deny-by-default; owner/crew/operator role model; financial & trust fields pinned; KYC/trips/alerts locked; `/wallet_requests` + `/user_trips` added. |
| **Dashboard auth** | `operator_dashboard/src/{services/firebase.ts,AuthGate.tsx,main.tsx,App.tsx}` | Anonymous → operator email/password login gate + sign-out. |
| **Operator claim** | `scripts/set_operator_claim.py` | Grant/revoke the `operator` custom claim. |
| **Balance server-side** | `flutter_app/.../firebase_service.dart`, `wallet_screen.dart`, `credit_banner.dart`, `scripts/settlement_worker.py` | Top-up/repay via `/wallet_requests`, applied by the worker within the KYC cap. |
| **KYC** | `.../kyc_service.dart` | Stores `pending`; never writes server-owned `kycStatus`. |
| **Fare fraud** | `scripts/fare.py`, `settlement_worker.py`, `test_fare.py` | Concession gated on verified KYC. |
| **Trip privacy** | `settlement_worker.py`, `firebase_service.dart` | Per-user `/user_trips` mirror. |
| **QR secret** | `.../qr_ticket_service.dart`, `test/widget_test.dart` | Build-time `--dart-define`, no committed key. |
| **Firmware** | `firmware/src/{main.cpp,secrets.h.example}`, `.gitignore` | Credentials out of source; per-device auth documented. |
| **XSS** | `operator_dashboard/src/components/LiveMap.tsx` | `textContent` + HTML-escaped popups. |
| **Demo data** | `scripts/seed_data.py` | Demo users seeded `verified` so concessions/caps work. |

---

## 4. Operational checklist (do these in the Firebase console)

These cannot be done in code and are **required** for the fixes to hold:

- [ ] **Disable Anonymous sign-in** (Authentication → Sign-in method). Keep Phone
      enabled for passengers/crew.
- [ ] **Deploy the rules:** `firebase deploy --only database`.
- [ ] **Create operator account(s):**
      `cd scripts && python set_operator_claim.py operator@janyatra.gov.np --password '<strong>'`
- [ ] **Enable Firebase App Check** (Play Integrity / reCAPTCHA) and enforce it on
      Realtime Database, so only your genuine apps can reach the DB.
- [ ] **Restrict the web API key** (Google Cloud console → Credentials): allowed
      referrers / APIs.
- [ ] **Build the app with the QR secret:**
      `flutter run --dart-define=QR_HMAC_SECRET=$(openssl rand -base64 48)` (use the
      same key wherever tickets are verified).
- [ ] **Firmware:** copy `secrets.h.example` → `secrets.h`, fill it in, and plan the
      move to per-device credentials before a real fleet rollout.
- [ ] **Rotate** the legacy database secret and any key that was ever committed.

---

## 5. Residual risks / before production

- **QR tickets** still rely on a shared HMAC key on the device. Move signing
  server-side (or asymmetric) with a rotating key for a true anti-forgery
  guarantee.
- **Payments are mocked.** The worker currently trusts a top-up request. Wire real
  eSewa/Khalti server-side verification (webhook) before crediting balance; keep
  PCI-DSS scope in mind.
- **Settlement worker holds an admin key on a laptop.** Move it to a Cloud
  Function / trusted server for production, as the code comments already note.
- **Firmware device auth** must become per-device (custom token or scoped service
  account) + App Check + flash encryption.
- Consider **audit logging** of every balance and KYC-status change, and rate
  limiting on alert/complaint creation.
