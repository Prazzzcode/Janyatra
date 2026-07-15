import { useState } from 'react';
import { ref, update, serverTimestamp } from 'firebase/database';
import { formatDistanceToNow } from 'date-fns';
import { db } from '../services/firebase';
import { Incident, IncidentKind } from '../types';

interface IncidentPanelProps {
  incidents: Incident[];
}

const KIND_META: Record<IncidentKind, { label: string; icon: string; urgent: boolean }> = {
  sos: { label: 'Crew SOS', icon: '🆘', urgent: true },
  accident: { label: 'Accident', icon: '💥', urgent: true },
  harassment: { label: 'Harassment', icon: '⚠️', urgent: true },
  breakdown: { label: 'Breakdown', icon: '🔧', urgent: false },
  dispute: { label: 'Fare dispute', icon: '🧾', urgent: false },
};

export const IncidentPanel: React.FC<IncidentPanelProps> = ({ incidents }) => {
  const open = incidents.filter((i) => i.status === 'open');
  const [busy, setBusy] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);

  const resolve = async (id: string) => {
    setBusy((prev) => new Set(prev).add(id));
    setError(null);
    try {
      await update(ref(db, `alerts/incidents/${id}`), {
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

  const viewLocation = (incident: Incident) => {
    if (incident.lat == null || incident.lng == null) return;
    window.open(
      `https://www.google.com/maps?q=${incident.lat},${incident.lng}`,
      '_blank',
      'noopener,noreferrer',
    );
  };

  return (
    <div className="bg-white rounded-xl border border-gray-100 p-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-900">
          Crew Reports {open.length > 0 && `(${open.length})`}
        </h3>
        <span
          className={`inline-flex px-2 py-1 text-xs font-medium rounded-full ${
            open.length === 0
              ? 'bg-green-100 text-green-800'
              : 'bg-red-100 text-red-800 animate-pulse'
          }`}
        >
          {open.length === 0 ? 'All Clear' : 'Action needed'}
        </span>
      </div>

      {error && (
        <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
          {error}
        </p>
      )}

      {open.length === 0 ? (
        <p className="text-gray-500">No open crew reports</p>
      ) : (
        <div className="space-y-3 max-h-80 overflow-y-auto">
          {open.map((incident) => {
            const meta = KIND_META[incident.kind] ?? {
              label: incident.kind,
              icon: '❓',
              urgent: false,
            };
            return (
              <div
                key={incident.id}
                className={`border rounded-lg p-4 ${
                  meta.urgent
                    ? 'bg-red-50 border-red-100'
                    : 'bg-amber-50 border-amber-100'
                }`}
              >
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-medium text-gray-900">
                      <span className="mr-1">{meta.icon}</span>
                      {meta.label}
                    </p>
                    <p className="text-sm text-gray-700 mt-0.5">
                      {incident.crewName} ({incident.role}) · Bus {incident.busId}
                    </p>
                    {incident.note && (
                      <p className="text-sm text-gray-600 mt-1 italic">
                        “{incident.note}”
                      </p>
                    )}
                  </div>
                  <div className="text-right shrink-0">
                    <p className="text-xs text-gray-500">
                      {formatDistanceToNow(new Date(incident.timestamp), {
                        addSuffix: true,
                      })}
                    </p>
                  </div>
                </div>
                <div className="mt-3 pt-3 border-t border-black/5 flex gap-2">
                  <button
                    onClick={() => viewLocation(incident)}
                    disabled={incident.lat == null}
                    className="flex-1 bg-gray-900 text-white py-2 px-3 rounded-lg text-sm font-medium hover:bg-gray-800 disabled:opacity-40 disabled:cursor-not-allowed"
                  >
                    {incident.lat == null ? 'No location' : 'View Location'}
                  </button>
                  <button
                    onClick={() => resolve(incident.id)}
                    disabled={busy.has(incident.id)}
                    className="flex-1 bg-white/70 hover:bg-white py-2 px-3 rounded-lg text-sm font-medium disabled:opacity-50"
                  >
                    {busy.has(incident.id) ? 'Saving…' : 'Mark Resolved'}
                  </button>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
};
