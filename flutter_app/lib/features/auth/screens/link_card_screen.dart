import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/models/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/primary_button.dart';
import '../providers/auth_provider.dart';

class LinkCardScreen extends ConsumerStatefulWidget {
  const LinkCardScreen({super.key});

  @override
  ConsumerState<LinkCardScreen> createState() => _LinkCardScreenState();
}

class _LinkCardScreenState extends ConsumerState<LinkCardScreen> {
  MobileScannerController? _scannerController;
  final _manualController = TextEditingController();

  // Scanning needs a camera. On web and desktop there usually isn't a usable
  // one, so manual entry is the default there rather than a dead end.
  late bool _manualMode = kIsWeb;
  String? _cardUid;
  UserType _selectedType = UserType.regular;
  bool _isLinking = false;

  @override
  void dispose() {
    _scannerController?.dispose();
    _manualController.dispose();
    super.dispose();
  }

  void _setManual(bool manual) {
    setState(() {
      _manualMode = manual;
      _cardUid = null;
      if (manual) {
        _scannerController?.dispose();
        _scannerController = null;
      } else {
        _scannerController ??= MobileScannerController();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNe = context.locale.languageCode == 'ne';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.linkCard),
        actions: [
          TextButton.icon(
            onPressed: () => _setManual(!_manualMode),
            icon: Icon(_manualMode
                ? Icons.qr_code_scanner_rounded
                : Icons.keyboard_rounded),
            label: Text(_manualMode ? l10n.scanQr : 'Enter UID'),
          ),
          const AppBarToggles(),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_manualMode) _buildManualEntry(l10n) else _buildScanner(l10n),
              if (_cardUid != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: context.semantic.success),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _cardUid!,
                            style: context.text.titleSmall?.copyWith(
                              fontFamily: 'monospace',
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _cardUid = null),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<UserType>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.userType),
                  items: [
                    for (final type in UserType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(isNe ? type.labelNe : type.labelEn),
                      ),
                  ],
                  onChanged: (v) => setState(() => _selectedType = v!),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  text: l10n.linkCard,
                  isLoading: _isLinking,
                  fullWidth: true,
                  onPressed: _linkCard,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManualEntry(dynamic l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.tapCardToLink,
                style: context.text.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Type the UID printed on your Janyatra card, e.g. 04A1B2C3D4',
              style: context.text.bodySmall
                  ?.copyWith(color: context.colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _manualController,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              // Mifare UIDs are uppercase hex; reject anything else up front.
              inputFormatters: Validators.cardUidFormatters,
              style: const TextStyle(fontFamily: 'monospace', letterSpacing: 2),
              decoration: const InputDecoration(
                labelText: 'Card UID',
                hintText: '04A1B2C3D4',
              ),
              onSubmitted: (_) => _acceptManual(),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              text: 'Continue',
              fullWidth: true,
              onPressed: _acceptManual,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanner(dynamic l10n) {
    final controller = _scannerController ??= MobileScannerController();
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: SizedBox(
            height: 320,
            child: MobileScanner(controller: controller, onDetect: _onDetect),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.tapCardToLink,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium
                ?.copyWith(color: context.colors.onSurfaceVariant)),
      ],
    );
  }

  void _acceptManual() {
    final uid = _manualController.text.trim().toUpperCase();
    final error = Validators.cardUid(uid);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() => _cardUid = uid);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_cardUid != null) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.length >= 8) {
        setState(() => _cardUid = value.toUpperCase());
        break;
      }
    }
  }

  void _linkCard() async {
    final uid = _cardUid;
    if (uid == null) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isLinking = true);
    await ref.read(authProvider.notifier).linkCard(uid, _selectedType);
    if (!mounted) return;
    setState(() => _isLinking = false);

    final error = ref.read(authProvider).error;
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.danger),
      );
      return;
    }
    // The router's redirect sends us to /dashboard once cardUids is non-empty.
  }
}
