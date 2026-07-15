import { useState } from 'react';
import { ref, update, serverTimestamp } from 'firebase/database';
import { formatDistanceToNow } from 'date-fns';
import { db } from '../services/firebase';
import { Complaint } from '../types';

interface ComplaintPanelProps {
  complaints: Complaint[];
}

/// The AI triage is only worth anything if the operator can see it at a glance:
/// urgent first, category as a badge, the passenger's own words underneath.
export const ComplaintPanel: React.FC<ComplaintPanelProps> = ({ complaints }) => {
  const open = complaints
    .filter((c) => c.status === 'open')
    .sort((a, b) => Number(b.urgent) - Number(a.urgent) || b.timestamp - a.timestamp);

  const [busy, setBusy] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);

  const resolve = async (id: string) => {
    setBusy((prev) => new Set(prev).add(id));
    setError(null);
    try {
      await update(ref(db, `alerts/complaints/${id}`), {
        status: 'resolved',
        resolvedAt: serverTimestamp(),
      });
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not resolve');
    } finally {
      setBusy((prev) => {
        const next = new Set(prev);
        next.delete(id);
        return next;
      });
    }
  };

  const urgentCount = open.filter((c) => c.urgent).length;

  return (
    <div className="bg-white rounded-xl border border-gray-100 p-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-900">
          Passenger Complaints {open.length > 0 && `(${open.length})`}
        </h3>
        {urgentCount > 0 ? (
          <span className="inline-flex px-2 py-1 text-xs font-medium rounded-full bg-red-100 text-red-800 animate-pulse">
            {urgentCount} urgent
          </span>
        ) : (
          <span className="inline-flex px-2 py-1 text-xs font-medium rounded-full bg-green-100 text-green-800">
            {open.length === 0 ? 'All Clear' : 'Routine'}
          </span>
        )}
      </div>

      {error && (
        <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
          {error}
        </p>
      )}

      {open.length === 0 ? (
        <p className="text-gray-500">No open complaints</p>
      ) : (
        <div className="space-y-3 max-h-96 overflow-y-auto">
          {open.map((c) => (
            <div
              key={c.id}
              className={`border rounded-lg p-4 ${
                c.urgent
                  ? 'bg-red-50 border-red-100'
                  : 'bg-gray-50 border-gray-100'
              }`}
            >
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <div className="flex items-center gap-2 flex-wrap">
                    <span
                      className={`inline-flex px-2 py-0.5 text-xs font-semibold rounded-full ${
                        c.urgent
                          ? 'bg-red-600 text-white'
                          : 'bg-blue-100 text-blue-800'
                      }`}
                    >
                      {c.categoryLabel}
                    </span>
                    {c.urgent && (
                      <span className="text-xs font-bold text-red-700">
                        URGENT
                      </span>
                    )}
                    <span className="text-xs text-gray-500">
                      auto-tagged · {Math.round((c.confidence ?? 0) * 100)}% match
                    </span>
                  </div>
                  <p className="text-sm text-gray-800 mt-2 italic">“{c.text}”</p>
                  <p className="text-xs text-gray-500 mt-2">
                    {c.busId ? `Bus ${c.busId} · ` : ''}
                    {formatDistanceToNow(new Date(c.timestamp), {
                      addSuffix: true,
                    })}
                  </p>
                </div>
                <button
                  onClick={() => resolve(c.id)}
                  disabled={busy.has(c.id)}
                  className="shrink-0 bg-white hover:bg-gray-100 border border-gray-200 px-3 py-1.5 rounded-lg text-xs font-medium disabled:opacity-50"
                >
                  {busy.has(c.id) ? 'Saving…' : 'Resolve'}
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
