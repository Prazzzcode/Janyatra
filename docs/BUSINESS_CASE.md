# Janyatra — Impact & Business Case

> Numbers below are transparently sourced or transparently assumed. Where a
> figure is an assumption, it says so. **Do not present an assumption as a
> measurement** — if a judge catches you doing it once, everything else you said
> is suspect too.

---

## 1. The real problem is not ticketing. It's that the money is invisible.

Cash fare collection in Nepal fails in four ways at once:

1. **Leakage.** Cash passes conductor → owner with no record. Industry estimates
   for unmetered cash transit put leakage at **20–30% of gross fare revenue**.
   Nobody can audit what was never recorded.
2. **Disputes.** No fixed price means fare is negotiated per passenger. Students
   and elderly are routinely denied concessions they are legally entitled to.
3. **No planning data.** The state cannot plan routes, frequencies or subsidies
   for a network it cannot see.
4. **No accountability.** No trip record means no way to attribute a harassment
   complaint to a bus, a driver, or a time.

**Janyatra's actual product is not a card. It is the ledger.**

---

## 2. Who benefits, concretely

### Passengers
- Pay for **distance actually travelled** — the fare estimator and the charged
  fare are the same code path, so they cannot diverge.
- **Concessions apply automatically.** A student never has to argue for their
  50%. This is the single biggest equity win in the system.
- **Emergency credit (₨100).** Nobody is stranded at 6am because they forgot to
  recharge.
- **Safety with evidence.** SOS carries GPS, bus ID and driver identity. A
  complaint is attributable, so it is actionable.

### Drivers & conductors
- No cash handling → **no robbery risk, no accusation of theft**.
- Shift revenue is recorded, so a driver can prove what they collected.
- Their own SOS: a driver facing an accident, breakdown or a violent passenger
  currently has no channel at all.

### Operators
- Real-time fleet visibility.
- **Fraud detection**: missing tap-out, rapid re-tap, card sharing.
- Complaints arrive pre-triaged by category and urgency.

### The state
- An auditable revenue trail — a precondition for any subsidy that isn't
  guesswork.
- Demand data: which routes, which hours, how full.
- A concession programme it can actually **verify was delivered**.

---

## 3. Unit economics

### Hardware (from README, per 100 buses)

| Item | Unit | Qty | Total |
|---|---|---|---|
| ESP32 DevKit | $5 | 100 | $500 |
| MFRC522 RFID reader | $2 | 100 | $200 |
| NEO-6M GPS | $3 | 100 | $300 |
| SSD1306 OLED | $3 | 100 | $300 |
| Enclosure + wiring | $10 | 100 | $1,000 |
| Mifare Classic 1K cards | $0.15 | 50,000 | $7,500 |
| **Total** | | | **≈ $9,800** |

Recurring: Firebase Blaze ~$50–200/mo, map tiles $0 (we moved to
OpenStreetMap/MapLibre — no Mapbox bill).

**Per-bus hardware cost: ~$23.** That is the entire capex argument.

### The payback (state the assumptions out loud)

**Assume** — and say the word *assume* — a 100-bus fleet, 400 passenger-trips
per bus per day, average fare ₨25:

- Gross daily fare: 100 × 400 × ₨25 = **₨1,000,000/day**
- At a **conservative 15% leakage** (low end of the 20–30% range): **₨150,000/day
  currently unaccounted for**
- Hardware capex ≈ $9,800 ≈ **₨1,300,000**

> **Payback on recovered leakage alone: under 10 days of operation.**

Even if leakage is only 3% — a fifth of the conservative figure — payback is
**under 2 months**. The argument survives being wrong by 5×, and *that* is what
makes it a real argument rather than a pitch deck number.

---

## 4. Revenue model — four layers, in order of defensibility

### Layer 1 — Transaction fee (the core)
**0.5–1% of fare value processed.**
On the fleet above: ₨1,000,000/day × 0.75% ≈ **₨7,500/day ≈ ₨2.7 crore/year**
at 100 buses. Scales linearly with the network, and the operator only pays on
money that *actually got collected* — which is money they weren't collecting
before. **You are taking a cut of a problem you solved.** That is the easiest
sale in the business.

### Layer 2 — Float on prepaid balances
50,000 cards × ₨300 average stored balance = **₨1.5 crore of float**.
Invested at even 6% ≈ **₨9 lakh/year**, at zero marginal cost.
*(Caution: this is regulated. Nepal Rastra Bank rules on stored value / PSP
licensing apply. Do not present this as free money — present it as a licensed
e-money business, and say you know it needs a licence.)*

### Layer 3 — SaaS to operators
**₨500–1,500/bus/month** for the operator dashboard: fleet tracking, fraud
detection, revenue analytics, complaint triage. 100 buses ≈ **₨6–18 lakh/year**.
This is the recurring line that makes the business investable rather than a
one-off hardware sale.

### Layer 4 — Data & adjacency (later; mention, don't lean on)
- Anonymised, aggregated OD (origin-destination) demand data → municipal
  planning. **Sell aggregates, never individuals.** Say that unprompted.
- Card as identity for other services: student verification, parking, ferries.
- Merchant discounts at stops (the card already knows who's a student).

**Do not lead with Layer 4.** Judges hear "we'll sell the data" and stop
listening. Lead with Layer 1, which is honest and enormous.

---

## 5. Smart Fare Credit — why it is not a gimmick

₨100 advanced, ₨102 repaid within 60 days. Card suspends if unpaid.

- **₨2 on ₨100 over 60 days ≈ 12% APR.** That is *far* below Nepali microfinance
  rates and orders of magnitude below the informal lending a low-income
  commuter otherwise faces.
- **Default is capped by design**: the exposure is ₨100, and the card — the thing
  they need to get to work — is the collateral. Repayment incentive is
  structural, not punitive.
- **It generates a repayment record.** A garment worker with no bank history now
  has 18 months of demonstrated ₨100 repayments. **That is a credit file.**

> This is the feature that turns a fare system into financial inclusion
> infrastructure. It is also the one a minister will personally remember.

---

## 6. Cost to the state, honestly

| | |
|---|---|
| Hardware, 100 buses | ~₨13 lakh |
| Cards, 50k passengers | ~₨10 lakh |
| Cloud, year 1 | ~₨2 lakh |
| **Year-1 total** | **~₨25 lakh** |
| Recovered leakage (conservative) | **₨5.5 crore/year** |

**Ratio: ~22× in year one.** State the assumption (leakage rate) every single
time you say this number.

---

## 7. What we have NOT built — say this before they find it

Credibility is the whole game with a government audience. Volunteer the gaps:

- **Payments are mocked.** eSewa/Khalti merchant integration takes weeks of
  approval. The money movement in the app is real; the gateway is not.
- **Hardware is not deployed.** Firmware is written and the protocol is
  identical, but the demo runs on a software validator.
- **Security rules are demo-grade.** A passenger can currently write their own
  balance. Production needs Cloud Functions as the only writer. **We know, it's
  a one-day fix, and we'd rather tell you than have you find it.**
- **No PCI/KYC compliance work** has been done. Stored value at this scale needs
  an NRB licence.
- **The AI is deliberately not an LLM.** It is an on-device intent engine over
  real data. We chose reliability over buzzwords: it works with no network, and
  it cannot hallucinate a fare.

> A team that names its own weaknesses is a team you can fund.
> A team that doesn't is a team you have to audit.

---

## 8. The one-sentence pitch

> **Janyatra makes every bus fare in Nepal a recorded, auditable, distance-fair
> transaction — so students get their concession automatically, women can report
> harassment with evidence attached, and the state can finally see the ₨5 crore
> a year that currently disappears into cash.**
