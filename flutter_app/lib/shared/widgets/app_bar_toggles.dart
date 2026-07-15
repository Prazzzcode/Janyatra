import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/locale_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';

/// EN / ने switch. Shows the language you would switch *to*, not the one you
/// are in — a button labelled with the current state reads as a status badge.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNe = ref.watch(localeProvider).languageCode == 'ne';

    return Tooltip(
      message: isNe ? 'Switch to English' : 'नेपालीमा बदल्नुहोस्',
      child: InkWell(
        onTap: () => ref.read(localeProvider.notifier).toggle(),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            isNe ? 'EN' : 'ने',
            style: context.text.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Resolve what the user actually sees: `ThemeMode.system` could be either.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      tooltip: isDark ? 'Light mode' : 'Dark mode',
      onPressed: () =>
          ref.read(themeModeProvider.notifier).toggle(Theme.of(context).brightness),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 0.75, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(isDark),
        ),
      ),
    );
  }
}

/// Both toggles, for any app bar's `actions`.
class AppBarToggles extends StatelessWidget {
  const AppBarToggles({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [LanguageToggle(), ThemeToggle()],
    );
  }
}
