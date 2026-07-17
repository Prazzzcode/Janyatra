import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../shared/widgets/accent_picker.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../core/providers/data_providers.dart';
import '../../../core/providers/kyc_providers.dart';
import '../../../core/models/kyc.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/qr_ticket_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notifications = true;
  bool _sosEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        actions: const [AppBarToggles(), SizedBox(width: 4)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: const Icon(Icons.person, color: Colors.white),
              ),
              title: Text(
                ref.watch(currentUserProvider).value?.name ?? '—',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                switch (ref.watch(currentUserProvider).value?.phone) {
                  final phone? when phone.isNotEmpty => '+977 $phone',
                  _ => '—',
                },
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {}, // TODO: no /profile route yet
            ),
          ),
          const SizedBox(height: 16),

          const AccentPicker(),
          const SizedBox(height: 16),

          Card(
            child: ListTile(
              leading: Icon(Icons.verified_user_outlined,
                  color: Theme.of(context).colorScheme.primary),
              title: const Text('Identity verification'),
              subtitle: Text(ref.watch(kycStatusProvider).labelEn),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/kyc'),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.language, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.language),
                  trailing: DropdownButton<String>(
                    value: ref.watch(localeProvider).languageCode,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ne', child: Text('नेपाली')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      ref.read(localeProvider.notifier).set(Locale(value));
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.dark_mode, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.darkMode),
                  // Resolve what is actually on screen: ThemeMode.system could
                  // be either, and a switch that lies about its state is worse
                  // than no switch at all.
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (value) => ref
                      .read(themeModeProvider.notifier)
                      .set(value ? ThemeMode.dark : ThemeMode.light),
                ),
                SwitchListTile(
                  secondary: Icon(Icons.notifications, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.notifications),
                  value: _notifications,
                  onChanged: (value) => setState(() => _notifications = value),
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
                SwitchListTile(
                  secondary: Icon(Icons.sos, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.sosEnabled),
                  value: _sosEnabled,
                  onChanged: (value) => setState(() => _sosEnabled = value),
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.offlineTicket,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Generate a QR ticket that works without internet',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    text: l10n.generateQr,
                    fullWidth: true,
                    onPressed: _showQrTicket,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.credit_card, color: Theme.of(context).colorScheme.primary),
                  title: Text('Linked Cards'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {}, // TODO: no /cards route yet
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.help_outline, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.help),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.support_agent, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.support),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                  title: Text(l10n.about),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showAbout(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          PrimaryButton(
            text: l10n.logout,
            fullWidth: true,
            backgroundColor: AppTheme.danger,
            // Navigating without signing out just bounces off the router's
            // redirect and lands back on the dashboard.
            onPressed: () => ref.read(authProvider.notifier).signOut(),
          ),
        ],
      ),
    );
  }

  void _showQrTicket() {
    final l10n = context.l10n;
    final cardUid = ref.read(primaryCardUidProvider);
    final userId = ref.read(authProvider).firebaseUser?.uid;

    // A ticket signed for a placeholder card would validate against a card the
    // passenger does not own. Refuse rather than mint a meaningless ticket.
    if (cardUid == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cardNotLinked)),
      );
      return;
    }

    // The HMAC key is injected at build time (--dart-define=QR_HMAC_SECRET). If
    // it is missing, refuse rather than crash — and never fall back to a
    // hardcoded key that anyone could forge tickets with.
    if (!QRTicketService.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Offline tickets are not enabled in this build.'),
        ),
      );
      return;
    }

    final qrData = QRTicketService.generate(
      cardUid: cardUid,
      userId: userId,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.qrTicket),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200,
            ),
            const SizedBox(height: 16),
            Text(
              'Show this to conductor',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Janyatra',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.directions_bus, size: 48, color: Color(0xFF1E88E5)),
      children: [
        const Text('Smart Transit System for Kathmandu Valley'),
        const SizedBox(height: 16),
        const Text('© 2024 Janyatra Team'),
      ],
    );
  }
}