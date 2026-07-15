import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/kyc.dart';
import '../../../core/models/user.dart';
import '../../../core/motion/animated_widgets.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/kyc_providers.dart';
import '../../../core/services/kyc_verifier.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/primary_button.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _numberController = TextEditingController();
  final _institutionController = TextEditingController();

  IdDocumentType _docType = IdDocumentType.citizenship;
  DateTime? _dob;
  bool _photoAttached = false;
  bool _submitting = false;
  KycDecision? _decision;

  @override
  void initState() {
    super.initState();
    _nameController.text = ref.read(currentUserProvider).value?.name ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _institutionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNe = context.locale.languageCode == 'ne';
    final decision = _decision;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your identity'),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _Intro(),
            const SizedBox(height: AppSpacing.md),
            _field(
              controller: _nameController,
              label: 'Full name (as on document)',
              formatters: [LengthLimitingTextInputFormatter(60)],
              validator: (v) =>
                  (v ?? '').trim().length < 3 ? 'Enter your full name' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            _DobField(
              dob: _dob,
              onPick: (d) => setState(() => _dob = d),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<IdDocumentType>(
              initialValue: _docType,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Document type'),
              items: [
                for (final t in IdDocumentType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Text(isNe ? t.labelNe : t.labelEn),
                  ),
              ],
              onChanged: (v) => setState(() {
                _docType = v!;
                _decision = null;
              }),
            ),
            const SizedBox(height: AppSpacing.md),
            _field(
              controller: _numberController,
              label: 'Document number',
              hint: _docType.numberHint,
              formatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z\-]')),
                LengthLimitingTextInputFormatter(24),
              ],
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter the document number' : null,
            ),
            if (_docType.needsInstitution) ...[
              const SizedBox(height: AppSpacing.md),
              _field(
                controller: _institutionController,
                label: 'College / University',
                formatters: [LengthLimitingTextInputFormatter(80)],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _PhotoAttach(
              attached: _photoAttached,
              onToggle: () => setState(() => _photoAttached = !_photoAttached),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              text: 'Verify identity',
              icon: Icons.verified_user_rounded,
              isLoading: _submitting,
              fullWidth: true,
              onPressed: _submit,
            ),
            if (decision != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                index: decision.hashCode,
                child: _DecisionCard(decision: decision),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      inputFormatters: formatters,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick your date of birth')),
      );
      return;
    }

    final uid = ref.read(currentUserProvider).value?.uid;
    final claimed =
        ref.read(currentUserProvider).value?.type ?? UserType.regular;
    if (uid == null) return;

    final submission = KycSubmission(
      fullName: _nameController.text.trim(),
      dob: _dob,
      documentType: _docType,
      documentNumber: _numberController.text.trim(),
      institution: _institutionController.text.trim().isEmpty
          ? null
          : _institutionController.text.trim(),
      claimedType: claimed,
      photoAttached: _photoAttached,
    );

    setState(() => _submitting = true);
    try {
      final decision =
          await ref.read(kycServiceProvider).submit(uid, submission);
      if (!mounted) return;
      setState(() => _decision = decision);
      HapticFeedback.mediumImpact();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppTheme.danger),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _Intro extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Why verify?',
                style: context.text.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Verifying your identity unlocks emergency travel credit and a '
              'higher wallet limit. Your details are checked automatically.',
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _DobField extends StatelessWidget {
  final DateTime? dob;
  final ValueChanged<DateTime> onPick;

  const _DobField({required this.dob, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: dob ?? DateTime(now.year - 25),
          firstDate: DateTime(now.year - 120),
          lastDate: now,
          helpText: 'Date of birth',
        );
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date of birth',
          prefixIcon: Icon(Icons.cake_outlined, size: 20),
        ),
        child: Text(
          dob == null ? 'Tap to choose' : formatDateTime(context, dob!).split(' ').first,
          style: context.text.bodyLarge?.copyWith(
            color: dob == null ? context.colors.onSurfaceVariant : null,
          ),
        ),
      ),
    );
  }
}

class _PhotoAttach extends StatelessWidget {
  final bool attached;
  final VoidCallback onToggle;

  const _PhotoAttach({required this.attached, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final color = attached ? context.semantic.success : context.colors.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: attached ? color : Theme.of(context).dividerColor,
            width: attached ? 1.6 : 1,
          ),
          color: attached ? color.withValues(alpha: 0.06) : null,
        ),
        child: Row(
          children: [
            Icon(
              attached
                  ? Icons.check_circle_rounded
                  : Icons.add_a_photo_outlined,
              color: color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attached ? 'Document photo attached' : 'Attach document photo',
                    style: context.text.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    // Honest label: the photo is not stored in the demo.
                    'Shown for confirmation · uploaded to encrypted storage in production',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.colors.onSurfaceVariant),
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

class _DecisionCard extends StatelessWidget {
  final KycDecision decision;
  const _DecisionCard({required this.decision});

  @override
  Widget build(BuildContext context) {
    final (color, icon, title) = switch (decision.status) {
      KycStatus.verified => (
          context.semantic.success,
          Icons.verified_rounded,
          'Verified',
        ),
      KycStatus.pending => (
          context.semantic.warning,
          Icons.hourglass_top_rounded,
          'Sent for review',
        ),
      KycStatus.rejected => (
          context.semantic.danger,
          Icons.cancel_rounded,
          'Could not verify',
        ),
      KycStatus.unverified => (
          context.colors.onSurfaceVariant,
          Icons.help_outline_rounded,
          'Not verified',
        ),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: AppSpacing.sm),
              Text(title,
                  style: context.text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700, color: color)),
              const Spacer(),
              Text('${(decision.confidence * 100).round()}%',
                  style: context.text.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Automated check — validated on your device',
            style: context.text.bodySmall
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          const Divider(height: AppSpacing.lg),
          for (final reason in decision.reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                reason,
                style: context.text.bodySmall?.copyWith(
                  color: reason.startsWith('✗')
                      ? context.semantic.danger
                      : reason.startsWith('⚠')
                          ? context.semantic.warning
                          : context.colors.onSurface,
                ),
              ),
            ),
          if (decision.status == KycStatus.verified) ...[
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              style: FilledButton.styleFrom(backgroundColor: color),
              child: const Text('Done'),
            ),
          ],
        ],
      ),
    );
  }
}
