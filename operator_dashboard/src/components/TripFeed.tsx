import { Trip } from '../types';

interface TripFeedProps {
  trips: Trip[];
}

export const TripFeed: React.FC<TripFeedProps> = ({ trips }) => {
  const recentTrips = trips.slice(0, 20);

  return (
    <div className="space-y-2 max-h-96 overflow-y-auto">
      {recentTrips.length === 0 ? (
        <div className="text-center py-8 text-gray-500">
          <svg className="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4" />
          </svg>
          <p className="mt-2">No trips yet</p>
        </div>
      ) : (
        recentTrips.map((trip) => (
          <div key={trip.id} className="bg-white border border-gray-100 rounded-lg p-4 hover:bg-gray-50 transition-colors">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-3">
                <div className={`w-8 h-8 rounded-full flex items-center justify-center ${
                  trip.status === 'completed' ? 'bg-green-100' : 
                  trip.status === 'active' ? 'bg-blue-100' : 'bg-yellow-100'
                }`}>
                  <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7h12m0 0l-4-4m4 4l4 4m-4-4v12m-12 0l4-4m-4 4l-4-4m0 16H7a2 2 0 01-2-2V5a2 2 0 012-2h12a2 2 0 012 2v12a2 2 0 01-2 2h-2" />
                  </svg>
                </div>
                <div>
                  <p className="font-medium text-gray-900">
                    {trip.tapIn?.stopName || 'Unknown'} → {trip.tapOut?.stopName || 'In Progress'}
                  </p>
                  <p className="text-sm text-gray-500">
                    Bus: {trip.busId} | Card: {trip.cardUid.slice(-8)}
                  </p>
                </div>
              </div>
              <div className="text-right">
                <span className={`inline-flex px-2 py-1 text-xs font-medium rounded-full ${
                  trip.status === 'completed' ? 'bg-green-100 text-green-800' :
                  trip.status === 'active' ? 'bg-blue-100 text-blue-800' :
                  'bg-yellow-100 text-yellow-800'
                }`}>
                  {trip.status}
                </span>
                {trip.fare && (
                  <p className="mt-1 font-bold text-green-600">रु {trip.fare.toFixed(0)}</p>
                )}
              </div>
            </div>
            <div className="mt-3 pt-3 border-t border-gray-100 flex justify-between text-sm text-gray-500">
              <span>{trip.distanceKm ? `${trip.distanceKm.toFixed(1)} km` : 'Calculating...'}</span>
              <span>{new Date(trip.createdAt).toLocaleString()}</span>
              {trip.completedAt && <span>Ended: {new Date(trip.completedAt).toLocaleTimeString()}</span>}
            </div>
          </div>
        ))
      )}
    </div>
  );
};