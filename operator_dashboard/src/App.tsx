import { useState } from 'react';
import { Routes, Route } from 'react-router-dom';
import { useBuses } from './hooks/useFirebase';
import { useTrips } from './hooks/useFirebase';
import { useAlerts } from './hooks/useFirebase';
import { useFraudAlerts } from './hooks/useFirebase';
import { useIncidents } from './hooks/useFirebase';
import { useComplaints } from './hooks/useFirebase';
import { useKyc } from './hooks/useFirebase';
import { useStops } from './hooks/useFirebase';
import { useRevenue } from './hooks/useFirebase';
import type { Bus } from './types';
import { LiveMap } from './components/LiveMap';
import { BusList } from './components/BusList';
import { TripFeed } from './components/TripFeed';
import { RevenueDashboard } from './components/RevenueDashboard';
import { AlertPanel } from './components/AlertPanel';
import { FraudPanel } from './components/FraudPanel';
import { IncidentPanel } from './components/IncidentPanel';
import { ComplaintPanel } from './components/ComplaintPanel';
import { KycPanel } from './components/KycPanel';
import { signOut } from 'firebase/auth';
import { auth } from './services/firebase';

function Dashboard() {
  const { buses, loading: busesLoading } = useBuses();
  const { trips, loading: tripsLoading } = useTrips();
  const { alerts, loading: alertsLoading } = useAlerts();
  const { fraud } = useFraudAlerts();
  const { incidents } = useIncidents();
  const { complaints } = useComplaints();
  const { records: kyc } = useKyc();
  const { stops } = useStops();
  const revenue = useRevenue(trips);
  const [selectedBus, setSelectedBus] = useState<Bus | null>(null);
  const [activeTab, setActiveTab] = useState<'map' | 'buses' | 'trips' | 'alerts' | 'fraud' | 'complaints' | 'kyc'>('map');

  revenue.activeBuses = buses.filter(b => b.status === 'active').length;

  if (busesLoading || tripsLoading || alertsLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-4 border-blue-500 border-t-transparent"></div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <header className="bg-white border-b border-gray-200 sticky top-0 z-10">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="flex items-center justify-between h-16">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center">
                <svg className="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M8 7h12m0 0l-4-4m4 4l4 4m-4-4v12m-12 0l4-4m-4 4l-4-4m0 16H7a2 2 0 01-2-2V5a2 2 0 012-2h12a2 2 0 012 2v12a2 2 0 01-2 2h-2" />
                </svg>
              </div>
              <h1 className="text-xl font-bold text-gray-900">जनयात्रा Operator Dashboard</h1>
            </div>
            <div className="flex items-center gap-4">
              <span className="text-sm text-gray-500">काठमाडौं उपत्यका यातायात</span>
              <div className="w-2 h-2 rounded-full bg-green-500 animate-pulse"></div>
              <span className="text-sm text-green-600">Live</span>
              <button
                onClick={() => signOut(auth)}
                className="text-sm text-gray-500 hover:text-gray-800 border border-gray-200 rounded-lg px-3 py-1"
              >
                Sign out
              </button>
            </div>
          </div>
          
          <div className="border-t border-gray-100">
            <nav className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8" aria-label="Tabs">
              <div className="flex overflow-x-auto">
                {[
                  { id: 'map', label: 'Live Map', icon: '🗺️' },
                  { id: 'buses', label: 'Buses', icon: '🚌' },
                  { id: 'trips', label: 'Trips', icon: '📋' },
                  { id: 'alerts', label: 'Alerts', icon: '🚨' },
                  { id: 'fraud', label: 'Fraud', icon: '🛡️' },
                  { id: 'complaints', label: 'Complaints', icon: '💬' },
                  { id: 'kyc', label: 'KYC', icon: '🪪' },
                ].map((tab) => (
                  <button
                    key={tab.id}
                    onClick={() => setActiveTab(tab.id as any)}
                    className={`flex items-center gap-2 px-4 py-3 text-sm font-medium border-b-2 transition-colors ${
                      activeTab === tab.id
                        ? 'border-blue-500 text-blue-600'
                        : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                    }`}
                  >
                    <span>{tab.icon}</span>
                    <span>{tab.label}</span>
                  </button>
                ))}
              </div>
            </nav>
          </div>
        </div>
      </header>

      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6">
        <RevenueDashboard revenue={revenue} />

        <div className="mt-6">
          {activeTab === 'map' && (
            <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
              <div className="lg:col-span-2">
                <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
                  <div className="p-4 border-b border-gray-100">
                    <h3 className="text-lg font-semibold text-gray-900">Live Bus Tracking</h3>
                  </div>
                  <div className="p-4">
                    <LiveMap buses={buses} stops={stops} />
                  </div>
                </div>
              </div>
              <div>
                <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
                  <div className="p-4 border-b border-gray-100">
                    <h3 className="text-lg font-semibold text-gray-900">Active Buses ({buses.filter(b => b.status === 'active').length})</h3>
                  </div>
                  <div className="p-4">
                    <BusList buses={buses} onSelect={setSelectedBus} selectedBus={selectedBus} />
                  </div>
                </div>
              </div>
            </div>
          )}

          {activeTab === 'buses' && (
            <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
              <div className="p-4 border-b border-gray-100">
                <h3 className="text-lg font-semibold text-gray-900">All Buses ({buses.length})</h3>
              </div>
              <div className="p-4">
                <BusList buses={buses} onSelect={setSelectedBus} selectedBus={selectedBus} />
              </div>
            </div>
          )}

          {activeTab === 'trips' && (
            <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
              <div className="p-4 border-b border-gray-100">
                <h3 className="text-lg font-semibold text-gray-900">Recent Trips ({trips.length})</h3>
              </div>
              <div className="p-4">
                <TripFeed trips={trips} />
              </div>
            </div>
          )}

          {activeTab === 'alerts' && (
            <div className="bg-white rounded-xl border border-gray-100 overflow-hidden">
              <div className="p-4 border-b border-gray-100">
                <h3 className="text-lg font-semibold text-gray-900">SOS Alerts</h3>
              </div>
              <div className="p-4">
                <AlertPanel alerts={alerts} />
              </div>
            </div>
          )}

          {activeTab === 'alerts' && (
            <div className="mt-6">
              <IncidentPanel incidents={incidents} />
            </div>
          )}

          {activeTab === 'fraud' && <FraudPanel alerts={fraud} />}

          {activeTab === 'complaints' && <ComplaintPanel complaints={complaints} />}

          {activeTab === 'kyc' && <KycPanel records={kyc} />}
        </div>
      </main>
    </div>
  );
}

function App() {
  return (
    <Routes>
      <Route path="/" element={<Dashboard />} />
    </Routes>
  );
}

export default App;