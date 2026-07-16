import 'package:flutter/material.dart';

import '../../core/motion/animated_widgets.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// The balance hero from the design: a dark card with an accent glow bleeding
/// out of the top corner, the amount in Space Grotesk, an Active pill, the
/// masked card, and a solid accent Top-up pill.
///
/// The settlement worker decrements the balance from outside the app, so the
/// parent feeds this from a stream — the number counting down on its own after
/// a card tap is the moment the demo turns on.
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
    final brand = context.brand;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Container(
        decoration: BoxDecoration(
          color: brand.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: brand.accent.withValues(alpha: 0.28)),
        ),
        child: Stack(
          children: [
            // Accent glow, top-right — the design's signature radial highlight.
            Positioned(
              right: -70,
              top: -90,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [brand.accent.withValues(alpha: 0.30), Colors.transparent],
                    stops: const [0, 0.72],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.balance,
                        style: context.text.bodySmall?.copyWith(
                          color: brand.muted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      _StatusPill(active: cardUid != null),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (isLoading)
                    SizedBox(
                      height: 46,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(brand.accentLight),
                          ),
                        ),
                      ),
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          'रु',
                          style: context.text.headlineSmall?.copyWith(
                            color: brand.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedCurrency(
                          value: balance,
                          format: (v) => v.toStringAsFixed(0),
                          style: context.text.displayMedium?.copyWith(
                            color: brand.bright,
                            fontWeight: FontWeight.w600,
                            height: 1,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        _maskedCard,
                        style: context.text.titleSmall?.copyWith(
                          color: brand.bright.withValues(alpha: 0.85),
                          letterSpacing: 2.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (onTopUp != null)
                        _TopUpPill(onTap: onTopUp!),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopUpPill extends StatelessWidget {
  final VoidCallback onTap;
  const _TopUpPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Material(
      color: brand.accent,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 18, color: brand.onAccent),
              const SizedBox(width: 4),
              Text(
                context.l10n.topUp,
                style: context.text.labelLarge?.copyWith(
                  color: brand.onAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final bool active;
  const _StatusPill({required this.active});

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final green = context.semantic.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: active ? green : brand.dim,
              shape: BoxShape.circle,
              boxShadow: active
                  ? [BoxShadow(color: green.withValues(alpha: 0.5), blurRadius: 6)]
                  : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            active ? 'Active' : 'Inactive',
            style: context.text.labelSmall?.copyWith(
              color: active ? green : brand.dim,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
