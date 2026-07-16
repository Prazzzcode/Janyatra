import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/trip.dart';
import '../../core/providers/data_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/motion/animated_widgets.dart';
import '../../shared/widgets/app_bar_toggles.dart';
import '../../shared/widgets/balance_card.dart';
import '../../shared/widgets/credit_banner.dart';
import '../../shared/widgets/kyc_banner.dart';
import '../../shared/widgets/quick_action_button.dart';
import '../../shared/widgets/trip_card.dart';
import '../assistant/screens/assistant_screen.dart';
import '../safety/screens/safety_screen.dart';
import '../settings/screens/settings_screen.dart';
import '../trips/screens/trips_screen.dart';
import '../wallet/screens/wallet_screen.dart';

/// Which bottom-nav tab is showing. A provider rather than local state so
/// "See all trips" on the home tab can switch tabs.
final bottomNavProvider = StateProvider<int>((ref) => 0);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const _tabs = [
    _HomeTab(),
    TripsScreen(),
    WalletScreen(),
    AssistantScreen(),
    SafetyScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final index = ref.watch(bottomNavProvider);

    return Scaffold(
      body: IndexedStack(index: index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) =>
            ref.read(bottomNavProvider.notifier).state = i,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.directions_bus_outlined),
            selectedIcon: const Icon(Icons.directions_bus_rounded),
            label: l10n.trips,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet_rounded),
            label: l10n.wallet,
          ),
          const NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'Assistant',
          ),
          NavigationDestination(
            icon: const Icon(Icons.shield_outlined),
            selectedIcon: const Icon(Icons.shield_rounded),
            label: l10n.safety,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}

class _HomeTab extends ConsumerWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserProvider);
    final tripsAsync = ref.watch(userTripsProvider);
    final cardUid = ref.watch(primaryCardUidProvider);
    final isNe = context.locale.languageCode == 'ne';

    final user = userAsync.value;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(stopsProvider);
            ref.invalidate(routesProvider);
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                titleSpacing: AppSpacing.md,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user == null ? l10n.appTitle : _greeting(context),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      user?.name ?? l10n.appTitle,
                      style: context.text.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                actions: [
                  const LanguageToggle(),
                  const ThemeToggle(),
                  IconButton(
                    tooltip: l10n.qrTicket,
                    icon: const Icon(Icons.qr_code_rounded),
                    onPressed: () => context.go('/qr-ticket'),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
                sliver: SliverList.list(
                  children: [
                    BalanceCard(
                      balance: user?.balance ?? 0,
                      cardUid: cardUid,
                      isLoading: userAsync.isLoading,
                      onTopUp: () =>
                          ref.read(bottomNavProvider.notifier).state = 2,
                    ),
                    if (userAsync.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          'Could not load your balance: ${userAsync.error}',
                          style: context.text.bodySmall
                              ?.copyWith(color: context.semantic.danger),
                        ),
                      ),
                    // Both render nothing when they have nothing to say.
                    const SizedBox(height: AppSpacing.md),
                    const KycBanner(),
                    if ((user?.outstandingCredit ?? 0) > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      const CreditBanner(),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: QuickActionButton(
                            icon: Icons.add_rounded,
                            label: l10n.topUp,
                            onTap: () =>
                                ref.read(bottomNavProvider.notifier).state = 2,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: QuickActionButton(
                            icon: Icons.qr_code_rounded,
                            label: l10n.qrTicket,
                            onTap: () => context.go('/qr-ticket'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: QuickActionButton(
                            icon: Icons.calculate_outlined,
                            label: l10n.fareEstimator,
                            onTap: () =>
                                ref.read(bottomNavProvider.notifier).state = 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.recentTrips,
                          style: context.text.titleMedium?.copyWith(
                            fontFamily: AppFonts.display,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              ref.read(bottomNavProvider.notifier).state = 1,
                          child: Text('See all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    tripsAsync.when(
                      loading: () => const _TripsPlaceholder.loading(),
                      error: (e, _) => _TripsPlaceholder.error('$e'),
                      data: (trips) {
                        if (trips.isEmpty) {
                          return _TripsPlaceholder.empty(
                            cardLinked: cardUid != null,
                          );
                        }
                        final recent = trips.take(3).toList();
                        return Column(
                          children: [
                            for (var i = 0; i < recent.length; i++) ...[
                              FadeSlideIn(
                                index: i,
                                child: TripCard(trip: recent[i], isNe: isNe),
                              ),
                              if (i != recent.length - 1)
                                const SizedBox(height: AppSpacing.sm),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    final isNe = context.locale.languageCode == 'ne';
    if (hour < 12) return isNe ? 'शुभ प्रभात' : 'Good morning';
    if (hour < 17) return isNe ? 'शुभ दिन' : 'Good afternoon';
    return isNe ? 'शुभ साँझ' : 'Good evening';
  }
}

/// Loading, empty and error all render at the same size, so the layout does not
/// jump as the trip stream resolves.
class _TripsPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool showSpinner;
  final Color? tint;

  const _TripsPlaceholder._({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.showSpinner = false,
    this.tint,
  });

  const _TripsPlaceholder.loading()
      : this._(
          title: 'Loading trips',
          subtitle: '',
          icon: Icons.history_rounded,
          showSpinner: true,
        );

  const _TripsPlaceholder.error(String message)
      : this._(
          title: 'Could not load trips',
          subtitle: message,
          icon: Icons.error_outline_rounded,
        );

  const _TripsPlaceholder.empty({required bool cardLinked})
      : this._(
          title: 'No trips yet',
          subtitle: cardLinked
              ? 'Tap your card on a bus validator to start a trip.'
              : 'Link a card to start travelling.',
          icon: Icons.directions_bus_outlined,
        );

  @override
  Widget build(BuildContext context) {
    final color = tint ?? context.colors.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xl, horizontal: AppSpacing.md),
        child: Column(
          children: [
            if (showSpinner)
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            else
              Icon(icon, size: 36, color: color.withValues(alpha: 0.6)),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: context.text.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(color: color),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
