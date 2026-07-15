import { Bus } from '../types';

interface BusListProps {
  buses: Bus[];
  onSelect: (bus: Bus) => void;
  selectedBus: Bus | null;
}

export const BusList: React.FC<BusListProps> = ({ buses, onSelect, selectedBus }) => {
  return (
    <div className="space-y-2 max-h-96 overflow-y-auto">
      {buses.length === 0 ? (
        <div className="text-center py-8 text-gray-500">
          <svg className="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7h12m0 0l-4-4m4 4l4 4m-4-4v12m-12 0l4-4m-4 4l-4-4m0 16H7a2 2 0 01-2-2V5a2 2 0 012-2h12a2 2 0 012 2v12a2 2 0 01-2 2h-2" />
          </svg>
          <p className="mt-2">No active buses</p>
        </div>
      ) : (
        buses.map((bus) => (
          <div
            key={bus.id}
            onClick={() => onSelect(bus)}
            className={`p-4 rounded-lg cursor-pointer transition-colors ${
              selectedBus?.id === bus.id
                ? 'bg-blue-50 border border-blue-200'
                : 'bg-white border border-gray-100 hover:bg-gray-50'
            }`}
          >
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                <div className="w-10 h-10 rounded-full bg-green-100 flex items-center justify-center">
                  <span className="text-green-700 font-bold text-sm">{bus.id.slice(-3)}</span>
                </div>
                <div>
                  <p className="font-medium text-gray-900">Bus {bus.id}</p>
                  <p className="text-sm text-gray-500">Route: {bus.routeId}</p>
                </div>
              </div>
              <div className="text-right">
                <span className={`inline-flex px-2 py-1 text-xs font-medium rounded-full ${
                  bus.status === 'active' ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'
                }`}>
                  {bus.status}
                </span>
                <p className="text-xs text-gray-400 mt-1">
                  {bus.location.speed.toFixed(1)} km/h
                </p>
              </div>
            </div>
            <div className="mt-2 pt-2 border-t border-gray-100 flex justify-between text-sm text-gray-600">
              <span>Last seen: {new Date(bus.lastSeen).toLocaleTimeString()}</span>
              <span>Validator: {bus.validatorId}</span>
            </div>
          </div>
        ))
      )}
    </div>
  );
};