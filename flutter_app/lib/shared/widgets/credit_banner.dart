import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user.dart';
import '../../core/providers/data_providers.dart';
import '../../core/services/firebase_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';

/// Emergency travel credit: the passenger rode with a zero balance rather than
/// being stranded. Shows what is owed, when, and offers to settle it.
class CreditBanner extends ConsumerStatefulWidget {
  const CreditBanner({super.key});

  @override
  ConsumerState<CreditBanner> createState() => _CreditBannerState();
}

class _CreditBannerState extends ConsumerState<CreditBanner> {
  bool _repaying = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).value;
    if (user == null || user.outstandingCredit <= 0) {
      return const SizedBox.shrink();
    }

    final owed = FirebaseService.amountToRepay(user.outstandingCredit);
    final canRepay = user.balance >= owed;
    final suspended = user.suspended;
    final accent = suspended ? context.semantic.danger : context.semantic.warning;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                suspended
                    ? Icons.block_rounded
                    : Icons.account_balance_rounded,
                size: 19,
                color: accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  suspended
                      ? 'Card suspended — credit unpaid'
                      : context.l10n.emergencyCredit,
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            suspended
                ? 'Repay ${formatCurrency(context, owed)} to travel again.'
                : 'You borrowed ${formatCurrency(context, user.outstandingCredit)}. '
                    'Repay ${formatCurrency(context, owed)}'
                    '${_dueSuffix(context, user)}.',
            style: context.text.bodySmall
                ?.copyWith(color: context.colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: (!canRepay || _repaying) ? null : _repay,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    minimumSize: const Size(0, 44),
                  ),
                  child: _repaying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text('Repay ${formatCurrency(context, owed)}'),
                ),
              ),
            ],
          ),
          if (!canRepay) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Top up to at least ${formatCurrency(context, owed)} first.',
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  String _dueSuffix(BuildContext context, AppUser user) {
    final due = user.creditDueAt;
    if (due == null) return '';
    final days = due.difference(DateTime.now()).inDays;
    if (days < 0) return ' — overdue';
    return ' ${context.l10n.repayIn} $days ${context.l10n.days}';
  }

  Future<void> _repay() async {
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(currentUserProvider).value?.uid;
    if (uid == null) return;

    final outstanding =
        ref.read(currentUserProvider).value?.outstandingCredit ?? 0;
    if (outstanding <= 0) return;

    setState(() => _repaying = true);
    try {
      await ref.read(firebaseServiceProvider).requestRepay(uid, outstanding);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Repayment submitted — your balance updates shortly.'),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _repaying = false);
    }
  }
}
