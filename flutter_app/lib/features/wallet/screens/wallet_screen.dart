import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/trip.dart';
import '../../../core/models/user.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/motion/animated_widgets.dart';
import '../../../core/services/payment_mock.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final _amountController = TextEditingController();
  String _selectedProvider = 'esewa';
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // The Add Money button prints the amount, so it has to rebuild as you type.
    _amountController.addListener(_onAmountChanged);
  }

  void _onAmountChanged() => setState(() {});

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserProvider);
    final amount = double.tryParse(_amountController.text) ?? 0;
    final isNe = context.locale.languageCode == 'ne';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.wallet),
        actions: const [AppBarToggles(), SizedBox(width: 4)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BalanceBanner(
              balance: userAsync.value?.balance ?? 0,
              isLoading: userAsync.isLoading,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.topUp,
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final quick in PaymentMock.quickAmounts)
                  ChoiceChip(
                    label: Text(formatCurrency(context, quick)),
                    selected: amount == quick,
                    onSelected: (selected) {
                      if (selected) {
                        _amountController.text =
                            quick.toStringAsFixed(0);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            CustomTextField(
              controller: _amountController,
              label: l10n.amount,
              hint: '0',
              keyboardType: TextInputType.number,
              prefixText: 'रु ',
              inputFormatters: Validators.amountFormatters,
              validator: Validators.amount,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.paymentMethod,
                style: context.text.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: [
                  for (final entry in PaymentMock.providers.entries)
                    RadioListTile<String>(
                      title: Text(entry.value),
                      value: entry.key,
                      // ignore: deprecated_member_use
                      groupValue: _selectedProvider,
                      // ignore: deprecated_member_use
                      onChanged: (v) =>
                          setState(() => _selectedProvider = v!),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              text: amount > 0
                  ? '${l10n.addMoney} ${formatCurrency(context, amount)}'
                  : l10n.addMoney,
              isLoading: _isProcessing,
              fullWidth: true,
              // Gate on the same rule the validator enforces. Enabling the
              // button at रु 1 and then rejecting it reads as a broken app.
              onPressed:
                  Validators.amount(_amountController.text) == null
                      ? _processTopUp
                      : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.transactionHistory,
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            _FareHistory(isNe: isNe),
          ],
        ),
      ),
    );
  }

  void _processTopUp() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (Validators.amount(_amountController.text) != null) return;
    final amount = double.tryParse(_amountController.text) ?? 0;

    final uid = ref.read(authProvider).firebaseUser?.uid;
    if (uid == null) return;

    // Unverified accounts are capped. You cannot hold much money for someone
    // whose identity you have not established — the NRB-compliance line made
    // concrete.
    final user = ref.read(currentUserProvider).value;
    if (user != null && user.balance + amount > user.balanceCap) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            user.isVerified
                ? 'That would exceed the wallet limit of '
                    '${formatCurrency(context, user.balanceCap)}.'
                : 'Unverified wallets are capped at '
                    '${formatCurrency(context, user.balanceCap)}. '
                    'Verify your identity to add more.',
          ),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final result = await PaymentMock.process(
        provider: _selectedProvider,
        amount: amount,
        userId: uid,
      );

      // Balance is server-authoritative. File the verified payment as a top-up
      // request; the settlement worker applies it within the KYC balance cap
      // and the balance updates reactively. A client can no longer write its
      // own balance, so this is the only way money can move in.
      if (result.success) {
        await ref.read(firebaseServiceProvider).requestTopUp(
              uid: uid,
              amount: amount,
              provider: _selectedProvider,
              transactionId: result.transactionId,
            );
      }

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content:
              Text(result.success ? l10n.paymentSuccess : l10n.paymentFailed),
          backgroundColor: result.success ? AppTheme.success : AppTheme.danger,
        ),
      );
      if (result.success) _amountController.clear();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }
}

class _BalanceBanner extends StatelessWidget {
  final double balance;
  final bool isLoading;

  const _BalanceBanner({required this.balance, required this.isLoading});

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
          Text(
            context.l10n.balance,
            style: context.text.bodySmall
                ?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: AppSpacing.xs),
          if (isLoading)
            const SizedBox(
              height: 42,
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
            AnimatedCurrency(
              value: balance,
              format: (v) => formatCurrency(context, v),
              style: context.text.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

/// Only fares are persisted; the mock top-ups leave no record anywhere, so this
/// shows the debits the settlement worker actually wrote.
class _FareHistory extends ConsumerWidget {
  final bool isNe;
  const _FareHistory({required this.isNe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(userTripsProvider).when(
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (e, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text('$e',
                  style: context.text.bodySmall
                      ?.copyWith(color: context.semantic.danger)),
            ),
          ),
          data: (trips) {
            final charged =
                trips.where((t) => (t.fare ?? 0) > 0).take(8).toList();
            if (charged.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Center(
                    child: Text(
                      'No transactions yet',
                      style: context.text.bodyMedium
                          ?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                  ),
                ),
              );
            }
            return Card(
              child: Column(
                children: [
                  for (final trip in charged) ...[
                    _FareTile(trip: trip, isNe: isNe),
                    if (trip != charged.last)
                      const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
                  ],
                ],
              ),
            );
          },
        );
  }
}

class _FareTile extends StatelessWidget {
  final Trip trip;
  final bool isNe;

  const _FareTile({required this.trip, required this.isNe});

  @override
  Widget build(BuildContext context) {
    final from = isNe ? trip.tapIn.stopNameNe : trip.tapIn.stopName;
    final to = trip.tapOut == null
        ? '—'
        : (isNe ? trip.tapOut!.stopNameNe : trip.tapOut!.stopName);

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: context.colors.primary.withValues(alpha: 0.1),
        child: Icon(Icons.directions_bus_rounded,
            size: 19, color: context.colors.primary),
      ),
      title: Text('$from → $to',
          style: context.text.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
      subtitle: Text(formatDateTime(context, trip.createdAt),
          style: context.text.bodySmall
              ?.copyWith(color: context.colors.onSurfaceVariant)),
      trailing: Text(
        '−${formatCurrency(context, trip.fare!)}',
        style: context.text.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: context.semantic.danger,
        ),
      ),
    );
  }
}
