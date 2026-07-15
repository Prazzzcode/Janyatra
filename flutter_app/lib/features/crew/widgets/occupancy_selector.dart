import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/crew.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// How full the bus is. One tap, because a conductor is standing in a moving
/// vehicle — no dropdowns, no confirmation dialogs.
class OccupancySelector extends ConsumerStatefulWidget {
  const OccupancySelector({super.key});

  @override
  ConsumerState<OccupancySelector> createState() => _OccupancySelectorState();
}

class _OccupancySelectorState extends ConsumerState<OccupancySelector> {
  Occupancy? _selected;
  bool _busy = false;

  Color _colorFor(BuildContext context, Occupancy o) => switch (o) {
        Occupancy.empty => context.semantic.success,
        Occupancy.seats => context.semantic.success,
        Occupancy.standing => context.semantic.warning,
        Occupancy.full => context.semantic.danger,
      };

  IconData _iconFor(Occupancy o) => switch (o) {
        Occupancy.empty => Icons.airline_seat_recline_extra_rounded,
        Occupancy.seats => Icons.event_seat_rounded,
        Occupancy.standing => Icons.people_rounded,
        Occupancy.full => Icons.do_not_disturb_on_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final isNe = context.locale.languageCode == 'ne';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'How full is the bus?',
              style:
                  context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (_busy) ...[
              const SizedBox(width: AppSpacing.sm),
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Passengers waiting at the next stop see this.',
          style: context.text.bodySmall
              ?.copyWith(color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            for (final o in Occupancy.values) ...[
              Expanded(child: _tile(context, o, isNe)),
              if (o != Occupancy.values.last)
                const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, Occupancy o, bool isNe) {
    final selected = _selected == o;
    final color = _colorFor(context, o);

    return Material(
      color: selected ? color.withValues(alpha: 0.14) : Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: _busy ? null : () => _report(o),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? color : Theme.of(context).dividerColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.md, horizontal: AppSpacing.xs),
          child: Column(
            children: [
              Icon(_iconFor(o), color: color, size: 22),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isNe ? o.labelNe : o.labelEn,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: selected ? color : context.colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _report(Occupancy o) async {
    final busId = ref.read(currentCrewProvider)?.busId;
    if (busId == null) return;

    setState(() {
      _selected = o;
      _busy = true;
    });
    try {
      await ref.read(crewServiceProvider).setOccupancy(busId, o);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
