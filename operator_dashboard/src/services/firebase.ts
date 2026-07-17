import { initializeApp } from 'firebase/app';
import { getDatabase } from 'firebase/database';
import { getAuth } from 'firebase/auth';

const firebaseConfig = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
  databaseURL: import.meta.env.VITE_FIREBASE_DATABASE_URL,
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
  appId: import.meta.env.VITE_FIREBASE_APP_ID,
};

const app = initializeApp(firebaseConfig);
export const db = getDatabase(app);
export const auth = getAuth(app);

// The dashboard is NO LONGER anonymous. It signs in with a real operator
// account whose token carries the custom claim `operator === true`; the
// security rules grant the privileged reads (all trips, all KYC, all alerts)
// only to that claim. Sign-in happens in <AuthGate>. Anonymous sign-in must be
// DISABLED in the Firebase console — with these rules an anonymous token can
// read nothing anyway.
//
// Grant the claim once per operator account with:
//   cd scripts && python set_operator_claim.py operator@example.com
