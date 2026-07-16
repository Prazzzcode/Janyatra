import { useState } from 'react';
import { ref, update, serverTimestamp } from 'firebase/database';
import { formatDistanceToNow } from 'date-fns';
import { db } from '../services/firebase';
import { KycRecord } from '../types';

interface KycPanelProps {
  records: KycRecord[];
}

const DOC_LABEL: Record<string, string> = {
  citizenship: 'Citizenship',
  national_id: 'National ID',
  license: 'Driving Licence',
  passport: 'Passport',
  student_id: 'Student ID',
};

/// The human step behind the automated engine: submissions the engine could
/// not clear on its own (no photo, student with thin details) wait here.
/// In production this queue sits behind an automated registry check.
export const KycPanel: React.FC<KycPanelProps> = ({ records }) => {
  const pending = records
    .filter((r) => r.status === 'pending')
    .sort((a, b) => a.submittedAt - b.submittedAt);

  const [busy, setBusy] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);

  const decide = async (r: KycRecord, status: 'verified' | 'rejected') => {
    setBusy((prev) => new Set(prev).add(r.uid));
    setError(null);
    try {
      await update(ref(db, `kyc/${r.uid}`), {
        status,
        decidedAt: serverTimestamp(),
      });
      // The user record carries the gate that the app and settlement worker read.
      await update(ref(db, `users/${r.uid}`), { kycStatus: status });
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not update');
    } finally {
      setBusy((prev) => {
        const next = new Set(prev);
        next.delete(r.uid);
        return next;
      });
    }
  };

  const verifiedCount = records.filter((r) => r.status === 'verified').length;

  return (
    <div className="bg-white rounded-xl border border-gray-100 p-6">
      <div className="flex items-center justify-between mb-1">
        <h3 className="text-lg font-semibold text-gray-900">
          Identity Verification {pending.length > 0 && `(${pending.length} pending)`}
        </h3>
        <span className="inline-flex px-2 py-1 text-xs font-medium rounded-full bg-green-100 text-green-800">
          {verifiedCount} verified
        </span>
      </div>
      <p className="text-sm text-gray-500 mb-4">
        Auto-cleared submissions are already verified. Only ones the engine
        flagged for review appear here.
      </p>

      {error && (
        <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
          {error}
        </p>
      )}

      {pending.length === 0 ? (
        <p className="text-gray-500">Nothing awaiting review</p>
      ) : (
        <div className="space-y-3 max-h-96 overflow-y-auto">
          {pending.map((r) => (
            <div key={r.uid} className="border border-amber-100 bg-amber-50 rounded-lg p-4">
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <p className="font-medium text-gray-900">{r.fullName}</p>
                  <p className="text-sm text-gray-700">
                    {DOC_LABEL[r.documentType] ?? r.documentType} ·{' '}
                    <span className="font-mono">{r.documentNumber}</span>
                    {r.institution ? ` · ${r.institution}` : ''}
                  </p>
                  {(r.province || r.district) && (
                    <p className="text-xs text-gray-600 mt-0.5">
                      {[r.tole, r.municipality, r.district && `${r.district}`,
                        r.ward && `Ward ${r.ward}`, r.province]
                        .filter(Boolean)
                        .join(', ')}
                    </p>
                  )}
                  <p className="text-xs text-gray-500 mt-1">
                    submitted{' '}
                    {formatDistanceToNow(new Date(r.submittedAt), {
                      addSuffix: true,
                    })}{' '}
                    · engine confidence {Math.round((r.confidence ?? 0) * 100)}%
                  </p>
                  {r.reasons && r.reasons.length > 0 && (
                    <ul className="mt-2 space-y-0.5">
                      {r.reasons.map((reason, i) => (
                        <li key={i} className="text-xs text-gray-600">
                          {reason}
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
                <div className="flex flex-col gap-2 shrink-0">
                  <button
                    onClick={() => decide(r, 'verified')}
                    disabled={busy.has(r.uid)}
                    className="bg-green-600 text-white px-3 py-1.5 rounded-lg text-xs font-medium hover:bg-green-700 disabled:opacity-50"
                  >
                    {busy.has(r.uid) ? '…' : 'Approve'}
                  </button>
                  <button
                    onClick={() => decide(r, 'rejected')}
                    disabled={busy.has(r.uid)}
                    className="bg-white border border-red-200 text-red-700 px-3 py-1.5 rounded-lg text-xs font-medium hover:bg-red-50 disabled:opacity-50"
                  >
                    Reject
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
