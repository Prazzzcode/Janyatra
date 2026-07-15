import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/crew.dart';
import '../../../core/models/trip.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../widgets/occupancy_selector.dart';
import '../widgets/shift_hero.dart';

class CrewHomeScreen extends ConsumerWidget {
  const CrewHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crew = ref.watch(currentCrewProvider);
    final isNe = context.locale.languageCode == 'ne';

    if (crew == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final onboard = ref.watch(onboardTripsProvider);
    final revenue = ref.watch(shiftRevenueProvider);
    final onShift = crew.busId != null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.md,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isNe ? crew.role.labelNe : crew.role.labelEn,
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            Text(
              crew.name,
              style:
                  context.text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
        children: [
          const ShiftHero(),
          if (onShift) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    icon: Icons.people_alt_rounded,
                    label: 'On board',
                    value: '${onboard.length}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _Stat(
                    icon: Icons.payments_rounded,
                    label: 'This shift',
                    value: formatCurrency(context, revenue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const OccupancySelector(),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Passengers on board',
              style:
                  context.text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (onboard.isEmpty)
              const _EmptyBoard()
            else
              for (final trip in onboard) ...[
                _OnboardTile(trip: trip, isNe: isNe),
                if (trip != onboard.last) const SizedBox(height: AppSpacing.sm),
              ],
          ] else ...[
            const SizedBox(height: AppSpacing.lg),
            const _OffShiftHint(),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Stat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 17, color: context.colors.primary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              style: context.text.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// One passenger currently aboard. A conductor should be able to match this to
/// a face: where they got on, when, and how they are paying.
class _OnboardTile extends StatelessWidget {
  final Trip trip;
  final bool isNe;

  const _OnboardTile({required this.trip, required this.isNe});

  @override
  Widget build(BuildContext context) {
    final boarded = isNe ? trip.tapIn.stopNameNe : trip.tapIn.stopName;
    final riding = DateTime.now().difference(trip.tapIn.timestamp);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(Icons.person_rounded,
                  color: context.colors.primary, size: 21),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '•••• ${trip.cardUid.substring(trip.cardUid.length - 4)}',
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Boarded at $boarded',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatDuration(riding),
                  style: context.text.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  formatTime(trip.tapIn.timestamp),
                  style: context.text.bodySmall
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBoard extends StatelessWidget {
  const _EmptyBoard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        child: Column(
          children: [
            Icon(Icons.airline_seat_recline_normal_rounded,
                size: 36,
                color: context.colors.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No one aboard yet',
              style: context.text.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Passengers appear here the moment they tap in.',
              textAlign: TextAlign.center,
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _OffShiftHint extends StatelessWidget {
  const _OffShiftHint();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            Icon(Icons.schedule_rounded,
                size: 40, color: context.colors.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              'You are off shift',
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Start a shift and pick your bus to begin taking passengers.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
