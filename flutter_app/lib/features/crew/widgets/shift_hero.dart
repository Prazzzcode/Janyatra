import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/crew_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

/// The crew equivalent of the passenger's balance card: the one panel that says
/// what state you are in. On shift it names the bus and the route; off shift it
/// is the button that starts the day.
class ShiftHero extends ConsumerStatefulWidget {
  const ShiftHero({super.key});

  @override
  ConsumerState<ShiftHero> createState() => _ShiftHeroState();
}

class _ShiftHeroState extends ConsumerState<ShiftHero> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final crew = ref.watch(currentCrewProvider);
    final shift = ref.watch(currentShiftProvider).value;
    if (crew == null) return const SizedBox.shrink();

    final onShift = crew.busId != null;
    final gradient = context.brand.heroGradient;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: onShift
                            ? const Color(0xFF4ADE80)
                            : Colors.white70,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      onShift ? 'On shift' : 'Off shift',
                      style: context.text.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (onShift && shift != null)
                Text(
                  formatDuration(DateTime.now().difference(shift.startedAt)),
                  style: context.text.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            onShift ? 'Bus' : 'Ready to drive',
            style: context.text.bodySmall
                ?.copyWith(color: Colors.white.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            onShift ? crew.busId! : '—',
            style: context.text.displaySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonal(
              onPressed: _busy ? null : (onShift ? _end : _start),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 46),
              ),
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : Text(onShift ? 'End shift' : 'Start shift'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _start() async {
    final crew = ref.read(currentCrewProvider);
    if (crew == null) return;

    final busId = await _pickBus();
    if (busId == null || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(crewServiceProvider).startShift(crew, busId);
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

  Future<void> _end() async {
    final crew = ref.read(currentCrewProvider);
    if (crew == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(crewServiceProvider).endShift(crew);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The buses a crew member can sign on to are the ones the operator seeded —
  /// a driver should not be able to invent a bus number.
  Future<String?> _pickBus() async {
    final buses = ref.read(allBusIdsProvider).value ?? const <String>[];

    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Pick your bus',
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (buses.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text('No buses registered'),
              ),
            for (final busId in buses)
              ListTile(
                leading: Icon(Icons.directions_bus_rounded,
                    color: context.colors.primary),
                title: Text(busId,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                onTap: () => Navigator.pop(context, busId),
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
