import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/services/crew_service.dart';
import '../../../core/services/qr_ticket_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/primary_button.dart';

/// The inspector flow. A conductor types a card UID (or pastes a QR payload)
/// and gets one verdict: is this person allowed to be on this bus.
class CardCheckScreen extends ConsumerStatefulWidget {
  const CardCheckScreen({super.key});

  @override
  ConsumerState<CardCheckScreen> createState() => _CardCheckScreenState();
}

class _CardCheckScreenState extends ConsumerState<CardCheckScreen> {
  final _controller = TextEditingController();
  CardCheck? _result;
  ValidationResult? _qrResult;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check a card'),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Card UID or QR ticket',
                    style: context.text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Type the UID on the card, or paste a scanned offline ticket.',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    // A conductor may paste a whole QR payload here, so hex-only
                    // formatters would corrupt it. Cap the length instead and
                    // let _check() tell the two apart by shape.
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(600),
                    ],
                    style: const TextStyle(
                        fontFamily: 'monospace', letterSpacing: 1.5),
                    decoration: const InputDecoration(
                      hintText: '04A1B2C3D4',
                      prefixIcon: Icon(Icons.credit_card_rounded, size: 20),
                    ),
                    onSubmitted: (_) => _check(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    text: 'Check',
                    icon: Icons.search_rounded,
                    isLoading: _busy,
                    fullWidth: true,
                    onPressed: _check,
                  ),
                ],
              ),
            ),
          ),
          if (_qrResult != null) ...[
            const SizedBox(height: AppSpacing.md),
            _QrVerdict(result: _qrResult!),
          ],
          if (_result != null) ...[
            const SizedBox(height: AppSpacing.md),
            _CardVerdict(check: _result!),
          ],
        ],
      ),
    );
  }

  Future<void> _check() async {
    final raw = _controller.text.trim();
    if (raw.isEmpty) return;

    setState(() {
      _busy = true;
      _result = null;
      _qrResult = null;
    });

    try {
      // A QR ticket is a signed JSON blob; a card UID is bare hex. Telling them
      // apart by shape means the conductor uses one field for both.
      if (raw.startsWith('{')) {
        final qr = QRTicketService.validate(raw);
        setState(() => _qrResult = qr);
        if (qr.valid && qr.cardUid != null) {
          final check =
              await ref.read(crewServiceProvider).checkCard(qr.cardUid!);
          if (mounted) setState(() => _result = check);
        }
        return;
      }

      final uid = raw.toUpperCase();
      final check = await ref.read(crewServiceProvider).checkCard(uid);
      if (!mounted) return;
      setState(() => _result = check);
      HapticFeedback.mediumImpact();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _QrVerdict extends StatelessWidget {
  final ValidationResult result;
  const _QrVerdict({required this.result});

  @override
  Widget build(BuildContext context) {
    final ok = result.valid;
    final color = ok ? context.semantic.success : context.semantic.danger;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(ok ? Icons.verified_rounded : Icons.gpp_bad_rounded,
              color: color, size: 26),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok
                      ? context.l10n.validTicket
                      : context.l10n.invalidTicket,
                  style: context.text.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, color: color),
                ),
                if (result.reason != null)
                  Text(
                    result.reason!,
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                if (ok && result.expiresAt != null)
                  Text(
                    'Valid until ${formatTime(result.expiresAt!)}',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardVerdict extends StatelessWidget {
  final CardCheck check;
  const _CardVerdict({required this.check});

  @override
  Widget build(BuildContext context) {
    final isNe = context.locale.languageCode == 'ne';
    final color = check.ok ? context.semantic.success : context.semantic.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              Icon(
                check.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: color,
                size: 44,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                check.verdict,
                textAlign: TextAlign.center,
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700, color: color),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                check.cardUid,
                style: context.text.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  letterSpacing: 1.5,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (check.found) ...[
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                _row(context, 'Holder', check.ownerName ?? '—'),
                const Divider(),
                _row(
                  context,
                  context.l10n.userType,
                  check.ownerType == null
                      ? '—'
                      : (isNe
                          ? check.ownerType!.labelNe
                          : check.ownerType!.labelEn),
                ),
                const Divider(),
                _row(
                  context,
                  context.l10n.balance,
                  check.balance == null
                      ? '—'
                      : formatCurrency(context, check.balance!),
                  // A conductor needs to notice an empty card immediately.
                  valueColor: (check.balance ?? 0) <= 0
                      ? context.semantic.danger
                      : null,
                ),
                if (check.outstandingCredit > 0) ...[
                  const Divider(),
                  _row(
                    context,
                    context.l10n.emergencyCredit,
                    formatCurrency(context, check.outstandingCredit),
                    valueColor: context.semantic.warning,
                  ),
                ],
              ],
            ),
          ),
          if (check.fraudFlags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shield_rounded,
                            size: 18, color: context.semantic.danger),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Open fraud flags',
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: context.semantic.danger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final flag in check.fraudFlags)
                          Chip(
                            label: Text(flag.replaceAll('_', ' ')),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.text.bodyMedium
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          Text(
            value,
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor ?? context.colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
