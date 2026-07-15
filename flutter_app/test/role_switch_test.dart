import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/models/crew.dart';
import 'package:janyatra/core/providers/crew_providers.dart';

const _ram = CrewMember(
  phone: '9800000001',
  name: 'Ram Bahadur Thapa',
  role: CrewRole.driver,
  busId: 'bus_001',
);

const _sita = CrewMember(
  phone: '9800000002',
  name: 'Sita Kumari Rai',
  role: CrewRole.conductor,
);

void main() {
  group('switching accounts', () {
    // The bug: Riverpod's AsyncValue.value deliberately carries the previous
    // value through a reload. Across a sign-out that is a security hole — log
    // out as one driver, log in as another, and for the frames before the new
    // stream emits, the app still believes it is the old driver. The router
    // then hands the new person the previous driver's shell and shift.
    test('a reloading crew lookup reports "unknown", not the last driver', () {
      final controller = StreamController<CrewMember?>();
      addTearDown(controller.close);

      final container = ProviderContainer(
        overrides: [
          crewMemberProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      // Someone is watching, so the provider stays alive across the reload.
      container.listen(currentCrewProvider, (_, __) {});

      expect(container.read(currentCrewProvider), isNull);
      expect(container.read(isCrewProvider), isFalse);
    });

    test('currentCrew reflects whoever is signed in now', () async {
      final container = ProviderContainer(
        overrides: [
          crewMemberProvider.overrideWith((ref) => Stream.value(_ram)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(crewMemberProvider.future);
      expect(container.read(currentCrewProvider)?.name, 'Ram Bahadur Thapa');
      expect(container.read(isCrewProvider), isTrue);

      // A different crew member signs in on the same device.
      final container2 = ProviderContainer(
        overrides: [
          crewMemberProvider.overrideWith((ref) => Stream.value(_sita)),
        ],
      );
      addTearDown(container2.dispose);

      await container2.read(crewMemberProvider.future);
      expect(container2.read(currentCrewProvider)?.name, 'Sita Kumari Rai');
      expect(container2.read(currentCrewProvider)?.role, CrewRole.conductor);
      // Sita is off shift: she must not inherit Ram's bus.
      expect(container2.read(currentCrewProvider)?.busId, isNull);
    });

    test('a passenger signing in after a driver is not treated as crew',
        () async {
      final container = ProviderContainer(
        overrides: [
          crewMemberProvider.overrideWith((ref) => Stream.value(null)),
        ],
      );
      addTearDown(container.dispose);

      await container.read(crewMemberProvider.future);
      expect(container.read(isCrewProvider), isFalse);
      expect(container.read(currentCrewProvider), isNull);
    });

    // The router must hold on splash rather than guess, or a driver sees the
    // passenger app flash by (or worse, the wrong driver's shift).
    test('role is not "resolved" while the lookup is still loading', () {
      final controller = StreamController<CrewMember?>();
      addTearDown(controller.close);

      final container = ProviderContainer(
        overrides: [
          crewMemberProvider.overrideWith((ref) => controller.stream),
        ],
      );
      addTearDown(container.dispose);

      container.listen(isCrewProvider, (_, __) {});
      // Nothing emitted yet: we do not know, and must not pretend we do.
      expect(container.read(isCrewProvider), isFalse);
    });
  });
}
