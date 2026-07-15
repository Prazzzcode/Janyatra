import { useState, useEffect } from 'react';
import { ref, onValue, query, orderByChild, limitToLast } from 'firebase/database';
import { db } from '../services/firebase';
import { Bus, Trip, Alert, Stop, Route, RevenueData, FraudAlert, Incident, Complaint, KycRecord } from '../types';

export function useBuses() {
  const [buses, setBuses] = useState<Bus[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const busesRef = ref(db, 'buses');
    const unsubscribe = onValue(busesRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const busesList = Object.entries(data).map(([id, v]: [string, any]) => ({
          id,
          ...v,
        })) as Bus[];
        setBuses(busesList);
      } else {
        setBuses([]);
      }
      setLoading(false);
    });
    return () => unsubscribe();
  }, []);

  return { buses, loading };
}

export function useTrips(limit = 50) {
  const [trips, setTrips] = useState<Trip[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const tripsRef = query(ref(db, 'trips'), orderByChild('createdAt'), limitToLast(limit));
    const unsubscribe = onValue(tripsRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const tripsList = Object.entries(data)
          .map(([id, v]: [string, any]) => ({ id, ...v }))
          .reverse() as Trip[];
        setTrips(tripsList);
      } else {
        setTrips([]);
      }
      setLoading(false);
    });
    return () => unsubscribe();
  }, [limit]);

  return { trips, loading };
}

export function useAlerts() {
  const [alerts, setAlerts] = useState<Alert[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const alertsRef = query(ref(db, 'alerts/sos'), orderByChild('timestamp'), limitToLast(20));
    const unsubscribe = onValue(alertsRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const alertsList = Object.entries(data)
          .map(([id, v]: [string, any]) => ({ id, ...v }))
          .reverse() as Alert[];
        setAlerts(alertsList);
      } else {
        setAlerts([]);
      }
      setLoading(false);
    });
    return () => unsubscribe();
  }, []);

  return { alerts, loading };
}

export function useFraudAlerts(limit = 30) {
  const [fraud, setFraud] = useState<FraudAlert[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const q = query(
      ref(db, 'alerts/fraud'),
      orderByChild('timestamp'),
      limitToLast(limit),
    );
    const unsubscribe = onValue(q, (snapshot) => {
      const data = snapshot.val();
      setFraud(
        data
          ? (Object.entries(data)
              .map(([id, v]: [string, any]) => ({ id, ...v }))
              .reverse() as FraudAlert[])
          : [],
      );
      setLoading(false);
    });
    return () => unsubscribe();
  }, [limit]);

  return { fraud, loading };
}

export function useIncidents(limit = 30) {
  const [incidents, setIncidents] = useState<Incident[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const q = query(
      ref(db, 'alerts/incidents'),
      orderByChild('timestamp'),
      limitToLast(limit),
    );
    const unsubscribe = onValue(q, (snapshot) => {
      const data = snapshot.val();
      setIncidents(
        data
          ? (Object.entries(data)
              .map(([id, v]: [string, any]) => ({ id, ...v }))
              .reverse() as Incident[])
          : [],
      );
      setLoading(false);
    });
    return () => unsubscribe();
  }, [limit]);

  return { incidents, loading };
}

export function useComplaints(limit = 40) {
  const [complaints, setComplaints] = useState<Complaint[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const q = query(
      ref(db, 'alerts/complaints'),
      orderByChild('timestamp'),
      limitToLast(limit),
    );
    const unsubscribe = onValue(q, (snapshot) => {
      const data = snapshot.val();
      setComplaints(
        data
          ? (Object.entries(data)
              .map(([id, v]: [string, any]) => ({ id, ...v }))
              .reverse() as Complaint[])
          : [],
      );
      setLoading(false);
    });
    return () => unsubscribe();
  }, [limit]);

  return { complaints, loading };
}

export function useKyc() {
  const [records, setRecords] = useState<KycRecord[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const unsubscribe = onValue(ref(db, 'kyc'), (snapshot) => {
      const data = snapshot.val();
      setRecords(
        data
          ? (Object.entries(data).map(([uid, v]: [string, any]) => ({
              uid,
              ...v,
            })) as KycRecord[])
          : [],
      );
      setLoading(false);
    });
    return () => unsubscribe();
  }, []);

  return { records, loading };
}

export function useStops() {
  const [stops, setStops] = useState<Stop[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const stopsRef = ref(db, 'stops');
    const unsubscribe = onValue(stopsRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const stopsList = Object.entries(data).map(([id, v]: [string, any]) => ({
          id,
          ...v,
        })) as Stop[];
        setStops(stopsList);
      } else {
        setStops([]);
      }
      setLoading(false);
    });
    return () => unsubscribe();
  }, []);

  return { stops, loading };
}

export function useRoutes() {
  const [routes, setRoutes] = useState<Route[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const routesRef = ref(db, 'routes');
    const unsubscribe = onValue(routesRef, (snapshot) => {
      const data = snapshot.val();
      if (data) {
        const routesList = Object.entries(data).map(([id, v]: [string, any]) => ({
          id,
          ...v,
        })) as Route[];
        setRoutes(routesList);
      } else {
        setRoutes([]);
      }
      setLoading(false);
    });
    return () => unsubscribe();
  }, []);

  return { routes, loading };
}

export function useRevenue(trips: Trip[]) {
  const [revenue, setRevenue] = useState<RevenueData>({
    totalToday: 0,
    totalWeek: 0,
    totalMonth: 0,
    tripsToday: 0,
    activeBuses: 0,
    activeTrips: 0,
  });

  useEffect(() => {
    const now = Date.now();
    const todayStart = new Date().setHours(0, 0, 0, 0);
    const weekStart = now - 7 * 24 * 60 * 60 * 1000;
    const monthStart = now - 30 * 24 * 60 * 60 * 1000;

    let totalToday = 0;
    let totalWeek = 0;
    let totalMonth = 0;
    let tripsToday = 0;
    let activeTrips = 0;

    trips.forEach((trip) => {
      const fare = trip.fare || 0;
      const createdAt = trip.createdAt || 0;

      if (createdAt >= monthStart) totalMonth += fare;
      if (createdAt >= weekStart) totalWeek += fare;
      if (createdAt >= todayStart) {
        totalToday += fare;
        tripsToday++;
      }
      if (trip.status === 'active') activeTrips++;
    });

    setRevenue({
      totalToday,
      totalWeek,
      totalMonth,
      tripsToday,
      activeBuses: 0,
      activeTrips,
    });
  }, [trips]);

  return revenue;
}