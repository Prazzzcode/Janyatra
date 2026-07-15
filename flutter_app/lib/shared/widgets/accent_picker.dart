import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion.dart';
import '../../core/providers/accent_provider.dart';
import '../../core/providers/crew_providers.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_theme.dart';

/// Pick the app's accent colour. Every swatch re-seeds the whole Material
/// scheme, and `AnimatedTheme` cross-fades the change across the entire tree.
class AccentPicker extends ConsumerWidget {
  const AccentPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(accentProvider);

    // Crew are locked to flag-blue: a driver's app should never be able to look
    // like a passenger's. Say so rather than showing a picker that does nothing.
    if (ref.watch(isCrewProvider)) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.palette_outlined, color: context.colors.primary),
          title: const Text('Theme colour'),
          subtitle: const Text('Crew apps always use the operator blue'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette_rounded,
                    size: 20, color: context.colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'Theme colour',
                  style: context.text.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  selected.label,
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final accent in AppAccent.values)
                  _Swatch(
                    accent: accent,
                    selected: accent == selected,
                    onTap: () =>
                        ref.read(accentProvider.notifier).set(accent),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: accent.label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.duration(context, Motion.medium),
          curve: Motion.spring,
          width: selected ? 46 : 40,
          height: selected ? 46 : 40,
          decoration: BoxDecoration(
            color: accent.seed,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? context.colors.onSurface
                  : Colors.transparent,
              width: 2.5,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.seed.withValues(alpha: 0.45),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: Motion.duration(context, Motion.fast),
            child: const Icon(Icons.check_rounded,
                color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}
