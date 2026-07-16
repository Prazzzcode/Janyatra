import 'package:flutter/material.dart';

import '../../core/models/trip.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// The compact trip row from the design: a status-tinted icon square, the
/// "From → To" line with its time, the fare on the right, and a thin status
/// footer.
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
    final brand = context.brand;
    final tapOut = trip.tapOut;
    final status = _StatusStyle.of(context, trip.status);
    final to = tapOut == null ? '…' : _name(tapOut);

    return Material(
      color: brand.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: brand.outline),
          ),
          padding: const EdgeInsets.all(AppSpacing.md - 2),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: status.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(Icons.directions_bus_rounded,
                        size: 20, color: status.color),
                  ),
                  const SizedBox(width: AppSpacing.sm + 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_name(trip.tapIn)} → $to',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: brand.bright,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatDateTime(context, trip.createdAt),
                          style: context.text.bodySmall
                              ?.copyWith(color: brand.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    trip.fare == null
                        ? 'रु —'
                        : '−रु ${trip.fare!.toStringAsFixed(0)}',
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: brand.bright,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Container(height: 1, color: brand.outline),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(status.icon, size: 15, color: status.color),
                  const SizedBox(width: 6),
                  Text(
                    status.label,
                    style: context.text.labelMedium?.copyWith(
                      color: status.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (trip.distanceKm != null)
                    Text(
                      formatDistance(trip.distanceKm!),
                      style: context.text.labelMedium?.copyWith(color: brand.muted),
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
          Icons.directions_bus_rounded, context.brand.accentLight, 'Active'),
      TripStatus.incomplete => _StatusStyle(
          Icons.warning_amber_rounded, semantic.warning, 'Incomplete'),
      // The settlement worker flags a trip whose fare outran the balance.
      TripStatus.flagged =>
        _StatusStyle(Icons.error_rounded, semantic.danger, 'Unpaid'),
    };
  }
}
