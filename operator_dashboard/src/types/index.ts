export interface Stop {
  id: string;
  name: string;
  nameNe: string;
  lat: number;
  lng: number;
  zone: string;
  routeIds: string[];
}

export interface Route {
  id: string;
  name: string;
  nameNe: string;
  stopIds: string[];
  baseFare: number;
  perKmRate: number;
  color: string;
}

export interface BusLocation {
  lat: number;
  lng: number;
  speed: number;
  bearing: number;
  timestamp: number;
}

export interface Bus {
  id: string;
  routeId: string;
  validatorId: string;
  location: BusLocation;
  status: 'active' | 'inactive' | 'maintenance';
  lastSeen: number;
}

export interface Trip {
  id: string;
  userId: string;
  cardUid: string;
  busId: string;
  tapIn: TapEvent;
  tapOut?: TapEvent;
  distanceKm?: number;
  fare?: number;
  status: 'active' | 'completed' | 'incomplete' | 'flagged';
  createdAt: number;
  completedAt?: number;
  /** Exit inferred from the bus GPS trail because no exit tap arrived. */
  exitEstimated?: boolean;
  /** Paid with emergency credit because the balance was short. */
  creditUsed?: number;
  /** Anti-fraud findings, e.g. 'missing_tap_out'. */
  flags?: string[];
}

export type FraudKind =
  | 'missing_tap_out'
  | 'rapid_retap'
  | 'card_shared'
  | 'exit_without_entry'
  | 'unknown_card'
  | 'card_lost';

export interface FraudAlert {
  id: string;
  kind: FraudKind;
  cardUid: string;
  detail: string;
  tripId?: string;
  timestamp: number;
  status: 'open' | 'reviewed';
}

export interface TapEvent {
  stopId: string;
  stopName: string;
  stopNameNe: string;
  lat: number;
  lng: number;
  timestamp: number;
}

export interface Alert {
  id: string;
  userId: string;
  tripId: string;
  lat: number;
  lng: number;
  timestamp: number;
  status: 'active' | 'resolved';
}

export interface RevenueData {
  totalToday: number;
  totalWeek: number;
  totalMonth: number;
  tripsToday: number;
  activeBuses: number;
  activeTrips: number;
}
export type IncidentKind =
  | 'sos'
  | 'breakdown'
  | 'accident'
  | 'harassment'
  | 'dispute';

export interface Incident {
  id: string;
  crewPhone: string;
  crewName: string;
  role: 'driver' | 'conductor';
  busId: string;
  kind: IncidentKind;
  note?: string;
  lat?: number;
  lng?: number;
  timestamp: number;
  status: 'open' | 'resolved';
}

export interface Complaint {
  id: string;
  userId: string;
  text: string;
  category: string;
  categoryLabel: string;
  urgent: boolean;
  confidence?: number;
  matched?: string[];
  allCategories?: string[];
  busId?: string;
  tripId?: string;
  timestamp: number;
  status: 'open' | 'resolved';
}

export interface KycRecord {
  uid: string;
  fullName: string;
  dob?: number;
  gender?: string;
  occupation?: string;
  province?: string;
  district?: string;
  municipality?: string;
  ward?: number;
  tole?: string;
  documentType: string;
  documentNumber: string;
  institution?: string;
  status: 'unverified' | 'pending' | 'verified' | 'rejected';
  reasons?: string[];
  confidence?: number;
  photoAttached?: boolean;
  submittedAt: number;
  decidedAt?: number;
}
