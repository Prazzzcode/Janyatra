import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/route.dart';
import '../../../core/models/stop.dart';
import '../../../core/models/trip.dart';
import '../../../core/models/user.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/services/fare_engine.dart';
import '../../../core/motion/animated_widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/trip_card.dart';

class TripsScreen extends ConsumerStatefulWidget {
  const TripsScreen({super.key});

  @override
  ConsumerState<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends ConsumerState<TripsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController =
      TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trips),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.activeTrip),
            Tab(text: l10n.tripHistory),
            Tab(text: l10n.fareEstimator),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const _ActiveTripTab(),
          const _TripHistoryTab(),
          const _FareEstimatorTab(),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _EmptyState({required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 56,
                color: context.colors.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium
                    ?.copyWith(color: context.colors.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActiveTripTab extends ConsumerWidget {
  const _ActiveTripTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNe = context.locale.languageCode == 'ne';

    return ref.watch(userTripsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load trips',
            subtitle: '$e',
          ),
          data: (trips) {
            final active = trips
                .where((t) => t.status == TripStatus.active)
                .toList();
            if (active.isEmpty) {
              return _EmptyState(
                icon: Icons.directions_bus_outlined,
                title: 'No active trip',
                subtitle: context.l10n.tapCardToLink,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: active.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => FadeSlideIn(
                index: i,
                child: TripCard(trip: active[i], isNe: isNe),
              ),
            );
          },
        );
  }
}

class _TripHistoryTab extends ConsumerWidget {
  const _TripHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNe = context.locale.languageCode == 'ne';

    return ref.watch(userTripsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Could not load trips',
            subtitle: '$e',
          ),
          data: (trips) {
            final past = trips
                .where((t) => t.status != TripStatus.active)
                .toList();
            if (past.isEmpty) {
              return const _EmptyState(
                icon: Icons.history_rounded,
                title: 'No trips yet',
                subtitle: 'Completed trips will appear here.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: past.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) => FadeSlideIn(
                index: i,
                child: TripCard(trip: past[i], isNe: isNe),
              ),
            );
          },
        );
  }
}

class _FareEstimatorTab extends ConsumerStatefulWidget {
  const _FareEstimatorTab();

  @override
  ConsumerState<_FareEstimatorTab> createState() => _FareEstimatorTabState();
}

class _FareEstimatorTabState extends ConsumerState<_FareEstimatorTab> {
  Stop? _fromStop;
  Stop? _toStop;
  UserType? _userType;
  FareResult? _fareResult;

  void _calculateFare(List<Stop> stops, List<TransitRoute> routes) {
    final from = _fromStop;
    final to = _toStop;
    if (from == null || to == null) return;

    setState(() {
      // The engine walks the route's stop sequence and falls back to a straight
      // line only when no route serves both stops.
      _fareResult = FareEngine.estimate(
        from: from,
        to: to,
        userType: _userType ?? UserType.regular,
        stops: stops,
        routes: routes,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNe = context.locale.languageCode == 'ne';
    final stopsAsync = ref.watch(stopsProvider);
    final routes = ref.watch(routesProvider).value ?? const <TransitRoute>[];

    // Default the concession to whatever the signed-in user actually is.
    _userType ??= ref.watch(currentUserProvider).value?.type;

    return stopsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Could not load stops',
        subtitle: '$e',
      ),
      data: (stops) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.fareEstimator,
                      style: context.text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<Stop>(
                      initialValue: _fromStop,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.from,
                        prefixIcon: const Icon(Icons.trip_origin, size: 20),
                      ),
                      items: [
                        for (final stop in stops)
                          DropdownMenuItem(
                            value: stop,
                            child: Text(isNe ? stop.nameNe : stop.name),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _fromStop = v;
                        _fareResult = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<Stop>(
                      initialValue: _toStop,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.to,
                        prefixIcon: const Icon(Icons.place_outlined, size: 20),
                      ),
                      items: [
                        for (final stop in stops)
                          DropdownMenuItem(
                            value: stop,
                            child: Text(isNe ? stop.nameNe : stop.name),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _toStop = v;
                        _fareResult = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<UserType>(
                      initialValue: _userType ?? UserType.regular,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.userType,
                        prefixIcon: const Icon(Icons.person_outline, size: 20),
                      ),
                      items: [
                        for (final type in UserType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(isNe ? type.labelNe : type.labelEn),
                          ),
                      ],
                      onChanged: (v) => setState(() {
                        _userType = v;
                        _fareResult = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      text: l10n.estimateFare,
                      fullWidth: true,
                      onPressed: (_fromStop == null || _toStop == null)
                          ? null
                          : () => _calculateFare(stops, routes),
                    ),
                  ],
                ),
              ),
            ),
            if (_fareResult != null) ...[
              const SizedBox(height: AppSpacing.md),
              FadeSlideIn(
                // Re-keyed per result, so a fresh estimate replays the reveal
                // instead of silently swapping the numbers.
                index: _fareResult.hashCode,
                child: _FareBreakdown(result: _fareResult!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FareBreakdown extends StatelessWidget {
  final FareResult result;
  const _FareBreakdown({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final discountPct = ((1 - result.fareMultiplier) * 100).round();
    final saved = result.rawFare - result.finalFare;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(
              l10n.estimatedFare,
              style: context.text.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              formatCurrency(context, result.finalFare),
              style: context.text.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: context.colors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${l10n.estimatedDistance}: ${formatDistance(result.distanceKm)}',
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            _Row(label: l10n.baseFare, value: formatCurrency(context, result.baseFare)),
            const SizedBox(height: AppSpacing.sm),
            _Row(
              label: 'Per km × ${result.distanceKm.toStringAsFixed(1)} km',
              value: formatCurrency(
                  context, result.distanceKm * result.perKmRate),
            ),
            if (discountPct > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              _Row(
                label: 'Discount ($discountPct%)',
                value: '−${formatCurrency(context, saved)}',
                color: context.semantic.success,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Row({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: context.text.bodyMedium
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: context.text.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: color ?? context.colors.onSurface,
          ),
        ),
      ],
    );
  }
}
