import 'package:firebase_database/firebase_database.dart';
import 'package:uuid/uuid.dart';

import '../models/crew.dart';
import '../models/trip.dart';
import '../models/user.dart';

/// What a conductor sees when they check a card: is it real, is it active, does
/// it have money, and is the system already suspicious of it.
class CardCheck {
  final String cardUid;
  final bool found;
  final String? ownerName;
  final UserType? ownerType;
  final double? balance;
  final double outstandingCredit;
  final String status; // active | blocked | lost
  final bool suspended;
  final Trip? activeTrip;
  final List<String> fraudFlags;

  const CardCheck({
    required this.cardUid,
    required this.found,
    this.ownerName,
    this.ownerType,
    this.balance,
    this.outstandingCredit = 0,
    this.status = 'unknown',
    this.suspended = false,
    this.activeTrip,
    this.fraudFlags = const [],
  });

  bool get ok =>
      found && status == 'active' && !suspended && fraudFlags.isEmpty;

  /// The single line a conductor reads in two seconds.
  String get verdict {
    if (!found) return 'Card not registered';
    if (status == 'lost') return 'REPORTED LOST — confiscate';
    if (status == 'blocked') return 'BLOCKED';
    if (suspended) return 'Suspended — unpaid credit';
    if (fraudFlags.isNotEmpty) return 'Flagged: ${fraudFlags.first}';
    if (activeTrip != null) return 'On board since ${activeTrip!.tapIn.stopName}';
    return 'Valid — not currently on a trip';
  }
}

class CrewService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  static const _uuid = Uuid();

  static Map<String, dynamic> _asMap(Object? value) =>
      _deepConvert(value) as Map<String, dynamic>;

  static Object? _deepConvert(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final e in value.entries)
          e.key.toString(): _deepConvert(e.value),
      };
    }
    if (value is List) return value.map(_deepConvert).toList();
    return value;
  }

  // ----------------------------------------------------------------- crew

  /// Crew are seeded by phone, so this is how the app learns that whoever just
  /// logged in is a driver rather than a passenger.
  Stream<CrewMember?> watchCrewByPhone(String phone) {
    return _db.child('crew/$phone').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return CrewMember.fromJson({
        'phone': phone,
        ..._asMap(event.snapshot.value),
      });
    });
  }

  /// Records the Firebase uid against the seeded crew record on first login.
  Future<void> claimCrewUid(String phone, String uid) async {
    await _db.child('crew/$phone/uid').set(uid);
  }

  /// Like [watchCrewByPhone], but first stamps [uid] onto the seeded crew
  /// record if it isn't already there.
  ///
  /// Every crew-gated security rule checks `/crew/<phone>/uid === auth.uid`, so
  /// a record that still carries no uid (the state seed_data.py leaves it in)
  /// makes the ENTIRE crew app permission-denied — shifts, the live board, card
  /// check, everything. We withhold the record from the app until the claim has
  /// actually landed: emitting a still-unclaimed record would let a screen open
  /// a `/trips` or `/shifts` listener that the rules reject, and a rejected RTDB
  /// listener never retries on its own.
  Stream<CrewMember?> watchCrewClaimed(String phone, String uid) async* {
    await for (final member in watchCrewByPhone(phone)) {
      if (member == null) {
        yield null;
        continue;
      }
      if (member.uid == uid) {
        yield member;
        continue;
      }
      // First login (or a re-claim after signing in on a new account): claim
      // the seat, then wait for watchCrewByPhone to re-fire with uid populated
      // rather than emitting a record every downstream read would still reject.
      try {
        await claimCrewUid(phone, uid);
      } catch (_) {
        // The shipped rules permit this write, so a failure here is unexpected.
        // Surface the record so the screen shows the real error instead of
        // hanging on the splash forever.
        yield member;
      }
    }
  }

  // --------------------------------------------------------------- shifts

  Future<Shift> startShift(CrewMember crew, String busId) async {
    final shiftId = _uuid.v4();
    final shift = {
      'crewPhone': crew.phone,
      'crewName': crew.name,
      'role': crew.role.name,
      'busId': busId,
      'startedAt': ServerValue.timestamp,
      'tripsServed': 0,
      'revenue': 0,
    };

    await _db.child('shifts/$shiftId').set(shift);
    await _db.child('crew/${crew.phone}').update({
      'busId': busId,
      'shiftId': shiftId,
    });

    // The bus carries its crew, so a passenger SOS can name the driver — which
    // is exactly what the safety spec asks for and what we could not do before.
    await _db.child('buses/$busId/crew/${crew.role.name}').set({
      'phone': crew.phone,
      'name': crew.name,
    });
    await _db.child('buses/$busId/status').set('active');

    return Shift(
      id: shiftId,
      crewPhone: crew.phone,
      crewName: crew.name,
      role: crew.role,
      busId: busId,
      startedAt: DateTime.now(),
    );
  }

  Future<void> endShift(CrewMember crew) async {
    final shiftId = crew.shiftId;
    final busId = crew.busId;

    if (shiftId != null) {
      await _db.child('shifts/$shiftId/endedAt').set(ServerValue.timestamp);
    }
    if (busId != null) {
      await _db.child('buses/$busId/crew/${crew.role.name}').remove();
    }
    await _db.child('crew/${crew.phone}').update({
      'busId': null,
      'shiftId': null,
    });
  }

  Stream<Shift?> watchShift(String shiftId) {
    return _db.child('shifts/$shiftId').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return Shift.fromJson({
        'id': shiftId,
        ..._asMap(event.snapshot.value),
      });
    });
  }

  // ------------------------------------------------------------ live board

  /// Every trip currently open on this bus — the passengers physically aboard.
  Stream<List<Trip>> watchTripsOnBus(String busId) {
    return _db
        .child('trips')
        .orderByChild('busId')
        .equalTo(busId)
        .onValue
        .map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return <Trip>[];
      return data.entries
          .map((e) => Trip.fromJson({'id': e.key, ..._asMap(e.value)}))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  // ----------------------------------------------------------- occupancy

  Future<void> setOccupancy(String busId, Occupancy occupancy) async {
    await _db.child('buses/$busId').update({
      'occupancy': occupancy.name,
      'occupancyAt': ServerValue.timestamp,
    });
  }

  // ----------------------------------------------------------- incidents

  Future<void> reportIncident({
    required CrewMember crew,
    required IncidentKind kind,
    String note = '',
    double? lat,
    double? lng,
  }) async {
    await _db.child('alerts/incidents').push().set({
      'crewPhone': crew.phone,
      'crewName': crew.name,
      'role': crew.role.name,
      'busId': crew.busId ?? 'unknown',
      'kind': kind.name,
      'note': note,
      'lat': lat,
      'lng': lng,
      'timestamp': ServerValue.timestamp,
      'status': 'open',
    });
  }

  // ---------------------------------------------------------- card check

  /// The inspector flow: one card UID in, one verdict out.
  Future<CardCheck> checkCard(String cardUid) async {
    final cardSnap = await _db.child('cards/$cardUid').get();
    if (!cardSnap.exists) {
      return CardCheck(cardUid: cardUid, found: false);
    }
    final card = _asMap(cardSnap.value);

    final ownerUid = card['ownerUid'] as String?;
    AppUser? owner;
    if (ownerUid != null) {
      final userSnap = await _db.child('users/$ownerUid').get();
      if (userSnap.exists) {
        owner = AppUser.fromJson({
          'uid': ownerUid,
          ..._asMap(userSnap.value),
        });
      }
    }

    // Any open trip on this card means the holder is currently aboard.
    final tripsSnap = await _db
        .child('trips')
        .orderByChild('cardUid')
        .equalTo(cardUid)
        .get();
    Trip? activeTrip;
    if (tripsSnap.exists) {
      for (final child in tripsSnap.children) {
        final trip = Trip.fromJson({
          'id': child.key,
          ..._asMap(child.value),
        });
        if (trip.status == TripStatus.active) {
          activeTrip = trip;
          break;
        }
      }
    }

    // Unreviewed anti-fraud findings against this card.
    final fraudSnap = await _db.child('alerts/fraud').get();
    final flags = <String>[];
    if (fraudSnap.exists) {
      for (final child in fraudSnap.children) {
        final alert = _asMap(child.value);
        if (alert['cardUid'] == cardUid && alert['status'] == 'open') {
          flags.add(alert['kind'] as String? ?? 'unknown');
        }
      }
    }

    return CardCheck(
      cardUid: cardUid,
      found: true,
      ownerName: owner?.name,
      ownerType: owner?.type,
      balance: owner?.balance,
      outstandingCredit: owner?.outstandingCredit ?? 0,
      status: card['status'] as String? ?? 'unknown',
      suspended: card['suspendedForCredit'] == true || (owner?.suspended ?? false),
      activeTrip: activeTrip,
      fraudFlags: flags.toSet().toList(),
    );
  }
}
