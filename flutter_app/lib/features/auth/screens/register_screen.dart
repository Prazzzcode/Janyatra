import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

  // Resend countdown. A code was just sent when this screen opened, so start
  // the clock immediately; "Resend" only lights up once it reaches zero.
  static const _resendSeconds = 60;
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  /// Leaving registration means abandoning the half-finished sign-in, so drop
  /// the Firebase session and go back to /login. Used by both the app-bar back
  /// button and the hardware/gesture back (via PopScope) — otherwise the router
  /// keeps redirecting an unfinished user straight back here.
  void _goBackToLogin() {
    _timer?.cancel();
    ref.read(authProvider.notifier).signOut();
    if (mounted) context.go('/login');
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _isResending) return;
    setState(() => _isResending = true);

    final messenger = ScaffoldMessenger.of(context);
    await ref.read(authProvider.notifier).resendOtp();
    if (!mounted) return;
    setState(() => _isResending = false);

    final error = ref.read(authProvider).error;
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppTheme.danger),
      );
      return;
    }
    _startCountdown();
    messenger.showSnackBar(
      const SnackBar(content: Text('A new code is on its way.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNe = context.locale.languageCode == 'ne';

    // Android may auto-read the SMS and sign the user in before they type
    // anything. When that has happened the phone is already verified, so we
    // drop the OTP field and only ask for a name.
    final phoneVerified = ref.watch(authProvider).firebaseUser != null;

    return PopScope(
      // Nothing to pop (this screen was reached via context.go), so intercept
      // the system back and route to /login ourselves.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBackToLogin();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.register),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back to login',
            onPressed: _goBackToLogin,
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
                    phoneVerified ? l10n.name : l10n.verify,
                    style: context.text.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    phoneVerified
                        ? 'Phone verified. Just your name and you are in.'
                        : widget.phoneNumber.isEmpty
                            ? l10n.enterOtp
                            : 'Sent to +977 ${widget.phoneNumber}',
                    style: context.text.bodyMedium
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (!phoneVerified) ...[
                    CustomTextField(
                      controller: _otpController,
                      label: l10n.otp,
                      hint: '••••••',
                      keyboardType: TextInputType.number,
                      inputFormatters: Validators.otpFormatters,
                      maxLength: Validators.otpLength,
                      validator: Validators.otp,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _ResendRow(
                      secondsLeft: _secondsLeft,
                      isResending: _isResending,
                      onResend: _resend,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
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
                    onPressed: () => _verifyAndCreate(phoneVerified),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _verifyAndCreate(bool phoneVerified) async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(authProvider.notifier);

    setState(() => _isLoading = true);

    // Skip OTP verification when Android already auto-verified the number.
    if (!phoneVerified) {
      await notifier.verifyOtp(_otpController.text.trim());
      final otpError = ref.read(authProvider).error;
      if (otpError != null) {
        if (mounted) setState(() => _isLoading = false);
        messenger.showSnackBar(
          SnackBar(content: Text(otpError), backgroundColor: AppTheme.danger),
        );
        return;
      }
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

/// "Resend in 0:42" while counting down, a tappable "Resend code" at zero.
class _ResendRow extends StatelessWidget {
  const _ResendRow({
    required this.secondsLeft,
    required this.isResending,
    required this.onResend,
  });

  final int secondsLeft;
  final bool isResending;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final canResend = secondsLeft == 0 && !isResending;
    final label = isResending
        ? 'Sending…'
        : canResend
            ? 'Resend code'
            : 'Resend in 0:${secondsLeft.toString().padLeft(2, '0')}';

    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: canResend ? onResend : null,
        icon: Icon(
          canResend ? Icons.refresh_rounded : Icons.timer_outlined,
          size: 18,
        ),
        label: Text(label),
      ),
    );
  }
}
