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
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const pill = 999.0;
}

/// Which side of the system you are looking at. Passengers get the crimson
/// consumer skin; crew get the flag-blue utility skin, so switching accounts on
/// stage visibly changes the product.
enum AppSkin { passenger, crew }

class AppTheme {
  // The two colours of the Nepali flag, doing the work without any flag
  // imagery: crimson carries every action, blue carries depth and the crew.
  static const crimson = Color(0xFFDC143C);
  static const flagBlue = Color(0xFF003893);

  static const success = Color(0xFF0E9F6E);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFE02424);

  // Devanagari is a first-class script here, not a fallback. The system stack
  // renders it with no network round trip; GoogleFonts fetches webfonts at
  // first paint and stalls startup on a slow connection.
  static const _fontFallback = <String>[
    'Noto Sans Devanagari',
    'Noto Sans',
    'Segoe UI',
    'Roboto',
  ];

  static final ThemeData lightTheme = build(AppSkin.passenger, Brightness.light);
  static final ThemeData darkTheme = build(AppSkin.passenger, Brightness.dark);
  static final ThemeData crewLightTheme = build(AppSkin.crew, Brightness.light);
  static final ThemeData crewDarkTheme = build(AppSkin.crew, Brightness.dark);

  /// [accent] is the passenger's chosen colour. The crew skin ignores it —
  /// flag-blue is a role identity, not a preference, and a driver's app should
  /// never be able to look like a passenger's.
  static ThemeData build(
    AppSkin skin,
    Brightness brightness, {
    Color accent = crimson,
  }) {
    final seed = skin == AppSkin.crew ? flagBlue : accent;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: seed,
    );

    final isLight = brightness == Brightness.light;
    final surface = isLight ? Colors.white : const Color(0xFF14161C);
    // Crew work in a moving bus in daylight: their canvas is cooler and their
    // dark mode is nearly black, for contrast rather than mood.
    final canvas = isLight
        ? (skin == AppSkin.crew ? const Color(0xFFF2F4F8) : const Color(0xFFF7F8FA))
        : const Color(0xFF0B0D12);
    final outline = isLight ? const Color(0xFFE4E7EC) : const Color(0xFF272B34);

    final typography = Typography.material2021();
    final base = isLight ? typography.black : typography.white;
    final textTheme = base.apply(fontFamilyFallback: _fontFallback);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: textTheme,
      // Material 3 tints surfaces by elevation, which muddies white cards.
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
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? const Color(0xFFF9FAFB) : const Color(0xFF1A1D25),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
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
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: danger),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        side: BorderSide(color: outline),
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
          crimson: crimson,
          flagBlue: flagBlue,
          accent: seed,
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

/// Which skin is active, plus both flag colours, so a widget can reach for the
/// *other* one deliberately (e.g. a blue badge inside the crimson app).
class AppBrand extends ThemeExtension<AppBrand> {
  final AppSkin skin;
  final Color crimson;
  final Color flagBlue;

  /// The colour actually in force: the passenger's chosen accent, or flag-blue
  /// for crew.
  final Color accent;

  const AppBrand({
    required this.skin,
    required this.crimson,
    required this.flagBlue,
    required this.accent,
  });

  bool get isCrew => skin == AppSkin.crew;

  /// The gradient used on the balance card and every hero panel.
  List<Color> get heroGradient =>
      [accent, Color.lerp(accent, Colors.black, 0.34)!];

  @override
  AppBrand copyWith({
    AppSkin? skin,
    Color? crimson,
    Color? flagBlue,
    Color? accent,
  }) {
    return AppBrand(
      skin: skin ?? this.skin,
      crimson: crimson ?? this.crimson,
      flagBlue: flagBlue ?? this.flagBlue,
      accent: accent ?? this.accent,
    );
  }

  /// Lerped so an accent change cross-fades the hero gradients rather than
  /// snapping — `AnimatedTheme` in MaterialApp drives this for free.
  @override
  AppBrand lerp(covariant AppBrand? other, double t) {
    if (other == null) return this;
    return AppBrand(
      skin: t < 0.5 ? skin : other.skin,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      flagBlue: Color.lerp(flagBlue, other.flagBlue, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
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
