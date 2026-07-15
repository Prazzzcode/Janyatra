import 'package:flutter/material.dart';

import '../../core/models/trip.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final bool isNe;
  final VoidCallback? onTap;

  const TripCard({
    super.key,
    required this.trip,
    required this.isNe,
    this.onTap,
  });

  String _name(TapEvent tap) => isNe ? tap.stopNameNe : tap.stopName;

  @override
  Widget build(BuildContext context) {
    final tapOut = trip.tapOut;
    final status = _StatusStyle.of(context, trip.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: status.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(status.icon, size: 20, color: status.color),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name(trip.tapIn),
                          style: context.text.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.arrow_downward_rounded,
                                size: 13,
                                color: context.colors.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                // An active trip has no tap-out yet; saying so
                                // beats rendering a blank line.
                                tapOut == null
                                    ? context.l10n.tapOutToEndTrip
                                    : _name(tapOut),
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        trip.fare == null
                            ? '—'
                            : formatCurrency(context, trip.fare!),
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatTime(trip.createdAt),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _Chip(
                      icon: Icons.straighten_rounded,
                      label: trip.distanceKm == null
                          ? '—'
                          : formatDistance(trip.distanceKm!),
                    ),
                  ),
                  Expanded(
                    child: _Chip(
                      icon: Icons.calendar_today_rounded,
                      label: formatDateTime(context, trip.createdAt),
                    ),
                  ),
                  Expanded(
                    child: _Chip(
                      icon: status.icon,
                      label: status.label,
                      color: status.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusStyle {
  final IconData icon;
  final Color color;
  final String label;

  const _StatusStyle(this.icon, this.color, this.label);

  static _StatusStyle of(BuildContext context, TripStatus status) {
    final semantic = context.semantic;
    return switch (status) {
      TripStatus.completed =>
        _StatusStyle(Icons.check_circle_rounded, semantic.success, 'Completed'),
      TripStatus.active => _StatusStyle(
          Icons.directions_bus_rounded, context.colors.primary, 'Active'),
      TripStatus.incomplete => _StatusStyle(
          Icons.warning_amber_rounded, semantic.warning, 'Incomplete'),
      // The settlement worker flags a trip whose fare outran the balance.
      TripStatus.flagged =>
        _StatusStyle(Icons.error_rounded, semantic.danger, 'Unpaid'),
    };
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _Chip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? context.colors.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 14, color: c),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall
                ?.copyWith(color: c, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
