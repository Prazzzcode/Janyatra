import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String phoneNumber;

  const RegisterScreen({super.key, required this.phoneNumber});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _otpController = TextEditingController();
  UserType _selectedType = UserType.regular;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNe = context.locale.languageCode == 'ne';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.register),
        // Signed in but with no profile, every route redirects back here. This
        // is the only way out short of clearing site data.
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.logout,
          onPressed: () => ref.read(authProvider.notifier).signOut(),
        ),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          // Without a Form the field validators never run, so an empty name or
          // a short OTP would sail straight through to Firebase.
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.verify,
                  style: context.text.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.phoneNumber.isEmpty
                      ? l10n.enterOtp
                      : 'Sent to +977 ${widget.phoneNumber}',
                  style: context.text.bodyMedium
                      ?.copyWith(color: context.colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.lg),
                CustomTextField(
                  controller: _otpController,
                  label: l10n.otp,
                  hint: '••••••',
                  keyboardType: TextInputType.number,
                  inputFormatters: Validators.otpFormatters,
                  maxLength: Validators.otpLength,
                  validator: Validators.otp,
                ),
                const SizedBox(height: AppSpacing.md),
                CustomTextField(
                  controller: _nameController,
                  label: l10n.name,
                  hint: l10n.enterName,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: Validators.nameFormatters,
                  maxLength: Validators.nameMaxLength,
                  validator: Validators.name,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<UserType>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.userType,
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                  ),
                  items: [
                    for (final type in UserType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(isNe ? type.labelNe : type.labelEn),
                      ),
                  ],
                  onChanged: (v) => setState(() => _selectedType = v!),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  text: l10n.verify,
                  isLoading: _isLoading,
                  fullWidth: true,
                  onPressed: _verifyAndCreate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _verifyAndCreate() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(authProvider.notifier);

    setState(() => _isLoading = true);

    await notifier.verifyOtp(_otpController.text.trim());
    final otpError = ref.read(authProvider).error;
    if (otpError != null) {
      if (mounted) setState(() => _isLoading = false);
      messenger.showSnackBar(
        SnackBar(content: Text(otpError), backgroundColor: AppTheme.danger),
      );
      return;
    }

    await notifier.createProfile(_nameController.text.trim(), _selectedType);
    final profileError = ref.read(authProvider).error;

    // The router redirects to /link-card once the profile exists, so this
    // widget may already be gone; guard before touching its state.
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (profileError != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(profileError), backgroundColor: AppTheme.danger),
      );
    }
  }
}
