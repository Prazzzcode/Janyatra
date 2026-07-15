import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../features/crew/screens/crew_shell.dart';
import '../motion/motion.dart';
import '../providers/crew_providers.dart';
import '../../features/auth/screens/link_card_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/kyc/screens/kyc_screen.dart';
import '../../features/safety/screens/safety_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/trips/screens/trips_screen.dart';
import '../../features/wallet/screens/wallet_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Bridges Riverpod state changes into GoRouter's `refreshListenable`, so the
/// router re-evaluates `redirect` on every auth change without being rebuilt.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
    // The crew lookup resolves after auth does, and it decides which app you
    // see — so the router has to re-evaluate when it lands.
    ref.listen(crewMemberProvider, (_, __) => notifyListeners());
  }
}

const _preAuth = {'/login', '/register'};

/// Where this auth state belongs. Returning [loc] unchanged means "stay put".
///
/// Takes primitives rather than an `AuthState` so it can be unit tested — a
/// Firebase `User` cannot be constructed outside the SDK.
@visibleForTesting
String destinationFor({
  required bool initialized,
  required bool loggedIn,
  required bool hasProfile,
  required bool isLoading,
  required bool hasCard,
  required String loc,
  // Crew take a different branch entirely: they have no wallet, no card to
  // link, and no passenger profile.
  bool roleResolved = true,
  bool isCrew = false,
}) {
  // Firebase has not yet reported its restored session.
  if (!initialized) return '/splash';

  if (!loggedIn) return _preAuth.contains(loc) ? loc : '/login';

  // Signed in, but we do not yet know whether this is a driver or a passenger.
  // Guessing would flash the wrong app.
  if (!roleResolved) return '/splash';

  if (isCrew) {
    // A driver never sees register or link-card; their record was seeded by the
    // operator. /login stays reachable so they can sign out.
    return loc == '/login' ? loc : '/crew';
  }

  // Signed in, profile still resolving. Someone mid-registration stays put:
  // bouncing them away rebuilds the form with empty fields while their submit
  // is still in flight.
  if (!hasProfile && isLoading) return loc == '/register' ? loc : '/splash';

  // Signed in with no profile. /login stays reachable so the user can sign out
  // and start over instead of being trapped on /register forever.
  if (!hasProfile) return loc == '/login' ? loc : '/register';

  if (!hasCard) return '/link-card';

  // Fully set up: nothing pre-auth or crew-only should still be on screen.
  if (_preAuth.contains(loc) ||
      loc == '/link-card' ||
      loc == '/splash' ||
      loc == '/crew') {
    return '/dashboard';
  }
  return loc;
}

String _destinationFor(
  AuthState auth,
  String loc, {
  required bool roleResolved,
  required bool isCrew,
}) =>
    destinationFor(
      initialized: auth.initialized,
      loggedIn: auth.firebaseUser != null,
      hasProfile: auth.appUser != null,
      isLoading: auth.isLoading,
      hasCard: auth.appUser?.cardUids.isNotEmpty ?? false,
      loc: loc,
      roleResolved: roleResolved,
      isCrew: isCrew,
    );

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Routes fade and lift rather than cutting. Falls back to an instant swap when
/// the OS asks for reduced motion.
CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: Motion.page,
    reverseTransitionDuration: Motion.fast,
    transitionsBuilder: (context, animation, secondary, child) {
      if (!Motion.enabled(context)) return child;

      final curved =
          CurvedAnimation(parent: animation, curve: Motion.enter);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Built exactly once. Constructing a GoRouter inside `build()` hands
/// MaterialApp.router a new config on every rebuild, which resets navigation to
/// `initialLocation` and silently undoes any `context.go(...)` that triggered
/// the rebuild.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final target = _destinationFor(
        ref.read(authProvider),
        loc,
        roleResolved: ref.read(roleResolvedProvider),
        isCrew: ref.read(isCrewProvider),
      );
      // Redirecting to the page you are already on is a loop, and GoRouter
      // throws on it — which renders as a blank screen. Collapse it here once
      // rather than guarding every branch below.
      return target == loc ? null : target;
    },
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Navigation error: ${state.error}'),
        ),
      ),
    ),
    routes: [
      // Splash must not animate: it is the first frame, and a fade-in there
      // just reads as a slow app.
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _page(state, const LoginScreen()),
      ),
      GoRoute(
        path: '/register',
        // A query parameter, not `extra`: on web `extra` round-trips through
        // the History API and comes back as an untyped map, so casting it to
        // Map<String, String> throws on reload or on a redirect.
        pageBuilder: (context, state) => _page(
          state,
          RegisterScreen(phoneNumber: state.uri.queryParameters['phone'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/link-card',
        pageBuilder: (context, state) => _page(state, const LinkCardScreen()),
      ),
      GoRoute(
        path: '/crew',
        pageBuilder: (context, state) => _page(state, const CrewShell()),
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (context, state) => _page(state, const DashboardScreen()),
      ),
      GoRoute(
        path: '/wallet/topup',
        pageBuilder: (context, state) => _page(state, const WalletScreen()),
      ),
      GoRoute(
        path: '/trips',
        pageBuilder: (context, state) => _page(state, const TripsScreen()),
      ),
      GoRoute(
        path: '/safety',
        pageBuilder: (context, state) => _page(state, const SafetyScreen()),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => _page(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/qr-ticket',
        pageBuilder: (context, state) => _page(state, const SettingsScreen()),
      ),
      GoRoute(
        path: '/kyc',
        pageBuilder: (context, state) => _page(state, const KycScreen()),
      ),
      GoRoute(
        path: '/fare-estimator',
        pageBuilder: (context, state) => _page(state, const TripsScreen()),
      ),
    ],
  );
});
