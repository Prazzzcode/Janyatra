import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/router/app_router.dart';

const _allRoutes = [
  '/splash',
  '/login',
  '/register',
  '/link-card',
  '/crew',
  '/dashboard',
  '/wallet/topup',
  '/trips',
  '/safety',
  '/settings',
];

/// Every combination of auth state the router can observe.
Iterable<Map<String, bool>> _allStates() sync* {
  for (final initialized in [false, true]) {
    for (final loggedIn in [false, true]) {
      for (final hasProfile in [false, true]) {
        for (final isLoading in [false, true]) {
          for (final hasCard in [false, true]) {
            for (final roleResolved in [false, true]) {
              for (final isCrew in [false, true]) {
                // A profile cannot exist without a signed-in user, a card
                // cannot exist without a profile, and the role cannot be known
                // to be crew before it has resolved.
                if (hasProfile && !loggedIn) continue;
                if (hasCard && !hasProfile) continue;
                if (isCrew && !roleResolved) continue;
                if (isCrew && !loggedIn) continue;
                yield {
                  'initialized': initialized,
                  'loggedIn': loggedIn,
                  'hasProfile': hasProfile,
                  'isLoading': isLoading,
                  'hasCard': hasCard,
                  'roleResolved': roleResolved,
                  'isCrew': isCrew,
                };
              }
            }
          }
        }
      }
    }
  }
}

String _dest(Map<String, bool> s, String loc) => destinationFor(
      initialized: s['initialized']!,
      loggedIn: s['loggedIn']!,
      hasProfile: s['hasProfile']!,
      isLoading: s['isLoading']!,
      hasCard: s['hasCard']!,
      loc: loc,
      roleResolved: s['roleResolved'] ?? true,
      isCrew: s['isCrew'] ?? false,
    );

void main() {
  group('router redirect', () {
    // A redirect that lands on the location it started from is a loop.
    // GoRouter throws on it, which renders as a blank grey screen.
    test('never redirects a location to a different location that redirects '
        'back, and always settles in one hop', () {
      for (final state in _allStates()) {
        for (final loc in _allRoutes) {
          final first = _dest(state, loc);
          final second = _dest(state, first);
          expect(
            second,
            first,
            reason: 'From $loc with $state: redirect settles at $first but '
                'that location itself redirects to $second (loop).',
          );
        }
      }
    });

    test('holds on splash until Firebase reports a session', () {
      for (final loc in _allRoutes) {
        expect(
          _dest({
            'initialized': false,
            'loggedIn': false,
            'hasProfile': false,
            'isLoading': false,
            'hasCard': false,
          }, loc),
          '/splash',
        );
      }
    });

    test('a signed-out user can reach login and register, nothing else', () {
      final signedOut = {
        'initialized': true,
        'loggedIn': false,
        'hasProfile': false,
        'isLoading': false,
        'hasCard': false,
      };
      expect(_dest(signedOut, '/login'), '/login');
      expect(_dest(signedOut, '/register'), '/register');
      expect(_dest(signedOut, '/dashboard'), '/login');
      expect(_dest(signedOut, '/settings'), '/login');
    });

    test('a signed-in user with no profile is not trapped on register', () {
      final noProfile = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': false,
        'isLoading': false,
        'hasCard': false,
      };
      expect(_dest(noProfile, '/dashboard'), '/register');
      // The escape hatch: signing out has to be reachable.
      expect(_dest(noProfile, '/login'), '/login');
    });

    test('stays on register while the submit is in flight', () {
      final submitting = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': false,
        'isLoading': true,
        'hasCard': false,
      };
      expect(_dest(submitting, '/register'), '/register');
      expect(_dest(submitting, '/dashboard'), '/splash');
      expect(_dest(submitting, '/splash'), '/splash');
    });

    test('a profile without a card goes to link-card', () {
      final noCard = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': true,
        'isLoading': false,
        'hasCard': false,
      };
      expect(_dest(noCard, '/dashboard'), '/link-card');
      expect(_dest(noCard, '/link-card'), '/link-card');
    });

    // Crew take a different branch entirely: no register, no card to link, no
    // passenger dashboard.
    test('a driver goes straight to the crew shell', () {
      final driver = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': false,
        'isLoading': false,
        'hasCard': false,
        'roleResolved': true,
        'isCrew': true,
      };
      expect(_dest(driver, '/splash'), '/crew');
      expect(_dest(driver, '/crew'), '/crew');
      // Never the passenger onboarding, even with no passenger profile.
      expect(_dest(driver, '/register'), '/crew');
      expect(_dest(driver, '/link-card'), '/crew');
      expect(_dest(driver, '/dashboard'), '/crew');
      // Sign-out must stay reachable.
      expect(_dest(driver, '/login'), '/login');
    });

    test('holds on splash until the role is known', () {
      // Signed in, but the crew lookup has not landed. Guessing here would
      // flash the wrong app at a driver.
      final unknownRole = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': true,
        'isLoading': false,
        'hasCard': true,
        'roleResolved': false,
        'isCrew': false,
      };
      for (final loc in _allRoutes) {
        expect(_dest(unknownRole, loc), '/splash');
      }
    });

    test('a passenger never lands in the crew shell', () {
      final passenger = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': true,
        'isLoading': false,
        'hasCard': true,
        'roleResolved': true,
        'isCrew': false,
      };
      expect(_dest(passenger, '/crew'), '/dashboard');
    });

    test('a fully set-up user lands on the dashboard and can browse', () {
      final ready = {
        'initialized': true,
        'loggedIn': true,
        'hasProfile': true,
        'isLoading': false,
        'hasCard': true,
      };
      expect(_dest(ready, '/splash'), '/dashboard');
      expect(_dest(ready, '/login'), '/dashboard');
      expect(_dest(ready, '/link-card'), '/dashboard');
      expect(_dest(ready, '/settings'), '/settings');
      expect(_dest(ready, '/trips'), '/trips');
    });
  });
}
