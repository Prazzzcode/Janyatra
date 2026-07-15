import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/kyc.dart';
import '../../core/providers/kyc_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// Prompts an unverified passenger to verify, and shows the state once they
/// have. Renders nothing for a fully verified user — the job is done.
class KycBanner extends ConsumerWidget {
  const KycBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(kycStatusProvider);
    if (status == KycStatus.verified) return const SizedBox.shrink();

    final (color, icon, title, subtitle, cta) = switch (status) {
      KycStatus.pending => (
          context.semantic.warning,
          Icons.hourglass_top_rounded,
          'Verification under review',
          'An operator is checking your details. Credit unlocks once approved.',
          null,
        ),
      KycStatus.rejected => (
          context.semantic.danger,
          Icons.error_outline_rounded,
          'Verification failed',
          'Some details did not check out. Tap to try again.',
          'Try again',
        ),
      _ => (
          context.colors.primary,
          Icons.verified_user_outlined,
          'Verify your identity',
          'Unlock emergency credit and a higher wallet limit.',
          'Verify now',
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: context.text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700, color: color)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurface)),
              ],
            ),
          ),
          if (cta != null) ...[
            const SizedBox(width: AppSpacing.sm),
            FilledButton(
              onPressed: () => context.go('/kyc'),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(cta),
            ),
          ],
        ],
      ),
    );
  }
}
