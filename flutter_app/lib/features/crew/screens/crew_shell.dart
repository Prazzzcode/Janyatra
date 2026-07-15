import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/crew.dart';
import '../../../core/providers/crew_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/providers/auth_provider.dart';
import 'card_check_screen.dart';
import 'crew_home_screen.dart';
import 'crew_incident_screen.dart';
import 'crew_route_screen.dart';
import 'crew_settings_screen.dart';

final crewNavProvider = StateProvider<int>((ref) => 0);

/// The crew world. Same design system as the passenger app, flag-blue skin —
/// so logging in as a driver visibly hands you a different product.
class CrewShell extends ConsumerWidget {
  const CrewShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(crewNavProvider);
    final crew = ref.watch(currentCrewProvider);

    // Only conductors check cards; a driver has both hands on the wheel.
    final isConductor = crew?.role == CrewRole.conductor;

    final tabs = <Widget>[
      const CrewHomeScreen(),
      const CrewRouteScreen(),
      if (isConductor) const CardCheckScreen(),
      const CrewIncidentScreen(),
      const CrewSettingsScreen(),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard_rounded),
        label: 'Shift',
      ),
      const NavigationDestination(
        icon: Icon(Icons.route_outlined),
        selectedIcon: Icon(Icons.route_rounded),
        label: 'Route',
      ),
      if (isConductor)
        const NavigationDestination(
          icon: Icon(Icons.credit_card_outlined),
          selectedIcon: Icon(Icons.credit_card_rounded),
          label: 'Check',
        ),
      const NavigationDestination(
        icon: Icon(Icons.report_outlined),
        selectedIcon: Icon(Icons.report_rounded),
        label: 'Report',
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings_rounded),
        label: context.l10n.settings,
      ),
    ];

    // Guard against a stale index when the role (and so the tab count) changes.
    final safeIndex = index.clamp(0, tabs.length - 1);

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) =>
            ref.read(crewNavProvider.notifier).state = i,
        destinations: destinations,
      ),
    );
  }
}

/// Shown while the crew record is still resolving. Sign-out is reachable so a
/// stuck lookup is never a dead end.
class CrewSplash extends ConsumerWidget {
  const CrewSplash({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).signOut(),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
