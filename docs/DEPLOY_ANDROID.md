# Deploying Janyatra as an Android APK

The passenger + crew app ships as an installable APK. This is not the web build;
nothing here needs a browser.

## What is already done

These were applied to the live Firebase project (`loldk-bd348`) and to this repo.
You do not need to redo them.

| Item | State |
| --- | --- |
| Android app registered (`com.janyatra.app`) | done, ACTIVE |
| SHA-1 + SHA-256 debug fingerprints | registered |
| `android/app/google-services.json` | fetched from the project |
| Phone (SMS) sign-in | enabled, SMS region allowlist = `NP` |
| Email/password sign-in | enabled (the operator dashboard needs it) |
| Anonymous sign-in | **disabled** (SECURITY_AUDIT.md finding C1) |
| Database rules | deployed, identical to `database.rules.json` |
| Operator account + `operator` claim | created |
| Demo data (stops/routes/buses/trips) | seeded |

## Real OTP over SMS

Phone auth is enabled and the SMS region allowlist permits Nepal (`NP`).

**A number listed as a "test phone number" never receives a real SMS.** Firebase
short-circuits it and only ever accepts the hardcoded code. `+9779815864822` was
on that list, so it could never have received a real OTP; it has been removed.

These two remain deliberately, as an offline fallback if SMS fails on stage:

| Number | Code |
| --- | --- |
| +9779800000001 | 111111 |
| +9779800000002 | 222222 |

Real SMS to any other Nepali number now goes out for real.

### The one thing you must do: upgrade to Blaze

Phone auth on the free **Spark** plan has a small daily SMS quota that is easy to
exhaust while testing, after which OTPs silently stop arriving. For a live pitch,
upgrade to **Blaze** (pay-as-you-go — it has a free tier, so a demo costs
approximately nothing):

<https://console.firebase.google.com/project/loldk-bd348/usage/details>

Set a budget alert while you are there.

## Building the APK

```bash
cd flutter_app
export PATH="$HOME/flutter/bin:$PATH"
export ANDROID_HOME=$HOME/Android/Sdk ANDROID_SDK_ROOT=$HOME/Android/Sdk
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Installing on a phone

Over USB (phone needs Developer options → USB debugging):

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Or copy the APK to the phone and open it — Android will ask you to allow
"install unknown apps" for whichever app you opened it from.

## Signing: read this before publishing

The release build is currently signed with the **debug** key
(`android/app/build.gradle.kts` → `signingConfig = signingConfigs.getByName("debug")`).

That is fine for demoing off a sideloaded APK, and the debug SHA-1/SHA-256 are
the fingerprints registered with Firebase, so phone auth works.

It is **not** fine for the Play Store, and it matters for a reason that bites
later: **phone auth breaks the moment you sign with a different key**, because
the new key's fingerprints are not registered. If you ever create a real upload
keystore, you must add its SHA-1 and SHA-256 to the Firebase Android app, or
every OTP request will fail with an app-verification error.

## Operator dashboard

The dashboard no longer signs in anonymously. It gates on a real account whose
token carries the `operator === true` custom claim (`src/AuthGate.tsx`).

Credentials for the account created for this project are in
`scripts/operator_password.txt` (gitignored).

To mint another operator:

```bash
cd scripts
./.venv/bin/python set_operator_claim.py someone@example.com --password 'a-strong-pw'
```

Run the dashboard:

```bash
cd operator_dashboard
npm install    # node_modules is not checked in
npm run dev
```
