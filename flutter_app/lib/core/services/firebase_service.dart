import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../models/bus.dart';
import '../models/card.dart';
import '../models/route.dart';
import '../models/stop.dart';
import '../models/trip.dart';
import '../models/user.dart';

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  /// Exposed so providers can read ad-hoc paths without reaching into private
  /// state across a library boundary.
  DatabaseReference get db => _db;

  /// Firebase hands back `Map<Object?, Object?>` at *every* level of nesting.
  ///
  /// A shallow `Map<String, dynamic>.from(...)` retypes only the outer map, so
  /// generated code like `UserSettings.fromJson(json['settings'] as
  /// Map<String, dynamic>)` still throws on the inner one. Convert the whole
  /// tree, including maps nested inside lists.
  static Map<String, dynamic> _asMap(Object? value) =>
      _deepConvert(value) as Map<String, dynamic>;

  static Object? _deepConvert(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final entry in value.entries)
          entry.key.toString(): _deepConvert(entry.value),
      };
    }
    if (value is List) return value.map(_deepConvert).toList();
    return value;
  }

  @visibleForTesting
  static Map<String, dynamic> asMapForTest(Object? value) => _asMap(value);

  @visibleForTesting
  static Object? deepConvertForTest(Object? value) => _deepConvert(value);

  // ---------------------------------------------------------------- Users

  /// Null while the user is authenticated but has not created a profile yet.
  Stream<AppUser?> watchUser(String uid) {
    return _db.child('users/$uid').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return AppUser.fromJson({'uid': uid, ..._asMap(event.snapshot.value)});
    });
  }

  Future<AppUser?> getUser(String uid) async {
    final snapshot = await _db.child('users/$uid').get();
    if (!snapshot.exists) return null;
    return AppUser.fromJson({'uid': uid, ..._asMap(snapshot.value)});
  }

  Future<void> createUser(AppUser user) async {
    await _db.child('users/${user.uid}').set(user.toJson());
  }

  Future<void> updateBalance(String uid, double newBalance) async {
    await _db.child('users/$uid/balance').set(newBalance);
  }

  /// Adds to the balance without clobbering a concurrent fare deduction from
  /// the settlement worker, which is writing this same field.
  Future<double> creditBalance(String uid, double amount) async {
    final result = await _db.child('users/$uid/balance').runTransaction((cur) {
      final current = (cur as num?)?.toDouble() ?? 0;
      return Transaction.success(current + amount);
    });
    return (result.snapshot.value as num?)?.toDouble() ?? 0;
  }

  Future<void> updateUserSettings(String uid, UserSettings settings) async {
    await _db.child('users/$uid/settings').set(settings.toJson());
  }

  /// Repays outstanding emergency credit from the balance, clearing any
  /// suspension. Rs 100 borrowed is repaid as Rs 102 — the Rs 2 is the fee.
  ///
  /// Throws if the balance cannot cover it, rather than leaving the user
  /// half-repaid.
  Future<void> repayCredit(String uid) async {
    final result = await _db.child('users/$uid').runTransaction((raw) {
      if (raw == null) return Transaction.abort();
      final user = Map<String, dynamic>.from(raw as Map);

      final outstanding = (user['outstandingCredit'] as num?)?.toDouble() ?? 0;
      if (outstanding <= 0) return Transaction.abort();

      final owed = outstanding * (CreditPolicy.repayAmount / CreditPolicy.limit);
      final balance = (user['balance'] as num?)?.toDouble() ?? 0;
      if (balance < owed) return Transaction.abort();

      user['balance'] = balance - owed;
      user['outstandingCredit'] = 0;
      user['creditDueAt'] = null;
      user['suspended'] = false;
      return Transaction.success(user);
    });

    if (!result.committed) {
      throw Exception('Not enough balance to repay the credit');
    }

    // Un-suspend the cards the settlement worker locked.
    final cardUids = (await getUser(uid))?.cardUids ?? const [];
    for (final cardUid in cardUids) {
      await _db.child('cards/$cardUid/suspendedForCredit').set(false);
    }
  }

  /// Amount owed to clear [outstanding] of credit, including the fee.
  static double amountToRepay(double outstanding) =>
      outstanding * (CreditPolicy.repayAmount / CreditPolicy.limit);

  // ---------------------------------------------------------- Lost cards

  /// Blocks a card immediately — the settlement worker refuses any tap from a
  /// card whose status is not 'active'.
  Future<void> reportCardLost(String cardUid) async {
    await _db.child('cards/$cardUid/status').set('lost');
    await _db.child('alerts/fraud').push().set({
      'kind': 'card_lost',
      'cardUid': cardUid,
      'detail': 'Reported lost by the cardholder',
      'timestamp': ServerValue.timestamp,
      'status': 'open',
    });
  }

  // ---------------------------------------------------------------- Cards

  /// `cardUids` is modelled as a list, so it has to be written as one. `push()`
  /// would turn it into a keyed map that `List<String>` cannot decode. The
  /// transaction stops two concurrent links from clobbering each other.
  Future<void> linkCard(String cardUid, String userUid, UserType type) async {
    await _db.child('cards/$cardUid').set({
      'ownerUid': userUid,
      'status': 'active',
      'type': type.name,
      'linkedAt': ServerValue.timestamp,
    });

    await _db.child('users/$userUid/cardUids').runTransaction((current) {
      final uids = <String>[
        if (current is List) ...current.whereType<String>(),
      ];
      if (!uids.contains(cardUid)) uids.add(cardUid);
      return Transaction.success(uids);
    });
  }

  Stream<TransitCard?> watchCard(String cardUid) {
    return _db.child('cards/$cardUid').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return TransitCard.fromJson({
        'uid': cardUid,
        ..._asMap(event.snapshot.value),
      });
    });
  }

  Future<void> blockCard(String cardUid) async {
    await _db.child('cards/$cardUid/status').set('blocked');
  }

  // ------------------------------------------------------------ Validators

  Stream<DatabaseEvent> watchValidatorEvents(String validatorId) {
    return _db.child('validators/$validatorId/events').onChildAdded;
  }

  Future<void> updateValidatorHeartbeat(
      String validatorId, String busId) async {
    await _db.child('validators/$validatorId').update({
      'busId': busId,
      'lastSeen': ServerValue.timestamp,
    });
  }

  // ---------------------------------------------------------------- Trips

  Future<void> createTrip(Trip trip) async {
    await _db.child('trips/${trip.id}').set(trip.toJson());
  }

  Future<void> updateTrip(String tripId, Map<String, dynamic> updates) async {
    await _db.child('trips/$tripId').update(updates);
  }

  Stream<List<Trip>> watchUserTrips(String userId) {
    return _db
        .child('trips')
        .orderByChild('userId')
        .equalTo(userId)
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

  // ------------------------------------------------------- Stops & Routes

  Future<List<Stop>> getStops() async {
    final snapshot = await _db.child('stops').get();
    final data = snapshot.value as Map?;
    if (data == null) return [];
    return data.entries
        .map((e) => Stop.fromJson({'id': e.key, ..._asMap(e.value)}))
        .toList();
  }

  Future<List<TransitRoute>> getRoutes() async {
    final snapshot = await _db.child('routes').get();
    final data = snapshot.value as Map?;
    if (data == null) return [];
    return data.entries
        .map((e) => TransitRoute.fromJson({'id': e.key, ..._asMap(e.value)}))
        .toList();
  }

  // ---------------------------------------------------------------- Buses

  Stream<Bus?> watchBus(String busId) {
    return _db.child('buses/$busId').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return Bus.fromJson({'id': busId, ..._asMap(event.snapshot.value)});
    });
  }

  Stream<List<String>> watchAllBusIds() {
    return _db.child('buses').onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return <String>[];
      return data.keys.map((k) => k.toString()).toList()..sort();
    });
  }

  Stream<List<Bus>> watchActiveBuses() {
    return _db
        .child('buses')
        .orderByChild('status')
        .equalTo('active')
        .onValue
        .map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return <Bus>[];
      return data.entries
          .map((e) => Bus.fromJson({'id': e.key, ..._asMap(e.value)}))
          .toList();
    });
  }

  // ----------------------------------------------------------- SOS Alerts

  Future<void> sendSosAlert({
    required String userId,
    required String tripId,
    required double lat,
    required double lng,
  }) async {
    await _db.child('alerts/sos').push().set({
      'userId': userId,
      'tripId': tripId,
      'lat': lat,
      'lng': lng,
      'timestamp': ServerValue.timestamp,
      'status': 'active',
    });
  }
}
