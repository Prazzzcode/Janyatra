import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../models/bus.dart';
import '../models/route.dart';
import '../models/stop.dart';
import '../models/trip.dart';
import '../models/user.dart';
import '../services/firebase_service.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());

/// The signed-in user's profile, live. The settlement worker decrements
/// `balance` from outside the app, so this must be a stream and not a one-shot
/// read — that live decrement is the whole point of the demo.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authProvider).firebaseUser?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(firebaseServiceProvider).watchUser(uid);
});

/// The user's trips, newest first. Populated by the settlement worker.
final userTripsProvider = StreamProvider<List<Trip>>((ref) {
  final uid = ref.watch(authProvider).firebaseUser?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(firebaseServiceProvider).watchUserTrips(uid);
});

/// The card we show on the balance card and encode into offline QR tickets.
final primaryCardUidProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  final uids = user?.cardUids ?? const <String>[];
  return uids.isEmpty ? null : uids.first;
});

/// Seeded reference data. Fetched once and cached for the session.
final stopsProvider = FutureProvider<List<Stop>>((ref) async {
  final stops = await ref.watch(firebaseServiceProvider).getStops();
  stops.sort((a, b) => a.name.compareTo(b.name));
  return stops;
});

final routesProvider = FutureProvider<List<TransitRoute>>((ref) {
  return ref.watch(firebaseServiceProvider).getRoutes();
});

/// The buses an operator has registered. Crew sign on to one of these; they
/// cannot invent a bus number.
final allBusIdsProvider = StreamProvider<List<String>>((ref) {
  return ref.watch(firebaseServiceProvider).watchAllBusIds();
});

/// One bus, live — its GPS drives the crew's route screen.
final busProvider = StreamProvider.family<Bus?, String>((ref, busId) {
  return ref.watch(firebaseServiceProvider).watchBus(busId);
});
