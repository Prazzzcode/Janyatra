import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:janyatra/l10n/generated/app_localizations.dart';

/// Mirrors the /register route's builder. The real one lives in app_router.dart
/// behind a Firebase-backed provider, so this pins the argument extraction —
/// the part that broke — without needing Firebase.
Widget _registerBuilder(BuildContext context, GoRouterState state) {
  return Text('phone=${state.uri.queryParameters['phone'] ?? ''}');
}

Widget _harness(GoRouter router) => MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );

GoRouter _router(String initial, {Object? extra}) => GoRouter(
      initialLocation: initial,
      initialExtra: extra,
      routes: [
        GoRoute(path: '/register', builder: _registerBuilder),
      ],
    );

void main() {
  group('/register argument extraction', () {
    testWidgets('reads the phone from the query string', (tester) async {
      await tester.pumpWidget(_harness(_router('/register?phone=9815864822')));
      await tester.pumpAndSettle();

      expect(find.text('phone=9815864822'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('builds with no phone at all', (tester) async {
      await tester.pumpWidget(_harness(_router('/register')));
      await tester.pumpAndSettle();

      expect(find.text('phone='), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // On web, `extra` round-trips through the History API and comes back
    // untyped. `state.extra as Map<String, String>?` threw a TypeError here,
    // which rendered as a grey screen right after registering.
    testWidgets('survives an untyped extra, as the web history restores it',
        (tester) async {
      final untyped = <dynamic, dynamic>{'phone': '9815864822'};
      await tester.pumpWidget(
        _harness(_router('/register?phone=9815864822', extra: untyped)),
      );
      await tester.pumpAndSettle();

      expect(find.text('phone=9815864822'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('survives an extra that is not a map', (tester) async {
      await tester.pumpWidget(_harness(_router('/register', extra: 'garbage')));
      await tester.pumpAndSettle();

      expect(find.text('phone='), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
