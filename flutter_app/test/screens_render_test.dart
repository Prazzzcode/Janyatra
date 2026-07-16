import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:janyatra/core/models/route.dart';
import 'package:janyatra/core/models/stop.dart';
import 'package:janyatra/core/models/trip.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/providers/crew_providers.dart';
import 'package:janyatra/core/providers/data_providers.dart';
import 'package:janyatra/core/theme/app_theme.dart';
import 'package:janyatra/core/providers/locale_provider.dart';
import 'package:janyatra/core/providers/theme_provider.dart';
import 'package:janyatra/features/dashboard/dashboard_screen.dart';
import 'package:janyatra/features/safety/screens/safety_screen.dart';
import 'package:janyatra/shared/widgets/app_bar_toggles.dart';
import 'package:janyatra/l10n/generated/app_localizations.dart';

final _user = AppUser(
  uid: 'u1',
  name: 'Aarati Shrestha',
  phone: '9801000001',
  type: UserType.regular,
  balance: 300,
  cardUids: const ['04A1B2C3D4'],
  settings: const UserSettings(),
  createdAt: DateTime(2026, 1, 1),
);

TapEvent _tap(String id, String en, String ne) => TapEvent(
      stopId: id,
      stopName: en,
      stopNameNe: ne,
      lat: 27.7,
      lng: 85.3,
      timestamp: DateTime(2026, 1, 1, 9),
    );

final _trips = [
  Trip(
    id: 't1',
    userId: 'u1',
    cardUid: '04A1B2C3D4',
    busId: 'bus_001',
    tapIn: _tap('stop_ratnapark', 'Ratna Park', 'रत्न पार्क'),
    tapOut: _tap('stop_koteshwor', 'Koteshwor', 'कोटेश्वर'),
    distanceKm: 3.77,
    fare: 38,
    status: TripStatus.completed,
    createdAt: DateTime(2026, 1, 1, 9),
    completedAt: DateTime(2026, 1, 1, 9, 30),
  ),
  Trip(
    id: 't2',
    userId: 'u1',
    cardUid: '04A1B2C3D4',
    busId: 'bus_001',
    tapIn: _tap('stop_boudha', 'Boudha', 'बौद्ध'),
    status: TripStatus.active,
    createdAt: DateTime(2026, 1, 2, 8),
  ),
];

const _stops = [
  Stop(
      id: 'stop_ratnapark',
      name: 'Ratna Park',
      nameNe: 'रत्न पार्क',
      lat: 27.702,
      lng: 85.312,
      zone: 'A'),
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
    stopIds: ['stop_ratnapark', 'stop_koteshwor'],
    baseFare: 15,
    perKmRate: 6,
    color: '#1E88E5',
  ),
];

Widget _app({
  required Widget child,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
  // The SOS pulse loops forever by design. `pumpAndSettle()` waits for *all*
  // animations to stop, so it would spin until it times out. Reduced motion is
  // the app's own escape hatch, and asserting layout under it is exactly what
  // these tests are for — motion itself is covered in motion_test.dart.
  bool reduceMotion = true,
}) {
  return ProviderScope(
    overrides: [
      currentUserProvider.overrideWith((ref) => Stream.value(_user)),
      userTripsProvider.overrideWith((ref) => Stream.value(_trips)),
      stopsProvider.overrideWith((ref) async => _stops),
      routesProvider.overrideWith((ref) async => _routes),
      // Settings reads this (to lock crew to flag-blue) and it would otherwise
      // construct a CrewService, which needs a live Firebase app.
      crewMemberProvider.overrideWith((ref) => Stream.value(null)),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: child,
    ),
  );
}

void main() {
  // The accent and theme providers persist through SharedPreferences.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // The dashboard uses an IndexedStack, so every tab builds on first frame.
  // A throw in any one of them renders as a grey screen in a release build.
  testWidgets('every dashboard tab builds without throwing', (tester) async {
    await tester.pumpWidget(_app(child: const DashboardScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard builds in Nepali too', (tester) async {
    await tester.pumpWidget(
      _app(child: const DashboardScreen(), locale: const Locale('ne')),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard builds in dark mode', (tester) async {
    await tester.pumpWidget(
      _app(child: const DashboardScreen(), themeMode: ThemeMode.dark),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('tabs survive a short laptop viewport without overflowing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 620);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(child: const DashboardScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  // The safety tab pinned its grid below the fold with a Column + Expanded,
  // leaving the feature cards unreachable on a laptop viewport.
  testWidgets('safety tab scrolls on a short viewport', (tester) async {
    tester.view.physicalSize = const Size(900, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(child: const SafetyScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final scrollable = find.byType(Scrollable).first;
    await tester.drag(scrollable, const Offset(0, -260));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // Reachable only after scrolling.
    expect(find.text('Bus Info'), findsOneWidget);
  });

  testWidgets('theme toggle flips brightness', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ref.watch(themeModeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              appBar: AppBar(actions: const [AppBarToggles()]),
              body: Builder(
                builder: (context) =>
                    Text(Theme.of(context).brightness == Brightness.dark
                        ? 'DARK'
                        : 'LIGHT'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Dark is the default now (the design is a dark app).
    expect(find.text('DARK'), findsOneWidget);

    await tester.tap(find.byType(ThemeToggle));
    await tester.pumpAndSettle();

    expect(find.text('LIGHT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('language toggle flips locale', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: ref.watch(localeProvider),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              appBar: AppBar(actions: const [AppBarToggles()]),
              body: Builder(
                builder: (context) => Text(AppLocalizations.of(context)!.wallet),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Defaults to Nepali.
    expect(find.text('वालेट'), findsOneWidget);

    await tester.tap(find.byType(LanguageToggle));
    await tester.pumpAndSettle();

    expect(find.text('Wallet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
