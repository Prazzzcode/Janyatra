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

  /// Balance is server-authoritative: the database rules forbid a client from
  /// writing `/users/$uid/balance`. A top-up is filed as a request that the
  /// settlement worker verifies (against the payment and the KYC balance cap)
  /// and applies, after which the balance updates reactively. This is what
  /// stops a passenger from simply setting their own balance to a million.
  Future<void> requestTopUp({
    required String uid,
    required double amount,
    required String provider,
    required String transactionId,
  }) async {
    await _db.child('wallet_requests/$uid').push().set({
      'type': 'topup',
      'amount': amount,
      'provider': provider,
      'transactionId': transactionId,
      'createdAt': ServerValue.timestamp,
    });
  }

  Future<void> updateUserSettings(String uid, UserSettings settings) async {
    await _db.child('users/$uid/settings').set(settings.toJson());
  }

  /// Repaying emergency credit moves money AND clears a suspension — both
  /// server-owned fields a client can no longer write. So the app files a repay
  /// request; the settlement worker deducts the balance, clears the credit and
  /// un-suspends the cards atomically. The balance and banner update reactively
  /// once it lands. [outstanding] is only used to size the request; the worker
  /// recomputes the authoritative amount from server state.
  Future<void> requestRepay(String uid, double outstanding) async {
    await _db.child('wallet_requests/$uid').push().set({
      'type': 'repay',
      'amount': amountToRepay(outstanding),
      'createdAt': ServerValue.timestamp,
    });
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
    // Passengers read their own per-user mirror, never the global /trips
    // ledger — so one passenger can never enumerate another's movements. The
    // settlement worker writes each of a user's trips to both places.
    return _db.child('user_trips/$userId').onValue.map((event) {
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
