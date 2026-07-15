import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/models/bus.dart';
import 'package:janyatra/core/models/trip.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/services/firebase_service.dart';

/// Firebase Realtime Database hands back `Map<Object?, Object?>` at every level
/// of nesting, and numbers come back as `int` where the model wants `double`.
/// These payloads mirror exactly what the settlement worker and seeder write.
Map<Object?, Object?> _rawUser() => <Object?, Object?>{
      'name': 'Aarati Shrestha',
      'phone': '9801000001',
      'type': 'regular',
      'balance': 300,
      'cardUids': <Object?>['04A1B2C3D4', '04B2C3D4E5'],
      'settings': <Object?, Object?>{
        'language': 'ne',
        'darkMode': false,
        'notificationsEnabled': true,
        'sosEnabled': true,
      },
      'createdAt': 1783616640654,
    };

Map<Object?, Object?> _rawTap(String id, String en, String ne) =>
    <Object?, Object?>{
      'stopId': id,
      'stopName': en,
      'stopNameNe': ne,
      'lat': 27.702,
      'lng': 85.312,
      'timestamp': 1783616640654,
    };

Map<Object?, Object?> _rawTrip() => <Object?, Object?>{
      'userId': 'u1',
      'cardUid': '04A1B2C3D4',
      'busId': 'bus_001',
      'tapIn': _rawTap('stop_ratnapark', 'Ratna Park', 'रत्न पार्क'),
      'tapOut': _rawTap('stop_koteshwor', 'Koteshwor', 'कोटेश्वर'),
      'distanceKm': 3.7652900197608807,
      'fare': 38,
      'status': 'completed',
      'createdAt': 1783616640654,
      'completedAt': 1783616669547,
    };

Map<Object?, Object?> _rawBus() => <Object?, Object?>{
      'routeId': 'route_1',
      'validatorId': 'val_001',
      'status': 'active',
      'location': <Object?, Object?>{
        'lat': 27.702,
        'lng': 85.312,
        'speed': 0,
        'bearing': 0,
        'timestamp': 1783616640654,
      },
      'lastSeen': 1783616640654,
    };

void main() {
  group('decoding Firebase payloads', () {
    test('deepConvert retypes nested maps and maps inside lists', () {
      final converted = FirebaseService.deepConvertForTest(<Object?, Object?>{
        'a': <Object?, Object?>{'b': 1},
        'list': <Object?>[
          <Object?, Object?>{'c': 2},
        ],
      }) as Map<String, dynamic>;

      expect(converted['a'], isA<Map<String, dynamic>>());
      expect((converted['list'] as List).first, isA<Map<String, dynamic>>());
    });

    // A shallow conversion left `settings` as Map<Object?, Object?>, and the
    // generated `json['settings'] as Map<String, dynamic>` threw a TypeError —
    // greying out Dashboard, Wallet and Settings, the three tabs reading AppUser.
    test('AppUser decodes with its nested settings map', () {
      final json = FirebaseService.asMapForTest(_rawUser());
      final user = AppUser.fromJson({'uid': 'u1', ...json});

      expect(user.name, 'Aarati Shrestha');
      expect(user.balance, 300);
      expect(user.type, UserType.regular);
      expect(user.cardUids, ['04A1B2C3D4', '04B2C3D4E5']);
      expect(user.settings.language, 'ne');
      expect(user.settings.sosEnabled, isTrue);
      expect(user.createdAt.millisecondsSinceEpoch, 1783616640654);
    });

    test('Trip decodes with its nested tapIn/tapOut maps', () {
      final json = FirebaseService.asMapForTest(_rawTrip());
      final trip = Trip.fromJson({'id': 't1', ...json});

      expect(trip.status, TripStatus.completed);
      expect(trip.fare, 38);
      expect(trip.tapIn.stopName, 'Ratna Park');
      expect(trip.tapOut!.stopNameNe, 'कोटेश्वर');
      expect(trip.completedAt, isNotNull);
    });

    test('an active trip decodes with a null tapOut', () {
      final raw = _rawTrip()
        ..remove('tapOut')
        ..remove('fare')
        ..remove('distanceKm')
        ..remove('completedAt')
        ..['status'] = 'active';

      final trip = Trip.fromJson({
        'id': 't2',
        ...FirebaseService.asMapForTest(raw),
      });

      expect(trip.status, TripStatus.active);
      expect(trip.tapOut, isNull);
      expect(trip.fare, isNull);
    });

    test('Bus decodes with its nested location map and int speeds', () {
      final json = FirebaseService.asMapForTest(_rawBus());
      final bus = Bus.fromJson({'id': 'bus_001', ...json});

      expect(bus.status, BusStatus.active);
      expect(bus.location.lat, closeTo(27.702, 1e-9));
      expect(bus.location.speed, 0);
      expect(bus.lastSeen, isNotNull);
    });

    test('a user with no cardUids decodes to an empty list', () {
      final raw = _rawUser()..remove('cardUids');
      final user = AppUser.fromJson({
        'uid': 'u1',
        ...FirebaseService.asMapForTest(raw),
      });

      expect(user.cardUids, isEmpty);
    });
  });
}
