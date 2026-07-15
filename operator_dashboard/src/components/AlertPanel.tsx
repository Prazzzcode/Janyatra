import { useState } from 'react';
import { ref, update, serverTimestamp } from 'firebase/database';
import { formatDistanceToNow } from 'date-fns';
import { db } from '../services/firebase';
import { Alert } from '../types';

interface AlertPanelProps {
  alerts: Alert[];
}

export const AlertPanel: React.FC<AlertPanelProps> = ({ alerts }) => {
  const activeAlerts = alerts.filter((a) => a.status === 'active');
  const [resolving, setResolving] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);

  const markResolved = async (alertId: string) => {
    setResolving((prev) => new Set(prev).add(alertId));
    setError(null);
    try {
      await update(ref(db, `alerts/sos/${alertId}`), {
        status: 'resolved',
        resolvedAt: serverTimestamp(),
      });
      // The alert disappears on its own: useAlerts is a live listener, and this
      // component filters on status === 'active'.
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Could not resolve the alert');
    } finally {
      setResolving((prev) => {
        const next = new Set(prev);
        next.delete(alertId);
        return next;
      });
    }
  };

  const viewLocation = (alert: Alert) => {
    window.open(
      `https://www.google.com/maps?q=${alert.lat},${alert.lng}`,
      '_blank',
      'noopener,noreferrer',
    );
  };

  if (activeAlerts.length === 0) {
    return (
      <div className="bg-white rounded-xl border border-gray-100 p-6">
        <div className="flex items-center justify-between">
          <h3 className="text-lg font-semibold text-gray-900">SOS Alerts</h3>
          <span className="inline-flex px-2 py-1 text-xs font-medium rounded-full bg-green-100 text-green-800">
            All Clear
          </span>
        </div>
        <p className="text-gray-500 mt-2">No active emergency alerts</p>
      </div>
    );
  }

  return (
    <div className="bg-white rounded-xl border border-gray-100 p-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-gray-900 flex items-center gap-2">
          <svg className="w-5 h-5 text-red-500" fill="currentColor" viewBox="0 0 20 20">
            <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clipRule="evenodd" />
          </svg>
          SOS Alerts ({activeAlerts.length})
        </h3>
        <span className="inline-flex px-2 py-1 text-xs font-medium rounded-full bg-red-100 text-red-800 animate-pulse">
          Active
        </span>
      </div>

      {error && (
        <p className="mb-3 text-sm text-red-700 bg-red-50 border border-red-100 rounded-lg p-2">
          {error}
        </p>
      )}

      <div className="space-y-3 max-h-64 overflow-y-auto">
        {activeAlerts.map((alert) => {
          const isResolving = resolving.has(alert.id);
          return (
            <div key={alert.id} className="bg-red-50 border border-red-100 rounded-lg p-4">
              <div className="flex items-start justify-between">
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-red-100 flex items-center justify-center animate-pulse">
                    <svg className="w-5 h-5 text-red-600" fill="currentColor" viewBox="0 0 20 20">
                      <path fillRule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clipRule="evenodd" />
                    </svg>
                  </div>
                  <div>
                    <p className="font-medium text-red-900">Emergency Alert</p>
                    <p className="text-sm text-red-700">User: {alert.userId.slice(0, 8)}...</p>
                  </div>
                </div>
                <div className="text-right">
                  <p className="text-xs text-red-600">
                    {formatDistanceToNow(new Date(alert.timestamp), { addSuffix: true })}
                  </p>
                  <p className="text-xs text-gray-500">Trip: {alert.tripId.slice(0, 8)}</p>
                </div>
              </div>
              <div className="mt-3 pt-3 border-t border-red-100 flex gap-2">
                <button
                  onClick={() => viewLocation(alert)}
                  className="flex-1 bg-red-600 text-white py-2 px-3 rounded-lg text-sm font-medium hover:bg-red-700 transition-colors"
                >
                  View Location
                </button>
                <button
                  onClick={() => markResolved(alert.id)}
                  disabled={isResolving}
                  className="flex-1 bg-gray-100 text-gray-700 py-2 px-3 rounded-lg text-sm font-medium hover:bg-gray-200 transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                >
                  {isResolving ? 'Resolving…' : 'Mark Resolved'}
                </button>
              </div>
            </div>
          );
        })}
      </div>
    </div>
  );
};
