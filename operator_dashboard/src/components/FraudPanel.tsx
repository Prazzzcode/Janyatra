import { useState } from 'react';
import { ref, update, serverTimestamp } from 'firebase/database';
import { formatDistanceToNow } from 'date-fns';
import { db } from '../services/firebase';
import { FraudAlert, FraudKind } from '../types';

interface FraudPanelProps {
  alerts: FraudAlert[];
}

/// Each finding gets a plain-English label — an operator should not have to
/// know that `rapid_retap` means someone tapped twice in ten seconds.
const KIND_META: Record<FraudKind, { label: string; hint: string; tone: string }> = {
  missing_tap_out: {
    label: 'No exit tap',
    hint: 'Exit inferred from the bus GPS trail; fare is an estimate',
    tone: 'amber',
  },
  rapid_retap: {
    label: 'Rapid re-tap',
    hint: 'Same card tapped again within seconds',
    tone: 'amber',
  },
  card_shared: {
    label: 'Card sharing',
    hint: 'One card with an open trip tapped on a different bus',
    tone: 'red',
  },
  exit_without_entry: {
    label: 'Exit without entry',
    hint: 'Tapped out with no open trip',
    tone: 'amber',
  },
  unknown_card: {
    label: 'Unknown card',
    hint: 'Card is not linked to any passenger',
    tone: 'red',
  },
  card_lost: {
    label: 'Card reported lost',
    hint: 'Blocked at the cardholder’s request',
    tone: 'red',
  },
};

const TONE: Record<string, string> = {
  red: 'bg-red-50 border-red-100 text-red-800',
  amber: 'bg-amber-50 border-amber-100 text-amber-800',
};

export const FraudPanel: React.FC<FraudPanelProps> = ({ alerts }) => {
  const open = alerts.filter((a) => a.status === 'open');
  const [busy, setBusy] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);

  const dismiss = async (id: string) => {
    setBusy((prev) => new Set(prev).add(id));
    setError(null);
    try {
      await update(ref(db, `alerts/fraud/${id}`), {
        status: 'reviewed',
        reviewedAt: serverTimestamp(),
      });
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not dismiss');
    } finally {
      setBusy((prev) => {
        const next = new Set(prev);
        next.delete(id);
        return next;
      });
    }
  };

  return (
    <div className="bg-white rounded-xl border border-gray-100 p-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-900">
          Fraud &amp; Anomalies {open.length > 0 && `(${open.length})`}
        </h3>
        <span
          className={`inline-flex px-2 py-1 text-xs font-medium rounded-full ${
            open.length === 0
              ? 'bg-green-100 text-green-800'
              : 'bg-amber-100 text-amber-800'
          }`}
        >
          {open.length === 0 ? 'All Clear' : 'Review needed'}
        </span>
      </div>

      {error && (
        <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
          {error}
        </p>
      )}

      {open.length === 0 ? (
        <p className="text-gray-500">No anomalies detected</p>
      ) : (
        <div className="space-y-3 max-h-80 overflow-y-auto">
          {open.map((alert) => {
            const meta = KIND_META[alert.kind] ?? {
              label: alert.kind,
              hint: '',
              tone: 'amber',
            };
            return (
              <div
                key={alert.id}
                className={`border rounded-lg p-4 ${TONE[meta.tone] ?? TONE.amber}`}
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-medium">{meta.label}</p>
                    <p className="text-sm opacity-80 mt-0.5">{alert.detail}</p>
                    {meta.hint && (
                      <p className="text-xs opacity-60 mt-1">{meta.hint}</p>
                    )}
                    <p className="text-xs font-mono opacity-70 mt-2">
                      Card {alert.cardUid}
                    </p>
                  </div>
                  <div className="text-right shrink-0">
                    <p className="text-xs opacity-70">
                      {formatDistanceToNow(new Date(alert.timestamp), {
                        addSuffix: true,
                      })}
                    </p>
                    <button
                      onClick={() => dismiss(alert.id)}
                      disabled={busy.has(alert.id)}
                      className="mt-2 bg-white/70 hover:bg-white px-3 py-1 rounded-lg text-xs font-medium disabled:opacity-50"
                    >
                      {busy.has(alert.id) ? 'Saving…' : 'Reviewed'}
                    </button>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};
