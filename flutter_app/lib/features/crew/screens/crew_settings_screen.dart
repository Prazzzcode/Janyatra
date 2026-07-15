import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/crew.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_bar_toggles.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../auth/providers/auth_provider.dart';

class CrewSettingsScreen extends ConsumerWidget {
  const CrewSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final crew = ref.watch(currentCrewProvider);
    final shift = ref.watch(currentShiftProvider).value;
    final isNe = context.locale.languageCode == 'ne';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        actions: const [AppBarToggles(), SizedBox(width: AppSpacing.xs)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: context.colors.primary,
                child: Icon(
                  crew?.role == CrewRole.driver
                      ? Icons.drive_eta_rounded
                      : Icons.confirmation_number_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(
                crew?.name ?? '—',
                style: context.text.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                [
                  if (crew != null) isNe ? crew.role.labelNe : crew.role.labelEn,
                  if (crew?.phone != null) '+977 ${crew!.phone}',
                ].join(' · '),
              ),
            ),
          ),
          if (crew?.licenseNo != null) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: ListTile(
                leading: Icon(Icons.badge_outlined, color: context.colors.primary),
                title: const Text('Licence'),
                trailing: Text(
                  crew!.licenseNo!,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading:
                      Icon(Icons.directions_bus_rounded, color: context.colors.primary),
                  title: const Text('Current bus'),
                  trailing: Text(
                    crew?.busId ?? 'Off shift',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (shift != null) ...[
                  const Divider(),
                  ListTile(
                    leading:
                        Icon(Icons.schedule_rounded, color: context.colors.primary),
                    title: const Text('On shift for'),
                    trailing: Text(
                      formatDuration(
                          DateTime.now().difference(shift.startedAt)),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.language, color: context.colors.primary),
                  title: Text(l10n.language),
                  trailing: DropdownButton<String>(
                    value: ref.watch(localeProvider).languageCode,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'ne', child: Text('नेपाली')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      ref.read(localeProvider.notifier).set(Locale(v));
                    },
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  secondary:
                      Icon(Icons.dark_mode, color: context.colors.primary),
                  title: Text(l10n.darkMode),
                  value: Theme.of(context).brightness == Brightness.dark,
                  onChanged: (v) => ref
                      .read(themeModeProvider.notifier)
                      .set(v ? ThemeMode.dark : ThemeMode.light),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            text: l10n.logout,
            icon: Icons.logout_rounded,
            fullWidth: true,
            backgroundColor: AppTheme.danger,
            onPressed: () => _confirmSignOut(context, ref, crew),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Signing out does not end your shift. End the shift first if you '
            'are done for the day.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    WidgetRef ref,
    CrewMember? crew,
  ) async {
    final onShift = crew?.busId != null;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logout),
        content: Text(
          onShift
              ? 'You are still on shift on ${crew!.busId}. Sign out anyway?'
              : 'Sign out of this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.close),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.logout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authProvider.notifier).signOut();
    }
  }
}
