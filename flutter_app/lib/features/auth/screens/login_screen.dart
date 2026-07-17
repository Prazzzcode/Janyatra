import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        // Someone who cannot read English needs the switch before they log in,
        // not buried in Settings behind the login wall.
        actions: const [AppBarToggles(), SizedBox(width: 4)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.welcome,
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                CustomTextField(
                  controller: _phoneController,
                  label: l10n.phoneNumber,
                  hint: '98XXXXXXXX',
                  keyboardType: TextInputType.phone,
                  prefixText: '+977 ',
                  inputFormatters: Validators.phoneFormatters,
                  maxLength: Validators.phoneLength,
                  textInputAction: TextInputAction.done,
                  validator: Validators.phone,
                  onSubmitted: (_) => _sendOtp(),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  text: l10n.sendOtp,
                  isLoading: _isLoading,
                  onPressed: _sendOtp,
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/register'),
                  child: Text(l10n.register),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final phone = _phoneController.text.trim();
    await ref.read(authProvider.notifier).signInWithPhone(phone);

    if (!mounted) return;
    setState(() => _isLoading = false);

    final auth = ref.read(authProvider);

    // A failed verifyPhoneNumber leaves an error on the auth state; navigating
    // regardless would strand the user on an OTP screen no code is coming to.
    if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: Colors.red),
      );
      return;
    }

    // Only move on once Firebase has really sent a code (codeSent) or already
    // signed the user in via Android auto-retrieval (firebaseUser). Otherwise
    // the OTP screen would open with no verificationId to redeem.
    if (!auth.codeSent && auth.firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not send the code. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (context.mounted) {
      context.go(
        Uri(path: '/register', queryParameters: {'phone': phone}).toString(),
      );
    }
  }
}