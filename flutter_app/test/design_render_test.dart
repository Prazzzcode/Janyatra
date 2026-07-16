import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/providers/crew_providers.dart';
import 'package:janyatra/core/providers/data_providers.dart';
import 'package:janyatra/core/theme/app_theme.dart';
import 'package:janyatra/features/kyc/screens/kyc_screen.dart';
import 'package:janyatra/l10n/generated/app_localizations.dart';

final _user = AppUser(
  uid: 'u1', name: 'Aayush Sharma', phone: '9815864822',
  type: UserType.regular, balance: 742, cardUids: const ['04A1B2C3D4'],
  settings: const UserSettings(), createdAt: DateTime(2026, 1, 1),
);

Widget _app(Widget child) => ProviderScope(
      overrides: [
        currentUserProvider.overrideWith((ref) => Stream.value(_user)),
        crewMemberProvider.overrideWith((ref) => Stream.value(null)),
      ],
      child: MaterialApp(
        theme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: child,
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // The KYC wizard is the screen the redesign was explicitly asked to reach.
  testWidgets('KYC wizard builds in the dark Ultraviolet theme', (tester) async {
    await tester.pumpWidget(_app(const KycScreen()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Personal'), findsOneWidget);
  });

  test('the dark theme uses the bundled display + body fonts', () {
    final t = AppTheme.darkTheme;
    expect(t.textTheme.displayMedium?.fontFamily, AppFonts.display);
    expect(t.textTheme.bodyMedium?.fontFamily, AppFonts.body);
    // Devanagari is always in the fallback chain so Nepali never boxes.
    expect(t.textTheme.bodyMedium?.fontFamilyFallback, contains('NotoSansDevanagari'));
  });
}
