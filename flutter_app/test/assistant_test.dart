import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/models/route.dart';
import 'package:janyatra/core/models/stop.dart';
import 'package:janyatra/core/models/trip.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/services/assistant_service.dart';
import 'package:janyatra/core/services/complaint_analyzer.dart';

const _stops = [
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

const _routes = [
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

AppUser _user({
  double balance = 500,
  UserType type = UserType.regular,
  double credit = 0,
}) =>
    AppUser(
      uid: 'u1',
      name: 'Aditya Sharma',
      phone: '9815864822',
      type: type,
      balance: balance,
      cardUids: const ['04A1B2C3D4'],
      settings: const UserSettings(),
      createdAt: DateTime(2026, 1, 1),
      outstandingCredit: credit,
      creditDueAt: credit > 0 ? DateTime.now().add(const Duration(days: 45)) : null,
    );

TapEvent _tap(String id, String en, String ne) => TapEvent(
      stopId: id,
      stopName: en,
      stopNameNe: ne,
      lat: 27.7,
      lng: 85.3,
      timestamp: DateTime.now().subtract(const Duration(minutes: 12)),
    );

AssistantContext _ctx({
  AppUser? user,
  List<Trip> trips = const [],
  bool isNe = false,
}) =>
    AssistantContext(
      user: user ?? _user(),
      trips: trips,
      stops: _stops,
      routes: _routes,
      isNe: isNe,
    );

void main() {
  const assistant = AssistantService();

  group('AssistantService', () {
    // Everything it says has to be a number the user can verify elsewhere in
    // the app. A confidently wrong balance on stage is worse than no assistant.
    test('quotes the real balance', () {
      final reply = assistant.ask("what's my balance?", _ctx(user: _user(balance: 317)));
      expect(reply.text, contains('रु 317'));
    });

    test('warns when the balance is low', () {
      final reply = assistant.ask('balance', _ctx(user: _user(balance: 12)));
      expect(reply.text, contains('रु 12'));
      expect(reply.text.toLowerCase(), contains('low'));
    });

    test('explains outstanding emergency credit with the repayable amount', () {
      final reply =
          assistant.ask('how much credit do I owe?', _ctx(user: _user(credit: 100)));
      expect(reply.text, contains('रु 100'));
      expect(reply.text, contains('रु 102')); // the Rs 2 fee
      expect(reply.text, contains('days left'));
    });

    test('says there is no debt when there is none', () {
      final reply = assistant.ask('do I owe anything?', _ctx());
      expect(reply.text.toLowerCase(), contains('owe nothing'));
    });

    // The fare it quotes must be the fare the settlement worker would charge.
    test('estimates a fare between two named stops, along the route', () {
      final reply = assistant.ask(
        'how much from ratna park to koteshwor?',
        _ctx(),
      );
      expect(reply.text, contains('4.8 km'));
      expect(reply.text, contains('रु 44'));
    });

    test('applies the student concession to its estimate', () {
      final reply = assistant.ask(
        'how much from ratna park to koteshwor?',
        _ctx(user: _user(type: UserType.student)),
      );
      expect(reply.text, contains('रु 22'));
      expect(reply.text, contains('50%'));
    });

    test('names the bus you are on', () {
      final trips = [
        Trip(
          id: 't1',
          userId: 'u1',
          cardUid: '04A1B2C3D4',
          busId: 'bus_001',
          tapIn: _tap('stop_boudha', 'Boudha', 'बौद्ध'),
          status: TripStatus.active,
          createdAt: DateTime.now(),
        ),
      ];
      final reply = assistant.ask('which bus am I on?', _ctx(trips: trips));
      expect(reply.text, contains('bus_001'));
      expect(reply.text, contains('Boudha'));
    });

    test('says so when you are not travelling', () {
      final reply = assistant.ask('which bus am I on?', _ctx());
      expect(reply.text.toLowerCase(), contains("not on a trip"));
    });

    test('explains why the last fare was what it was', () {
      final trips = [
        Trip(
          id: 't1',
          userId: 'u1',
          cardUid: '04A1B2C3D4',
          busId: 'bus_001',
          tapIn: _tap('stop_ratnapark', 'Ratna Park', 'रत्न पार्क'),
          tapOut: _tap('stop_koteshwor', 'Koteshwor', 'कोटेश्वर'),
          distanceKm: 4.76,
          fare: 44,
          status: TripStatus.completed,
          createdAt: DateTime.now(),
        ),
      ];
      final reply = assistant.ask('why was I charged that?', _ctx(trips: trips));
      expect(reply.text, contains('Ratna Park'));
      expect(reply.text, contains('Koteshwor'));
      expect(reply.text, contains('4.8 km'));
      expect(reply.text, contains('रु 44'));
    });

    test('answers in Nepali when the app is in Nepali', () {
      final reply = assistant.ask('balance', _ctx(isNe: true));
      expect(reply.text, contains('ब्यालेन्स'));
    });

    test('never pretends to understand', () {
      final reply = assistant.ask('what is the airspeed of a swallow', _ctx());
      expect(reply.text.toLowerCase(), contains("didn't catch that"));
      expect(reply.suggestions, isNotEmpty);
    });

    test('offers a credit shortcut only when credit is owed', () {
      final withCredit = assistant.welcome(_ctx(user: _user(credit: 50)));
      final without = assistant.welcome(_ctx());

      expect(withCredit.suggestions.any((s) => s.contains('credit')), isTrue);
      expect(without.suggestions.any((s) => s.contains('credit')), isFalse);
    });
  });

  group('ComplaintAnalyzer', () {
    const analyzer = ComplaintAnalyzer();

    // The example straight out of the spec.
    test('files "driver was speeding and rude" as reckless driving', () {
      final result = analyzer.analyze('The driver was speeding and rude');
      expect(result.category, ComplaintCategory.recklessDriving);
      expect(result.isUrgent, isTrue);

      // ...and still notices the second problem.
      final all = analyzer.allCategories('The driver was speeding and rude');
      expect(all, contains(ComplaintCategory.driverBehaviour));
    });

    test('catches harassment and marks it urgent', () {
      final result =
          analyzer.analyze('A man kept touching me, I felt very unsafe');
      expect(result.category, ComplaintCategory.harassment);
      expect(result.isUrgent, isTrue);
    });

    test('recognises overcharging', () {
      final result =
          analyzer.analyze('The conductor charged more than the real fare');
      expect(result.category, ComplaintCategory.overcharging);
      expect(result.isUrgent, isFalse);
    });

    test('recognises overcrowding', () {
      final result = analyzer.analyze('Bus was so packed there was no space');
      expect(result.category, ComplaintCategory.overcrowding);
    });

    test('works in Nepali', () {
      final result = analyzer.analyze('चालकले तेज गाडी चलाए');
      expect(result.category, ComplaintCategory.recklessDriving);
    });

    test('falls back to Other rather than guessing', () {
      final result = analyzer.analyze('the weather was nice today');
      expect(result.category, ComplaintCategory.other);
      expect(result.confidence, 0);
    });

    // Under-triaging a safety report is far costlier than over-triaging it.
    test('a safety category wins a tie', () {
      final result = analyzer.analyze('harassment. dirty.');
      expect(result.category.isUrgent, isTrue);
    });
  });
}
