import { useEffect, useState, type ReactNode } from 'react';
import {
  onAuthStateChanged,
  signInWithEmailAndPassword,
  signOut,
  getIdTokenResult,
  type User,
} from 'firebase/auth';
import { auth } from './services/firebase';

/**
 * Gates the whole dashboard behind an operator sign-in.
 *
 * The dashboard used to sign in anonymously, which — with rules that only
 * checked `auth != null` — meant anyone on the internet had operator-level
 * access. Now it requires an account whose ID token carries the custom claim
 * `operator === true`. A passenger (Phone auth, no claim) who somehow reached
 * this page is refused; the security rules would deny their reads anyway.
 */
export function AuthGate({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [isOperator, setIsOperator] = useState(false);
  const [ready, setReady] = useState(false);

  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    return onAuthStateChanged(auth, async (u) => {
      if (u) {
        try {
          // force-refresh so a freshly granted claim is picked up.
          const token = await getIdTokenResult(u, true);
          setIsOperator(token.claims.operator === true);
        } catch {
          setIsOperator(false);
        }
        setUser(u);
      } else {
        setUser(null);
        setIsOperator(false);
      }
      setReady(true);
    });
  }, []);

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      await signInWithEmailAndPassword(auth, email.trim(), password);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Sign-in failed');
    } finally {
      setBusy(false);
    }
  };

  if (!ready) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-4 border-blue-500 border-t-transparent" />
      </div>
    );
  }

  // Signed in, but not an operator: refuse and offer to sign out.
  if (user && !isOperator) {
    return (
      <div className="min-h-screen flex items-center justify-center p-8">
        <div className="max-w-md text-center">
          <h1 className="text-xl font-bold text-red-600">Not an operator account</h1>
          <p className="mt-2 text-sm text-gray-600">
            {user.email ?? 'This account'} is signed in but does not carry the
            operator claim. Ask an administrator to run{' '}
            <code className="px-1 bg-gray-100 rounded">set_operator_claim.py</code>{' '}
            for this account.
          </p>
          <button
            onClick={() => signOut(auth)}
            className="mt-4 px-4 py-2 rounded-lg bg-gray-900 text-white text-sm"
          >
            Sign out
          </button>
        </div>
      </div>
    );
  }

  if (user && isOperator) {
    return <>{children}</>;
  }

  // Signed out: operator login form.
  return (
    <div className="min-h-screen flex items-center justify-center p-8 bg-gray-50">
      <form
        onSubmit={submit}
        className="w-full max-w-sm bg-white rounded-2xl border border-gray-100 p-6 shadow-sm"
      >
        <div className="flex items-center gap-3 mb-4">
          <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center text-white font-bold">
            ज
          </div>
          <div>
            <h1 className="text-lg font-bold text-gray-900">Operator Dashboard</h1>
            <p className="text-xs text-gray-500">जनयात्रा · sign in to continue</p>
          </div>
        </div>

        {error && (
          <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
            {error}
          </p>
        )}

        <label className="block text-sm font-medium text-gray-700 mb-1">Email</label>
        <input
          type="email"
          autoComplete="username"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
          className="w-full mb-3 px-3 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
        />

        <label className="block text-sm font-medium text-gray-700 mb-1">Password</label>
        <input
          type="password"
          autoComplete="current-password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          className="w-full mb-4 px-3 py-2 border border-gray-200 rounded-lg text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
        />

        <button
          type="submit"
          disabled={busy}
          className="w-full py-2 rounded-lg bg-blue-600 text-white text-sm font-medium hover:bg-blue-700 disabled:opacity-50"
        >
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </form>
    </div>
  );
}
