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

/// A stepped verification flow, in the shape people already know from eSewa:
/// personal details, then address, then document, then review. Each step
/// validates before it will let you move on, so nothing incomplete reaches the
/// automated engine.
class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  static const _steps = ['Personal', 'Address', 'Document', 'Review'];

  int _step = 0;

  // Step 1
  final _nameController = TextEditingController();
  DateTime? _dob;
  String? _gender;
  final _occupationController = TextEditingController();

  // Step 2
  String? _province;
  final _districtController = TextEditingController();
  final _municipalityController = TextEditingController();
  final _wardController = TextEditingController();
  final _toleController = TextEditingController();

  // Step 3
  IdDocumentType _docType = IdDocumentType.citizenship;
  final _numberController = TextEditingController();
  final _institutionController = TextEditingController();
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
    for (final c in [
      _nameController,
      _occupationController,
      _districtController,
      _municipalityController,
      _wardController,
      _toleController,
      _numberController,
      _institutionController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _step1Valid =>
      _nameController.text.trim().length >= 3 && _dob != null && _gender != null;

  bool get _step2Valid =>
      _province != null &&
      _districtController.text.trim().isNotEmpty &&
      _municipalityController.text.trim().isNotEmpty &&
      (int.tryParse(_wardController.text.trim()) ?? 0) > 0;

  bool get _step3Valid {
    if (_numberController.text.trim().isEmpty) return false;
    if (_docType.needsInstitution &&
        _institutionController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  bool get _canAdvance => switch (_step) {
        0 => _step1Valid,
        1 => _step2Valid,
        2 => _step3Valid,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    // A decision replaces the whole flow — you are done, one way or another.
    if (_decision != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Verification result')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            FadeSlideIn(child: _DecisionCard(decision: _decision!)),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your identity'),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: Column(
        children: [
          _StepBar(step: _step, labels: _steps),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: switch (_step) {
                0 => _personal(),
                1 => _address(),
                2 => _document(),
                _ => _review(),
              },
            ),
          ),
          _footer(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- steps

  Widget _personal() => _StepBody(
        title: 'Your details',
        subtitle: 'As they appear on your identity document.',
        children: [
          _text(_nameController, 'Full name',
              formatters: [LengthLimitingTextInputFormatter(60)]),
          const SizedBox(height: AppSpacing.md),
          _DateField(
            dob: _dob,
            onPick: (d) => setState(() => _dob = d),
          ),
          const SizedBox(height: AppSpacing.md),
          _dropdown<String>(
            label: 'Gender',
            value: _gender,
            items: genderOptions,
            display: (g) => g,
            onChanged: (v) => setState(() => _gender = v),
          ),
          const SizedBox(height: AppSpacing.md),
          _text(_occupationController, 'Occupation (optional)',
              formatters: [LengthLimitingTextInputFormatter(40)]),
        ],
      );

  Widget _address() => _StepBody(
        title: 'Where you live',
        subtitle: 'Your permanent address in Nepal.',
        children: [
          _dropdown<String>(
            label: 'Province',
            value: _province,
            items: nepalProvinces,
            display: (p) => p,
            onChanged: (v) => setState(() => _province = v),
          ),
          const SizedBox(height: AppSpacing.md),
          _text(_districtController, 'District',
              formatters: [LengthLimitingTextInputFormatter(30)]),
          const SizedBox(height: AppSpacing.md),
          _text(_municipalityController, 'Municipality / Rural municipality',
              formatters: [LengthLimitingTextInputFormatter(40)]),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: _text(_wardController, 'Ward no.',
                    keyboard: TextInputType.number,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ]),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _text(_toleController, 'Tole / Street (optional)',
                    formatters: [LengthLimitingTextInputFormatter(40)]),
              ),
            ],
          ),
        ],
      );

  Widget _document() {
    final isNe = context.locale.languageCode == 'ne';
    return _StepBody(
      title: 'Your document',
      subtitle: 'Choose the ID you want to verify with.',
      children: [
        _dropdown<IdDocumentType>(
          label: 'Document type',
          value: _docType,
          items: IdDocumentType.values,
          display: (t) => isNe ? t.labelNe : t.labelEn,
          onChanged: (v) => setState(() => _docType = v!),
        ),
        const SizedBox(height: AppSpacing.md),
        _text(_numberController, 'Document number',
            hint: _docType.numberHint,
            formatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Za-z\-]')),
              LengthLimitingTextInputFormatter(24),
            ]),
        if (_docType.needsInstitution) ...[
          const SizedBox(height: AppSpacing.md),
          _text(_institutionController, 'College / University',
              formatters: [LengthLimitingTextInputFormatter(80)]),
        ],
        const SizedBox(height: AppSpacing.md),
        _PhotoAttach(
          attached: _photoAttached,
          onToggle: () => setState(() => _photoAttached = !_photoAttached),
        ),
      ],
    );
  }

  Widget _review() {
    final isNe = context.locale.languageCode == 'ne';
    final ward = _wardController.text.trim();
    return _StepBody(
      title: 'Check your details',
      subtitle: 'Make sure everything is right before you submit.',
      children: [
        _reviewGroup('Personal', {
          'Name': _nameController.text.trim(),
          'Date of birth':
              _dob == null ? '—' : formatDateTime(context, _dob!).split(' ').first,
          'Gender': _gender ?? '—',
          if (_occupationController.text.trim().isNotEmpty)
            'Occupation': _occupationController.text.trim(),
        }),
        const SizedBox(height: AppSpacing.md),
        _reviewGroup('Address', {
          'Province': _province ?? '—',
          'District': _districtController.text.trim(),
          'Municipality': _municipalityController.text.trim(),
          'Ward': ward,
          if (_toleController.text.trim().isNotEmpty)
            'Tole': _toleController.text.trim(),
        }),
        const SizedBox(height: AppSpacing.md),
        _reviewGroup('Document', {
          'Type': isNe ? _docType.labelNe : _docType.labelEn,
          'Number': _numberController.text.trim(),
          if (_docType.needsInstitution)
            'Institution': _institutionController.text.trim(),
          'Photo': _photoAttached ? 'Attached' : 'Not attached',
        }),
      ],
    );
  }

  // -------------------------------------------------------------- footer

  Widget _footer() {
    final isLast = _step == _steps.length - 1;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            if (_step > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _submitting
                      ? null
                      : () => setState(() => _step--),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  child: const Text('Back'),
                ),
              ),
            if (_step > 0) const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                text: isLast ? 'Submit for verification' : 'Continue',
                icon: isLast ? Icons.verified_user_rounded : null,
                isLoading: _submitting,
                fullWidth: true,
                onPressed: !_canAdvance
                    ? null
                    : isLast
                        ? _submit
                        : () => setState(() => _step++),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- helpers

  Widget _text(
    TextEditingController controller,
    String label, {
    String? hint,
    List<TextInputFormatter>? formatters,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      inputFormatters: formatters,
      keyboardType: keyboard,
      // Rebuild so the Continue button enables the moment the step is valid.
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) display,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in items)
          DropdownMenuItem(value: item, child: Text(display(item))),
      ],
      onChanged: onChanged,
    );
  }

  Widget _reviewGroup(String title, Map<String, String> rows) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: context.text.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
                )),
            const SizedBox(height: AppSpacing.sm),
            for (final e in rows.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(e.key,
                          style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant)),
                    ),
                    Expanded(
                      child: Text(e.value,
                          style: context.text.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final uid = ref.read(currentUserProvider).value?.uid;
    final claimed =
        ref.read(currentUserProvider).value?.type ?? UserType.regular;
    if (uid == null) return;

    final submission = KycSubmission(
      fullName: _nameController.text.trim(),
      dob: _dob,
      gender: _gender,
      occupation: _occupationController.text.trim().isEmpty
          ? null
          : _occupationController.text.trim(),
      province: _province,
      district: _districtController.text.trim(),
      municipality: _municipalityController.text.trim(),
      ward: int.tryParse(_wardController.text.trim()),
      tole: _toleController.text.trim().isEmpty
          ? null
          : _toleController.text.trim(),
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

class _StepBar extends StatelessWidget {
  final int step;
  final List<String> labels;

  const _StepBar({required this.step, required this.labels});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            _dot(context, i),
            if (i != labels.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  color: i < step
                      ? context.colors.primary
                      : Theme.of(context).dividerColor,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _dot(BuildContext context, int i) {
    final done = i < step;
    final active = i == step;
    final color = (done || active)
        ? context.colors.primary
        : Theme.of(context).dividerColor;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: (done || active) ? color : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
              : Center(
                  child: Text('${i + 1}',
                      style: TextStyle(
                        color: active ? Colors.white : color,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      )),
                ),
        ),
        const SizedBox(height: 4),
        Text(labels[i],
            style: context.text.labelSmall?.copyWith(
              color: active
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            )),
      ],
    );
  }
}

class _StepBody extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _StepBody({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return FadeSlideIn(
      key: ValueKey(title),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title,
              style: context.text.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle,
              style: context.text.bodyMedium
                  ?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final DateTime? dob;
  final ValueChanged<DateTime> onPick;

  const _DateField({required this.dob, required this.onPick});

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
          dob == null
              ? 'Tap to choose'
              : formatDateTime(context, dob!).split(' ').first,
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
              attached ? Icons.check_circle_rounded : Icons.add_a_photo_outlined,
              color: color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attached
                        ? 'Document photo attached'
                        : 'Attach document photo',
                    style: context.text.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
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
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => Navigator.of(context).maybePop(),
            style: FilledButton.styleFrom(backgroundColor: color),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
