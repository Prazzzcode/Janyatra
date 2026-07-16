import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/motion/animated_widgets.dart';
import 'package:janyatra/core/motion/motion.dart';
import 'package:janyatra/core/theme/app_accent.dart';
import 'package:janyatra/core/theme/app_theme.dart';

Widget _host(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  group('Motion', () {
    testWidgets('follows the OS reduced-motion setting', (tester) async {
      late bool onWithMotion;
      late bool onWithout;

      await tester.pumpWidget(_host(
        Builder(builder: (c) {
          onWithMotion = Motion.enabled(c);
          return const SizedBox();
        }),
      ));
      await tester.pumpWidget(_host(
        Builder(builder: (c) {
          onWithout = Motion.enabled(c);
          return const SizedBox();
        }),
        reduceMotion: true,
      ));

      expect(onWithMotion, isTrue);
      expect(onWithout, isFalse);
    });

    test('stagger is capped so a long list does not crawl', () {
      expect(Motion.stagger(0), Duration.zero);
      expect(Motion.stagger(100), Motion.stagger(8));
      expect(Motion.stagger(100).inMilliseconds, lessThan(400));
    });
  });

  group('AnimatedCurrency', () {
    testWidgets('lands on the final value', (tester) async {
      await tester.pumpWidget(_host(
        AnimatedCurrency(value: 500, format: (v) => 'रु ${v.toStringAsFixed(0)}'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('रु 500'), findsOneWidget);

      // The settlement worker deducts a fare from outside the app.
      await tester.pumpWidget(_host(
        AnimatedCurrency(value: 456, format: (v) => 'रु ${v.toStringAsFixed(0)}'),
      ));
      await tester.pumpAndSettle();
      expect(find.text('रु 456'), findsOneWidget);
    });

    testWidgets('renders instantly under reduced motion', (tester) async {
      await tester.pumpWidget(_host(
        AnimatedCurrency(value: 42, format: (v) => 'रु ${v.toStringAsFixed(0)}'),
        reduceMotion: true,
      ));
      // No settle needed: there is no animation to wait for.
      await tester.pump();
      expect(find.text('रु 42'), findsOneWidget);
    });
  });

  group('FadeSlideIn', () {
    // A looping entrance would hang pumpAndSettle in every screen test.
    testWidgets('settles — it is finite', (tester) async {
      await tester.pumpWidget(_host(
        const FadeSlideIn(index: 3, child: Text('hello')),
      ));
      await tester.pumpAndSettle();

      expect(find.text('hello'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('PulseRing', () {
    // The only looping animation in the app. It must never throw, must dispose
    // cleanly, and must stand still when the OS asks for reduced motion.
    testWidgets('loops without throwing, and disposes cleanly', (tester) async {
      await tester.pumpWidget(_host(
        const PulseRing(color: Colors.red, child: SizedBox(width: 80, height: 80)),
      ));

      // pump(), never pumpAndSettle(): this animation is designed never to end.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(tester.takeException(), isNull);

      // Tear it down mid-flight; a leaked AnimationController throws here.
      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('stands still under reduced motion, so tests can settle',
        (tester) async {
      await tester.pumpWidget(_host(
        const PulseRing(color: Colors.red, child: Text('sos')),
        reduceMotion: true,
      ));

      // The proof: pumpAndSettle would hang here if the controller were running.
      await tester.pumpAndSettle();
      expect(find.text('sos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('theming', () {
    test('every accent produces a usable scheme in both brightnesses', () {
      for (final accent in AppAccent.values) {
        for (final brightness in Brightness.values) {
          final theme =
              AppTheme.build(AppSkin.passenger, brightness, accent: accent.seed);

          expect(theme.colorScheme.primary, accent.seed,
              reason: '${accent.label} should drive the primary colour');
          expect(theme.extension<AppBrand>()!.accent, accent.seed);
          expect(theme.extension<AppBrand>()!.heroGradient, hasLength(2));
        }
      }
    });

    // Flag-blue is a role identity, not a preference: a driver's app must never
    // be able to look like a passenger's.
    test('the crew skin ignores the chosen accent', () {
      for (final accent in AppAccent.values) {
        final crew =
            AppTheme.build(AppSkin.crew, Brightness.light, accent: accent.seed);
        expect(crew.colorScheme.primary, AppTheme.crewBlue);
        expect(crew.extension<AppBrand>()!.isCrew, isTrue);
      }
    });

    test('accent survives a bad or missing stored name', () {
      expect(AppAccent.byName(null), AppAccent.ultraviolet);
      expect(AppAccent.byName('nonsense'), AppAccent.ultraviolet);
      expect(AppAccent.byName('everest'), AppAccent.everest);
    });
  });
}
