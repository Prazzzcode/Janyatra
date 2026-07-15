import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/bus.dart';
import '../../../core/models/route.dart';
import '../../../core/models/stop.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/fare_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';

/// Current stop → next stop → final destination, from the bus's live GPS.
/// The spec asks for exactly these three, and this is the screen a driver
/// glances at.
class CrewRouteScreen extends ConsumerWidget {
  const CrewRouteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crew = ref.watch(currentCrewProvider);
    final busId = crew?.busId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route'),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: busId == null
          ? _centered(context, Icons.route_outlined, 'Not on a shift',
              'Start a shift to see your route.')
          : ref.watch(busProvider(busId)).when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => _centered(
                    context, Icons.error_outline_rounded, 'Error', '$e'),
                data: (bus) {
                  if (bus == null) {
                    return _centered(context, Icons.gps_off_rounded,
                        'No GPS yet', 'Waiting for the validator to report in.');
                  }
                  return _RouteBody(bus: bus);
                },
              ),
    );
  }

  Widget _centered(
      BuildContext context, IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 48,
                color: context.colors.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.md),
            Text(title,
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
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

class _RouteBody extends ConsumerWidget {
  final Bus bus;
  const _RouteBody({required this.bus});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNe = context.locale.languageCode == 'ne';
    final stops = ref.watch(stopsProvider).value ?? const <Stop>[];
    final routes = ref.watch(routesProvider).value ?? const <TransitRoute>[];

    final route = routes.where((r) => r.id == bus.routeId).firstOrNull;
    if (route == null || stops.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Order the route's stops as they are actually driven.
    final byId = {for (final s in stops) s.id: s};
    final ordered = [
      for (final id in route.stopIds)
        if (byId[id] != null) byId[id]!,
    ];
    if (ordered.isEmpty) {
      return const Center(child: Text('This route has no stops'));
    }

    // Nearest stop to the bus's current position is "where we are".
    var currentIndex = 0;
    var best = double.infinity;
    for (var i = 0; i < ordered.length; i++) {
      final d = FareEngine.haversineKm(
        bus.location.lat,
        bus.location.lng,
        ordered[i].lat,
        ordered[i].lng,
      );
      if (d < best) {
        best = d;
        currentIndex = i;
      }
    }

    final current = ordered[currentIndex];
    final next = currentIndex + 1 < ordered.length
        ? ordered[currentIndex + 1]
        : null;
    final last = ordered.last;

    String name(Stop s) => isNe ? s.nameNe : s.name;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: context.brand.heroGradient,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isNe ? route.nameNe : route.name,
                style: context.text.bodySmall
                    ?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                name(current),
                style: context.text.displaySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(Icons.speed_rounded,
                      size: 15, color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 5),
                  Text(
                    '${bus.location.speed.toStringAsFixed(0)} km/h',
                    style: context.text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.my_location_rounded,
                      size: 15, color: Colors.white.withValues(alpha: 0.8)),
                  const SizedBox(width: 5),
                  Text(
                    '${formatDistance(best)} away',
                    style: context.text.bodySmall
                        ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StopCard(
                label: 'Next stop',
                value: next == null ? 'Terminus' : name(next),
                icon: Icons.arrow_forward_rounded,
                highlight: true,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _StopCard(
                label: 'Final',
                value: name(last),
                icon: Icons.flag_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('All stops',
            style: context.text.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < ordered.length; i++)
                _StopRow(
                  name: name(ordered[i]),
                  passed: i < currentIndex,
                  current: i == currentIndex,
                  isLast: i == ordered.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StopCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _StopCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        highlight ? context.colors.primary : context.colors.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: context.text.bodySmall?.copyWith(color: color),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final String name;
  final bool passed;
  final bool current;
  final bool isLast;

  const _StopRow({
    required this.name,
    required this.passed,
    required this.current,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final primary = context.colors.primary;
    final muted = context.colors.onSurfaceVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: current ? 14 : 10,
                  height: current ? 14 : 10,
                  decoration: BoxDecoration(
                    color: current
                        ? primary
                        : (passed ? primary.withValues(alpha: 0.35) : Colors.transparent),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: passed || current
                          ? primary
                          : muted.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: passed
                          ? primary.withValues(alpha: 0.35)
                          : muted.withValues(alpha: 0.2),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                  top: AppSpacing.md, bottom: AppSpacing.md, right: AppSpacing.md),
              child: Text(
                name,
                style: context.text.bodyMedium?.copyWith(
                  fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                  color: current
                      ? context.colors.onSurface
                      : (passed ? muted : context.colors.onSurface),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
