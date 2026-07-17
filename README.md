# Janyatra (जनयात्रा) - Smart Transit System for Kathmandu Valley

## 🚌 Project Overview
A complete RFID-based transit system prototype for Kathmandu Valley buses, built for a hackathon demo to secure government funding.

**App Name:** जनयात्रा (Janyatra)  
**Tagline:** Smart Travel Begins with a Tap  
**Team:** Team Suprazzz

---

## 📖 About Jan-Yatra

Janyatra is a cashless bus payment system designed to give passengers a fast,
secure, and convenient way to pay for public transportation in Nepal. Using an
RFID smart card, passengers load funds into their account and simply **tap on
boarding and tap on exit**. The system automatically calculates the fare based
on the distance travelled (via GPS) and deducts the correct amount from the card
balance — delivering a seamless, transparent, and cash-free travel experience.

---

## ❗ Problem Statement

Public bus travel in Nepal still runs on manual, cash-based fare collection,
which creates a chain of everyday problems:

- **Manual fare collection** — slow, error-prone, and hard to audit
- **Cash payment dependency** — exact-change hassles, hygiene, and theft risk
- **Long boarding times** — queues while conductors collect fares and return change
- **Human errors** — wrong fares charged, miscounted change
- **Fare evasion** — revenue leakage operators can't easily detect
- **Lack of digital records** — no ridership or revenue data to plan around

---

## 💡 Solution

Janyatra replaces the conductor-and-cash model with a tap-to-pay smart transit platform:

- **Digital Payments** — tap an RFID card; the balance is deducted automatically
- **GPS Tracking** — boarding and exit locations captured on every trip
- **Smart Ticketing** — distance-based, transparent fares computed automatically
- **Real-Time Monitoring** — live buses, trips, and revenue on an operator dashboard

---

## 🎯 Objectives

- Enable **cashless, contactless** fare payment with a simple tap-in / tap-out flow
- **Automate fare calculation** from GPS distance so passengers always pay the correct amount
- **Speed up boarding** by eliminating cash handling and change-making
- **Eliminate fare evasion and revenue leakage** for operators
- Produce **digital transaction and ridership records** for transparency and planning
- Give operators and authorities **real-time visibility** into the fleet

---

## 🔭 Scope

**Functional scope**
- **Passenger app (Flutter):** wallet top-up, RFID card linking, live trip tracking, offline QR tickets, fare estimator, SOS
- **Operator dashboard (React):** live bus map, real-time trip feed, revenue reporting, SOS alerts
- **On-bus validator (ESP32 + MFRC522 + GPS):** tap-in / tap-out with distance-based fare
- **Fare engine:** Haversine distance → zone/km fare with student & senior discounts

**Target users & region**
- Kathmandu Valley public bus network (prototype), extensible to national scale
- Passengers, students, bus operators, and transport/government authorities

**Out of scope (this prototype)**
- Live eSewa/Khalti settlement (mocked pending merchant approval)
- Production backend / Cloud Functions and PCI-DSS payment scope (see [`docs/SECURITY_AUDIT.md`](docs/SECURITY_AUDIT.md))

---

## 🌍 SDG Alignment

Janyatra supports the UN Sustainable Development Goals, most directly:

- **SDG 9 — Industry, Innovation & Infrastructure:** digital payment + IoT infrastructure for public transit
- **SDG 11 — Sustainable Cities & Communities:** smarter, more accessible urban mobility
- **SDG 8 — Decent Work & Economic Growth:** transparent revenue and more formal transit operations

---

## 👥 Target Audience

| Primary | Secondary |
|---------|-----------|
| Government authorities | Bus passengers |
| Transport authorities | Students |
| Bus operators | |

---

## 💼 Business & Revenue Model

**Business model**
- **B2B** — partner with bus operators, transport companies, and government authorities
- **B2C** — passengers use RFID cards to pay fares

**Revenue streams**
- Subscription (SaaS for operators / authorities)
- Hardware installation & maintenance
- RFID card sales

---

## 🔄 System Flow

```
Passenger boards bus
        │
        ▼
   Card Tap (IN)  ──▶ GPS boarding location captured
        │
        ▼
   Ride in progress
        │
        ▼
   Card Tap (OUT) ──▶ GPS exit location captured
        │
        ▼
Best fare = distance(IN → OUT) → deducted from card balance
        │
        ▼
   Payment Successful ✅
```

---

## 📈 Expected Impact

**For passengers**
- Faster boarding
- Accurate, distance-based fare calculation
- Digital transaction records

**For operators**
- Reduced revenue leakage
- Real-time fleet monitoring
- Digital transaction records

---

## 🏗️ Architecture

```
┌─────────────┐     HTTPS/TLS      ┌──────────────────┐
│   ESP32     │ ─────────────────▶ │   Firebase       │
│  Validator  │  JSON: {uid,lat,   │   Realtime DB    │
│  (MFRC522)  │   lng,ts,event}    │   (Source of     │
└─────────────┘                     │   Truth)         │
                                    └────────┬─────────┘
                                             │
                    ┌────────────────────────┼────────────────────────┐
                    ▼                        ▼                        ▼
            ┌───────────────┐         ┌───────────────┐         ┌───────────────┐
            │ Flutter App   │         │ React Dashboard│        │ Fare Engine   │
            │ (Passenger)   │         │ (Operator)    │        │ (Client-side) │
            └───────────────┘         └───────────────┘         └───────────────┘
```

---

## 📱 Features (Demo Ready)

### Passenger App (Flutter)
- 🔐 Phone OTP auth + RFID card linking
- 💰 Balance display + mock top-up (eSewa/Khalti/Bank)
- 🎫 Offline QR tickets (HMAC-signed)
- 🚌 Live trip tracking + fare deduction
- 🗺️ Fare estimator (pick 2 stops → see distance & price)
- 🆘 SOS button → operator dashboard alert
- 🌐 English/नेपाली + Dark/Light mode

### Operator Dashboard (React + Mapbox)
- 🗺️ Live bus map with stop markers
- 📋 Real-time trip feed
- 💰 Revenue cards (Today/Week/Month)
- 🚨 SOS alerts panel with location
- 🚌 Bus list with speed/status

### Hardware (ESP32)
- 📡 MFRC522 RFID reader (13.56MHz)
- 🛰️ NEO-6M GPS
- 🖥️ SSD1306 OLED (shows ENTRY/EXIT + fare)
- 🔊 Buzzer feedback
- 🔐 TLS to Firebase Realtime DB

### Fare Engine (Pure Dart/TS - No Backend)
- Haversine distance calculation
- Zone-based fares (Base 15 + 6/km)
- Discounts: Student 50%, Senior 50%

---

## 🚀 Quick Start

### Prerequisites
```bash
# Flutter
git clone https://github.com/flutter/flutter.git -b stable --depth 1
export PATH="$PATH:$(pwd)/flutter/bin"
flutter doctor

# Node.js (for dashboard)
# Install from nodejs.org

# Python (for mock validator)
pip install firebase-admin

# PlatformIO (for ESP32)
pip install platformio
```

### 1. Firebase Setup
```bash
# Create Firebase project at console.firebase.google.com
# Enable: Authentication (Phone), Realtime Database
# Download google-services.json → flutter_app/android/app/
# Download serviceAccountKey.json → scripts/
```

### 2. Install Dependencies
```bash
# Flutter app
cd flutter_app
flutter pub get
flutter gen-l10n  # Generates Nepali/English locale files

# Operator dashboard
cd operator_dashboard
cp .env.example .env  # Add your Firebase config
npm install

# Mock validator (for testing without hardware)
cd scripts
pip install firebase-admin
```

### 3. Seed Database
```bash
# Both scripts resolve serviceAccountKey.json relative to scripts/, so run
# them from inside that directory.
cd scripts
python -m venv .venv && .venv/bin/pip install firebase-admin
.venv/bin/python seed_data.py  # Stops, routes, demo users, cards & buses
```

**Auth setup (security-critical):** enable **Phone** sign-in for passengers and
crew. **Disable Anonymous sign-in** — the rules are deny-by-default and grant
nothing to an anonymous token. The operator dashboard signs in with a real
account carrying the `operator` custom claim; create one with:

```bash
cd scripts
python set_operator_claim.py operator@janyatra.gov.np --password '<a-strong-password>'
```

Also enable **Firebase App Check** and enforce it on Realtime Database. See
`docs/SECURITY_AUDIT.md` for the full checklist.

### 4. Run Everything
```bash
# Terminal 1: Mock validator (simulates bus taps)
cd scripts && .venv/bin/python mock_validator.py

# Terminal 2: Settlement worker (turns taps into trips + fare deductions)
cd scripts && .venv/bin/python settlement_worker.py

# Terminal 3: Flutter app
# Offline QR tickets need an HMAC key injected at build time (never committed).
cd flutter_app && flutter run -d chrome \
  --dart-define=QR_HMAC_SECRET=$(openssl rand -base64 48)  # or a physical device

# Terminal 4: Operator dashboard
cd operator_dashboard && npm run dev
# Open http://localhost:3000
```

Without the settlement worker nothing consumes `/validators/*/events`, so no
trip is ever written and the dashboard's trip feed and revenue stay empty.

### 5. Hardware (When Ready)
```bash
cd firmware
pio run -t upload  # Flash ESP32 via USB
```

---

## 🎭 Minister Demo Script (3 Minutes)

| Time | Action | Screen Shown |
|------|--------|--------------|
| 0:00 | Open app → "Balance: रु 0" | Dashboard |
| 0:15 | "Add रु 500" → Mock eSewa → Success | Wallet |
| 0:30 | Tap physical card on validator → "ENTRY Ratna Park" | Validator OLED |
| 0:45 | Operator dashboard: Bus appears, trip started | Live Map |
| 1:00 | Simulate ride (GPS moves on map) | Live Map |
| 1:30 | Tap card again → "EXIT Koteshwor रु 25" | Validator OLED |
| 1:45 | App: Balance रु 475, trip in history | Trips |
| 2:00 | Show offline QR → Scan → "Valid Ticket" | QR Screen |
| 2:15 | Press SOS → Dashboard red alert + location | Safety + Dashboard |
| 2:30 | Switch to नेपाली → Full UI translates | Settings |

---

## 📁 Project Structure

```
yatri-demo/
├── firebase.json              # Firebase hosting + DB rules
├── database.rules.json        # Security rules
├── .gitignore
├── flutter_app/               # Passenger app (Flutter)
│   ├── lib/
│   │   ├── core/
│   │   │   ├── models/        # User, Card, Trip, Stop, Route, Bus
│   │   │   ├── services/      # Firebase, FareEngine, QR, PaymentMock
│   │   │   ├── theme/         # Light/Dark + Nepali fonts
│   │   │   └── utils/         # Formatters, Haversine
│   │   ├── features/
│   │   │   ├── auth/          # Login, Register, LinkCard
│   │   │   ├── dashboard/     # Home, Balance, QuickActions
│   │   │   ├── wallet/        # TopUp, History
│   │   │   ├── trips/         # Active, History, FareEstimator
│   │   │   ├── safety/        # SOS, ShareLocation
│   │   │   └── settings/      # Language, Theme, QR, About
│   │   ├── l10n/              # app_en.arb, app_ne.arb
│   │   └── main.dart
│   └── pubspec.yaml
├── operator_dashboard/        # React + Vite + Mapbox
│   ├── src/
│   │   ├── components/        # LiveMap, BusList, TripFeed, Revenue, Alerts
│   │   ├── hooks/             # useFirebase (real-time listeners)
│   │   ├── services/          # Firebase init
│   │   ├── types/             # TypeScript interfaces
│   │   └── App.tsx
│   └── package.json
├── firmware/                  # ESP32 (PlatformIO)
│   ├── src/main.cpp
│   └── platformio.ini
├── scripts/
│   ├── seed_data.py           # Stops, routes, demo users, cards, buses
│   ├── fare.py                # Fare rules, mirrored from fare_engine.dart
│   ├── settlement_worker.py   # Taps -> trips + balance deductions
│   └── mock_validator.py      # Simulates bus taps for demo
└── docs/
    └── DEMO_SCRIPT.md
```

---

## 🔧 Key Technical Decisions

| Decision | Rationale |
|----------|-----------|
| **Firebase Spark (Free) + Realtime DB** | No Cloud Functions cost, real-time sync out of box |
| **Client-side Fare Engine** | Works offline, zero backend cost, demo-ready |
| **Flutter + Riverpod** | Single codebase iOS/Android/Web, reactive state |
| **Mapbox GL JS** | Better UX than Leaflet, free tier sufficient |
| **Mifare Classic 1K (UID only)** | Cheap cards (रु 15), sufficient for demo |
| **HMAC-signed Offline QR** | Works without internet, tamper-evident |
| **Mock Payment Flow** | eSewa/Khalti need merchant approval (weeks) |

---

## 💰 Cost Estimates (Production)

| Component | Unit Cost | Qty (100 buses) | Total |
|-----------|-----------|-----------------|-------|
| ESP32 DevKit | $5 | 100 | $500 |
| MFRC522 Reader | $2 | 100 | $200 |
| NEO-6M GPS | $3 | 100 | $300 |
| SSD1306 OLED | $3 | 100 | $300 |
| Enclosure + Wiring | $10 | 100 | $1,000 |
| Mifare Classic 1K Cards | $0.15 | 50,000 | $7,500 |
| **Total Hardware** | | | **~$9,800** |
| Firebase Blaze (est.) | | | $50-200/mo |
| Mapbox (est.) | | | $50-500/mo |

---

## 🔐 Security

A full security audit and the hardening applied to this branch are documented in
**[`docs/SECURITY_AUDIT.md`](docs/SECURITY_AUDIT.md)** — read it before deploying.

The database has **no backend**, so `database.rules.json` is the *entire*
server-side security boundary. It is now **deny-by-default** with an
owner / crew / operator role model: balances, KYC (identity + address), cards,
trips, alerts and taps can no longer be read or forged by an arbitrary
authenticated client.

**Required console steps (not in code):**

- [ ] **Disable Anonymous sign-in**; keep Phone auth for passengers/crew.
- [ ] Deploy rules: `firebase deploy --only database`.
- [ ] Create operator accounts: `scripts/set_operator_claim.py <email> --password …`.
- [ ] Enable **Firebase App Check** and enforce it on Realtime Database.
- [ ] Restrict the web API key (allowed referrers/APIs).
- [ ] Build with `--dart-define=QR_HMAC_SECRET=…`; firmware creds in `secrets.h`.
- [ ] Rotate the legacy database secret and any key ever committed.

**Still needed before production** (tracked in the audit): server-side payment
verification (eSewa/Khalti webhooks), move the settlement worker + fare/KYC
decisions into Cloud Functions, per-device firmware credentials + flash
encryption, server-side QR signing, audit logs for balance/KYC changes, rate
limiting, and PCI-DSS scope for payments.

---

## 📞 Team & Contact

**Team Suprazzz**

| Member | Role |
|--------|------|
| Renuka Paudel | Software Development |
| Samikshya Sharma | Research & Planning |
| Anurag Ghimire | UI/UX Design |
| Prajwal Luitel | Hardware Development |

**Firebase Project:** `loldk-bd348`  

---

## 📄 License

Proprietary - Janyatra Team 2026
