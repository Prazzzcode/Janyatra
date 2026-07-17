import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../models/crew.dart';
import '../models/trip.dart';
import '../services/crew_service.dart';

final crewServiceProvider = Provider((ref) => CrewService());

/// The signed-in user's phone, without the +977 country code — the key crew
/// records are stored under.
final currentPhoneProvider = Provider<String?>((ref) {
  final phone = ref.watch(authProvider).firebaseUser?.phoneNumber;
  if (phone == null) return null;
  return phone.replaceFirst('+977', '').trim();
});

/// Non-null when whoever just logged in is registered crew rather than a
/// passenger. This is the switch that decides which app they see.
///
/// It also claims the crew seat: `watchCrewClaimed` stamps this login's uid onto
/// the seeded `/crew/<phone>` record before handing it over, because every
/// crew-gated rule keys off `/crew/<phone>/uid === auth.uid`. Without the claim
/// the whole crew app is permission-denied.
final crewMemberProvider = StreamProvider<CrewMember?>((ref) {
  final phone = ref.watch(currentPhoneProvider);
  final uid = ref.watch(authProvider).firebaseUser?.uid;
  if (phone == null || uid == null) return Stream.value(null);
  return ref.watch(crewServiceProvider).watchCrewClaimed(phone, uid);
});

/// The crew record for *this* session, with no stale data from the last one.
///
/// `AsyncValue.value` deliberately retains the previous value while a provider
/// reloads. That is usually a feature, but across a sign-out it is a security
/// bug: log out as one driver, log in as someone else, and for the frames
/// before the new stream emits the app still believes it is the old driver —
/// and the router hands them that driver's shell and shift.
///
/// `unwrapPrevious()` strips the carried-over value, so a reload reads as a
/// genuine "don't know yet" rather than a confident wrong answer.
final _crewAsyncProvider = Provider<AsyncValue<CrewMember?>>((ref) {
  return ref.watch(crewMemberProvider).unwrapPrevious();
});

/// True once we know the answer either way. The router must not send a driver
/// to the passenger app just because the crew lookup has not resolved yet.
final roleResolvedProvider = Provider<bool>((ref) {
  final auth = ref.watch(authProvider);
  if (auth.firebaseUser == null) return true; // signed out: nothing to resolve
  return !ref.watch(_crewAsyncProvider).isLoading;
});

final isCrewProvider = Provider<bool>((ref) {
  return ref.watch(_crewAsyncProvider).valueOrNull != null;
});

/// The crew member driving the UI. Every crew screen reads this, never
/// `crewMemberProvider` directly, so none of them can render a previous
/// session's driver.
final currentCrewProvider = Provider<CrewMember?>((ref) {
  return ref.watch(_crewAsyncProvider).valueOrNull;
});

/// The shift the crew member is currently signed on to, if any.
final currentShiftProvider = StreamProvider<Shift?>((ref) {
  final shiftId = ref.watch(currentCrewProvider)?.shiftId;
  if (shiftId == null) return Stream.value(null);
  return ref.watch(crewServiceProvider).watchShift(shiftId);
});

/// Every trip on the crew's bus, newest first.
final busTripsProvider = StreamProvider<List<Trip>>((ref) {
  final busId = ref.watch(currentCrewProvider)?.busId;
  if (busId == null) return Stream.value(const []);
  return ref.watch(crewServiceProvider).watchTripsOnBus(busId);
});

/// The passengers physically aboard right now: trips opened and not yet closed.
final onboardTripsProvider = Provider<List<Trip>>((ref) {
  final trips = ref.watch(busTripsProvider).value ?? const <Trip>[];
  return trips.where((t) => t.status == TripStatus.active).toList();
});

/// Fares collected on this bus today — what a driver is accountable for.
final shiftRevenueProvider = Provider<double>((ref) {
  final trips = ref.watch(busTripsProvider).value ?? const <Trip>[];
  final shiftStart = ref.watch(currentShiftProvider).value?.startedAt;
  if (shiftStart == null) return 0;

  return trips
      .where((t) => t.createdAt.isAfter(shiftStart))
      .fold<double>(0, (sum, t) => sum + (t.fare ?? 0));
});
