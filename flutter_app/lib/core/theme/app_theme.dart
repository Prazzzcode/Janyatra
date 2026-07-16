import 'package:flutter/material.dart';

/// Design tokens, kept in one place so screens never hardcode a radius or a
/// grey — that drift is what made the old screens look unrelated to each other.
abstract class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract class AppRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 26.0;
  static const pill = 999.0;
}

/// Fonts, bundled in assets so nothing is fetched at first paint. Space Grotesk
/// carries headings and every number (its numerals are the signature of the
/// design); Instrument Sans carries body text; Devanagari is the fallback so
/// Nepali renders in the same weight everywhere.
abstract class AppFonts {
  static const display = 'SpaceGrotesk';
  static const body = 'InstrumentSans';
  static const fallback = <String>['NotoSansDevanagari'];
}

/// Which side of the system you are looking at. Passengers get the violet
/// consumer skin; crew get the blue utility skin, so switching accounts on
/// stage visibly changes the product.
enum AppSkin { passenger, crew }

class AppTheme {
  // The "Ultraviolet" direction from the design: violet carries every action,
  // a lighter violet carries accents and highlights.
  static const violet = Color(0xFFA78BFA);
  static const violetLight = Color(0xFFC9B8FF);
  static const violetDeep = Color(0xFF6D4BD8);
  static const onViolet = Color(0xFF160C2B);

  // Crew keep a distinct, brighter blue role identity.
  static const crewBlue = Color(0xFF3B82F6);
  static const crewBlueLight = Color(0xFF93C5FD);
  static const onCrewBlue = Color(0xFF04122E);

  // Kept so older references still resolve; crimson is no longer a default.
  static const crimson = Color(0xFFDC143C);
  static const flagBlue = Color(0xFF003893);

  static const success = Color(0xFF34D399);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFF0526A);

  static final ThemeData lightTheme = build(AppSkin.passenger, Brightness.light);
  static final ThemeData darkTheme = build(AppSkin.passenger, Brightness.dark);
  static final ThemeData crewLightTheme = build(AppSkin.crew, Brightness.light);
  static final ThemeData crewDarkTheme = build(AppSkin.crew, Brightness.dark);

  /// [accent] is the passenger's chosen colour (violet by default). The crew
  /// skin ignores it — blue is a role identity, not a preference, and a
  /// driver's app should never be able to look like a passenger's.
  static ThemeData build(
    AppSkin skin,
    Brightness brightness, {
    Color accent = violet,
  }) {
    final isCrew = skin == AppSkin.crew;
    final isLight = brightness == Brightness.light;

    final seed = isCrew ? crewBlue : accent;
    final onSeed = isCrew ? onCrewBlue : onViolet;

    // The design is a dark app; dark is where it is faithful. Light mode stays
    // available (the toggle still works) with the same accent on white.
    final Color canvas, surface, elevated, outline, bright, muted, dim;
    if (isLight) {
      canvas = const Color(0xFFF6F7FB);
      surface = Colors.white;
      elevated = const Color(0xFFFBFBFE);
      outline = const Color(0xFFE6E7EE);
      bright = const Color(0xFF14151B);
      muted = const Color(0xFF5B6472);
      dim = const Color(0xFF8B93A3);
    } else {
      canvas = isCrew ? const Color(0xFF080B12) : const Color(0xFF0A090F);
      surface = isCrew ? const Color(0xFF0F141F) : const Color(0xFF101019);
      elevated = isCrew ? const Color(0xFF141B29) : const Color(0xFF15131F);
      outline = Colors.white.withValues(alpha: 0.08);
      bright = const Color(0xFFF4F6FB);
      muted = const Color(0xFF8B93A3);
      dim = const Color(0xFF5B6472);
    }

    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: seed,
      onPrimary: onSeed,
    ).copyWith(
      surface: surface,
      onSurface: bright,
      onSurfaceVariant: muted,
      outline: outline,
      error: danger,
    );

    final baseText = (isLight
            ? Typography.material2021().black
            : Typography.material2021().white)
        .apply(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.fallback,
      bodyColor: bright,
      displayColor: bright,
    );

    // Headings and numbers switch to Space Grotesk; the rest stays Instrument
    // Sans. Tuned tighter and heavier than Material's defaults to match.
    TextStyle display(TextStyle? s) => (s ?? const TextStyle()).copyWith(
          fontFamily: AppFonts.display,
          fontFamilyFallback: AppFonts.fallback,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        );

    final textTheme = baseText.copyWith(
      displayLarge: display(baseText.displayLarge),
      displayMedium: display(baseText.displayMedium),
      displaySmall: display(baseText.displaySmall),
      headlineLarge: display(baseText.headlineLarge),
      headlineMedium: display(baseText.headlineMedium),
      headlineSmall: display(baseText.headlineSmall),
      titleLarge: display(baseText.titleLarge)?.copyWith(letterSpacing: -0.2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: outline),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        foregroundColor: bright,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: bright,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: onSeed,
          elevation: 0,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: onSeed,
          minimumSize: const Size(0, 50),
          textStyle: const TextStyle(
            fontFamily: AppFonts.body,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isCrew ? crewBlueLight : violetLight,
          textStyle: const TextStyle(
            fontFamily: AppFonts.body,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: bright,
          side: BorderSide(color: outline),
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(color: dim),
        labelStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: seed, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: danger),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight
            ? surface
            : (isCrew ? const Color(0xFF080B12) : const Color(0xFF0B0A11)),
        surfaceTintColor: Colors.transparent,
        indicatorColor: seed.withValues(alpha: 0.16),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? (isCrew ? crewBlueLight : violetLight) : dim,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: elevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        side: BorderSide(color: outline),
        labelStyle: TextStyle(
          fontFamily: AppFonts.body,
          color: bright,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: outline),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      extensions: [
        const AppSemanticColors(
          success: success,
          warning: warning,
          danger: danger,
        ),
        AppBrand(
          skin: skin,
          accent: seed,
          accentLight: isCrew ? crewBlueLight : violetLight,
          onAccent: onSeed,
          surface: surface,
          elevated: elevated,
          canvas: canvas,
          bright: bright,
          muted: muted,
          dim: dim,
          outline: outline,
        ),
      ],
    );
  }
}

/// Status colours that Material's scheme has no slot for.
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color warning;
  final Color danger;

  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.danger,
  });

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? danger}) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

/// The design's named colours, resolved per skin, so a widget can reach for the
/// exact tone the mockup uses instead of re-deriving it.
class AppBrand extends ThemeExtension<AppBrand> {
  final AppSkin skin;
  final Color accent;
  final Color accentLight;
  final Color onAccent;
  final Color surface;
  final Color elevated;
  final Color canvas;
  final Color bright;
  final Color muted;
  final Color dim;
  final Color outline;

  const AppBrand({
    required this.skin,
    required this.accent,
    required this.accentLight,
    required this.onAccent,
    required this.surface,
    required this.elevated,
    required this.canvas,
    required this.bright,
    required this.muted,
    required this.dim,
    required this.outline,
  });

  bool get isCrew => skin == AppSkin.crew;

  /// The gradient used on hero panels (shift card, wallet banner) — an
  /// accent-tinted deep fill rather than a flat block of colour.
  List<Color> get heroGradient => [
        Color.lerp(accent, canvas, 0.55)!,
        Color.lerp(canvas, Colors.black, 0.2)!,
      ];

  /// A soft accent glow, for the radial highlight the design paints into the
  /// corner of every hero card.
  Color get glow => accent.withValues(alpha: 0.22);

  @override
  AppBrand copyWith({
    AppSkin? skin,
    Color? accent,
    Color? accentLight,
    Color? onAccent,
    Color? surface,
    Color? elevated,
    Color? canvas,
    Color? bright,
    Color? muted,
    Color? dim,
    Color? outline,
  }) {
    return AppBrand(
      skin: skin ?? this.skin,
      accent: accent ?? this.accent,
      accentLight: accentLight ?? this.accentLight,
      onAccent: onAccent ?? this.onAccent,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      canvas: canvas ?? this.canvas,
      bright: bright ?? this.bright,
      muted: muted ?? this.muted,
      dim: dim ?? this.dim,
      outline: outline ?? this.outline,
    );
  }

  @override
  AppBrand lerp(covariant AppBrand? other, double t) {
    if (other == null) return this;
    return AppBrand(
      skin: t < 0.5 ? skin : other.skin,
      accent: Color.lerp(accent, other.accent, t)!,
      accentLight: Color.lerp(accentLight, other.accentLight, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      bright: Color.lerp(bright, other.bright, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      dim: Color.lerp(dim, other.dim, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppSemanticColors get semantic =>
      Theme.of(this).extension<AppSemanticColors>()!;
  AppBrand get brand => Theme.of(this).extension<AppBrand>()!;
}
