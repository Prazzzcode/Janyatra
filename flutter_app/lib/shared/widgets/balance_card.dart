import 'package:flutter/material.dart';

import '../../core/motion/animated_widgets.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// Shows the live balance. The settlement worker decrements it from outside the
/// app, so the parent feeds this from a stream — the number moving on its own
/// after a card tap is the moment the demo turns on.
class BalanceCard extends StatelessWidget {
  final double balance;
  final String? cardUid;
  final bool isLoading;
  final VoidCallback? onTopUp;

  const BalanceCard({
    super.key,
    required this.balance,
    this.cardUid,
    this.isLoading = false,
    this.onTopUp,
  });

  /// `04A1B2C3D4` -> `•••• C3D4`, so a real UID is never fully on screen.
  String get _maskedCard {
    final uid = cardUid;
    if (uid == null) return 'No card linked';
    if (uid.length <= 4) return uid;
    return '•••• ${uid.substring(uid.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;

    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.appTitle,
                style: context.text.titleMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
              _StatusPill(active: cardUid != null),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            context.l10n.balance,
            style: context.text.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (isLoading)
            const SizedBox(
              height: 44,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
            )
          else
            // Counts to the new figure rather than snapping. The settlement
            // worker decrements this from outside the app, so the number moving
            // on its own is the moment a card tap becomes visible.
            AnimatedCurrency(
              value: balance,
              format: (v) => formatCurrency(context, v),
              style: context.text.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _maskedCard,
                style: context.text.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontFamily: 'monospace',
                  letterSpacing: 1.5,
                ),
              ),
              if (onTopUp != null)
                FilledButton.tonal(
                  onPressed: onTopUp,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(context.l10n.topUp),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool active;
  const _StatusPill({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              color: active ? const Color(0xFF4ADE80) : Colors.white70,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            active ? 'Active' : 'Inactive',
            style: context.text.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
