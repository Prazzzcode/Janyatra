import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/models/trip.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/models/route.dart';
import 'package:janyatra/core/models/stop.dart';
import 'package:janyatra/core/services/fare_engine.dart';
import 'package:janyatra/core/services/qr_ticket_service.dart';

TapEvent _tapAt(double lat, double lng) => TapEvent(
      stopId: 'stop',
      stopName: 'Stop',
      stopNameNe: 'स्टप',
      lat: lat,
      lng: lng,
      timestamp: DateTime.now(),
    );

TapEvent _tapAtStop(String id, double lat, double lng) => TapEvent(
      stopId: id,
      stopName: id,
      stopNameNe: id,
      lat: lat,
      lng: lng,
      timestamp: DateTime.now(),
    );

/// Mirrors the seeded Ring Road route in scripts/seed_data.py.
const _ringRoadStops = [
  Stop(
      id: 'stop_ratnapark',
      name: 'Ratna Park',
      nameNe: 'रत्न पार्क',
      lat: 27.702,
      lng: 85.312,
      zone: 'A'),
  Stop(
      id: 'stop_kamalpokhari',
      name: 'Kamalpokhari',
      nameNe: 'कमलपोखरी',
      lat: 27.708,
      lng: 85.318,
      zone: 'A'),
  Stop(
      id: 'stop_baneshwor',
      name: 'Baneshwor',
      nameNe: 'बनेश्वर',
      lat: 27.688,
      lng: 85.332,
      zone: 'B'),
  Stop(
      id: 'stop_koteshwor',
      name: 'Koteshwor',
      nameNe: 'कोटेश्वर',
      lat: 27.681,
      lng: 85.342,
      zone: 'B'),
];

const _ringRoadRoutes = [
  TransitRoute(
    id: 'route_1',
    name: 'Ring Road',
    nameNe: 'रिङ रोड',
    stopIds: [
      'stop_ratnapark',
      'stop_kamalpokhari',
      'stop_baneshwor',
      'stop_koteshwor',
    ],
    baseFare: 15,
    perKmRate: 6,
    color: '#1E88E5',
  ),
];

void main() {
  group('FareEngine', () {
    test('charges only the base fare for a zero-distance trip', () {
      final result = FareEngine.calculate(
        tapIn: _tapAt(27.702, 85.312),
        tapOut: _tapAt(27.702, 85.312),
        userType: UserType.regular,
      );

      expect(result.distanceKm, closeTo(0, 1e-9));
      expect(result.finalFare, FareEngine.defaultBaseFare);
    });

    test('adds the per-km rate over the haversine distance', () {
      // Ratna Park -> Koteshwor, roughly 3.5 km apart.
      final result = FareEngine.calculate(
        tapIn: _tapAt(27.702, 85.312),
        tapOut: _tapAt(27.681, 85.342),
        userType: UserType.regular,
      );

      expect(result.distanceKm, greaterThan(3.0));
      expect(result.distanceKm, lessThan(4.5));
      expect(
        result.rawFare,
        closeTo(
          FareEngine.defaultBaseFare +
              result.distanceKm * FareEngine.defaultPerKmRate,
          1e-9,
        ),
      );
    });

    test('halves the fare for students and seniors', () {
      final tapIn = _tapAt(27.702, 85.312);
      final tapOut = _tapAt(27.681, 85.342);

      final regular = FareEngine.calculate(
          tapIn: tapIn, tapOut: tapOut, userType: UserType.regular);
      final student = FareEngine.calculate(
          tapIn: tapIn, tapOut: tapOut, userType: UserType.student);
      final senior = FareEngine.calculate(
          tapIn: tapIn, tapOut: tapOut, userType: UserType.senior);

      expect(student.finalFare, (regular.rawFare * 0.5).roundToDouble());
      expect(senior.finalFare, student.finalFare);
      expect(student.fareMultiplier, 0.5);
    });

    // scripts/fare.py charges the fare that this engine only estimates. If the
    // two drift, a passenger sees one number in the app and is charged another.
    // These goldens are cross-checked against `scripts/test_fare.py`.
    test('agrees with the Python settlement worker on known fares', () {
      final result = FareEngine.calculate(
        tapIn: _tapAtStop('stop_ratnapark', 27.702, 85.312),
        tapOut: _tapAtStop('stop_koteshwor', 27.681, 85.342),
        userType: UserType.regular,
        stops: _ringRoadStops,
        routes: _ringRoadRoutes,
      );
      // Along the route, not the straight line: Ratna Park -> Kamalpokhari ->
      // Baneshwor -> Koteshwor.
      expect(result.distanceKm, closeTo(4.762625, 1e-5));
      expect(result.finalFare, 44.0);

      final student = FareEngine.calculate(
        tapIn: _tapAtStop('stop_ratnapark', 27.702, 85.312),
        tapOut: _tapAtStop('stop_koteshwor', 27.681, 85.342),
        userType: UserType.student,
        stops: _ringRoadStops,
        routes: _ringRoadRoutes,
      );
      expect(student.finalFare, 22.0);
    });

    test('route distance exceeds the straight line', () {
      final along = FareEngine.routeDistanceKm(
        stops: _ringRoadStops,
        route: _ringRoadRoutes.first,
        fromStopId: 'stop_ratnapark',
        toStopId: 'stop_koteshwor',
      )!;
      final straight = FareEngine.haversineKm(27.702, 85.312, 27.681, 85.342);

      expect(along, greaterThan(straight));
    });

    test('direction of travel does not change the distance', () {
      final forward = FareEngine.routeDistanceKm(
        stops: _ringRoadStops,
        route: _ringRoadRoutes.first,
        fromStopId: 'stop_ratnapark',
        toStopId: 'stop_koteshwor',
      );
      final back = FareEngine.routeDistanceKm(
        stops: _ringRoadStops,
        route: _ringRoadRoutes.first,
        fromStopId: 'stop_koteshwor',
        toStopId: 'stop_ratnapark',
      );

      expect(back, forward);
    });

    test('boarding and alighting at one stop costs only the base fare', () {
      final result = FareEngine.calculate(
        tapIn: _tapAtStop('stop_baneshwor', 27.688, 85.332),
        tapOut: _tapAtStop('stop_baneshwor', 27.688, 85.332),
        userType: UserType.regular,
        stops: _ringRoadStops,
        routes: _ringRoadRoutes,
      );

      expect(result.distanceKm, 0);
      expect(result.finalFare, FareEngine.defaultBaseFare);
    });

    test('haversine is symmetric', () {
      final a = FareEngine.haversineKm(27.702, 85.312, 27.681, 85.342);
      final b = FareEngine.haversineKm(27.681, 85.342, 27.702, 85.312);
      expect(a, closeTo(b, 1e-12));
    });
  });

  group('QRTicketService', () {
    // Production supplies the HMAC key via --dart-define; tests inject one so
    // signing works without a committed default secret.
    setUp(() {
      QRTicketService.debugSecretOverride =
          'unit-test-hmac-secret-0123456789abcdef';
    });
    tearDown(() {
      QRTicketService.debugSecretOverride = null;
    });

    test('accepts a freshly generated ticket', () {
      final qr = QRTicketService.generate(cardUid: '04A1B2C3D4', userId: 'u1');
      final result = QRTicketService.validate(qr);

      expect(result.valid, isTrue);
      expect(result.cardUid, '04A1B2C3D4');
      expect(result.userId, 'u1');
    });

    test('rejects a ticket whose payload was tampered with', () {
      final qr = QRTicketService.generate(cardUid: '04A1B2C3D4', userId: 'u1');
      final decoded = jsonDecode(qr) as Map<String, dynamic>;
      (decoded['p'] as Map)['user'] = 'attacker';

      final result = QRTicketService.validate(jsonEncode(decoded));

      expect(result.valid, isFalse);
      expect(result.reason, 'Invalid signature');
    });

    test('validates independently of payload key order', () {
      final qr = QRTicketService.generate(cardUid: '04A1B2C3D4', userId: 'u1');
      final decoded = jsonDecode(qr) as Map<String, dynamic>;
      final payload = Map<String, dynamic>.from(decoded['p'] as Map);

      final reordered = {
        'p': Map.fromEntries(payload.entries.toList().reversed),
        's': decoded['s'],
      };

      expect(QRTicketService.validate(jsonEncode(reordered)).valid, isTrue);
    });

    test('rejects an expired ticket', () {
      final qr = QRTicketService.generate(
        cardUid: '04A1B2C3D4',
        userId: 'u1',
        validityMinutes: -1,
      );

      final result = QRTicketService.validate(qr);
      expect(result.valid, isFalse);
      expect(result.reason, 'Ticket expired');
    });

    test('rejects malformed input', () {
      expect(QRTicketService.validate('not json').valid, isFalse);
    });
  });
}
