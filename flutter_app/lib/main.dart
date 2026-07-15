import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/firebase_config.dart';
import 'core/providers/locale_provider.dart';
import 'core/providers/accent_provider.dart';
import 'core/providers/crew_providers.dart';
import 'core/providers/theme_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'l10n/generated/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Release builds render a thrown widget as a featureless grey box, which
  // says nothing. Show the error instead — a demo that explains its own
  // failure beats one that goes blank on stage.
  ErrorWidget.builder = (details) => Material(
        color: const Color(0xFFFDF2F2),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${details.exception}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF8A1C1C), fontSize: 13),
            ),
          ),
        ),
      );
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Offline persistence is mobile-only; calling it on web throws.
  if (!kIsWeb) {
    FirebaseDatabase.instance.setPersistenceEnabled(true);
  }

  runApp(
    const ProviderScope(
      child: JanyatraApp(),
    ),
  );
}

class JanyatraApp extends ConsumerWidget {
  const JanyatraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final accent = ref.watch(accentProvider);

    // Crew get the flag-blue skin, passengers their chosen accent. Same design
    // system, two identities — logging in as a driver visibly hands you a
    // different product.
    final isCrew = ref.watch(isCrewProvider);
    final skin = isCrew ? AppSkin.crew : AppSkin.passenger;

    // MaterialApp wraps this in an AnimatedTheme, so swapping the accent or
    // flipping to dark cross-fades every colour in the tree rather than
    // snapping — including the hero gradients, via AppBrand.lerp.
    return MaterialApp.router(
      title: 'Janyatra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(skin, Brightness.light, accent: accent.seed),
      darkTheme: AppTheme.build(skin, Brightness.dark, accent: accent.seed),
      themeMode: themeMode,
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
    );
  }
}
