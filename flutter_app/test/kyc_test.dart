import 'package:flutter_test/flutter_test.dart';
import 'package:janyatra/core/models/kyc.dart';
import 'package:janyatra/core/models/user.dart';
import 'package:janyatra/core/services/kyc_verifier.dart';

const _verifier = KycVerifier();

KycSubmission _sub({
  String name = 'Aditya Sharma',
  DateTime? dob,
  IdDocumentType type = IdDocumentType.nationalId,
  String number = '12345678901', // 11 digits
  String? institution,
  UserType claimed = UserType.regular,
  bool photo = true,
}) =>
    KycSubmission(
      fullName: name,
      dob: dob ?? DateTime(1995, 5, 20),
      documentType: type,
      documentNumber: number,
      claimedType: claimed,
      institution: institution,
      photoAttached: photo,
      gender: 'Male',
      province: 'Bagmati',
      district: 'Kathmandu',
      municipality: 'Kathmandu Metropolitan City',
      ward: 10,
    );

void main() {
  group('KycVerifier — document formats', () {
    test('accepts an 11-digit National ID', () {
      final d = _verifier.verify(_sub(number: '12345678901'));
      expect(d.status, KycStatus.verified);
    });

    test('rejects a National ID that is not 11 digits', () {
      final d = _verifier.verify(_sub(number: '12345'));
      expect(d.status, KycStatus.rejected);
      expect(d.reasons.any((r) => r.contains('format looks wrong')), isTrue);
    });

    test('accepts a passport shaped letter+digits', () {
      final d = _verifier.verify(
        _sub(type: IdDocumentType.passport, number: 'PA1234567'),
      );
      expect(d.status, KycStatus.verified);
    });

    test('accepts a grouped citizenship number', () {
      final d = _verifier.verify(
        _sub(type: IdDocumentType.citizenship, number: '12-01-75-01234'),
      );
      expect(d.status, KycStatus.verified);
    });
  });

  group('KycVerifier — date of birth', () {
    test('rejects a future date of birth', () {
      final d = _verifier.verify(
        _sub(dob: DateTime.now().add(const Duration(days: 365))),
      );
      expect(d.status, KycStatus.rejected);
      expect(d.reasons.any((r) => r.contains('future')), isTrue);
    });

    test('rejects an implausible age', () {
      final d = _verifier.verify(_sub(dob: DateTime(1850)));
      expect(d.status, KycStatus.rejected);
    });
  });

  group('KycVerifier — concession consistency (the fraud check)', () {
    // The point of KYC in this product: your ID has to match the discount you
    // claimed.
    test('rejects a "senior" who is not old enough', () {
      final d = _verifier.verify(_sub(
        claimed: UserType.senior,
        dob: DateTime(1998, 1, 1), // ~27
      ));
      expect(d.status, KycStatus.rejected);
      expect(d.reasons.any((r) => r.contains('under')), isTrue);
    });

    test('verifies a genuine senior', () {
      final d = _verifier.verify(_sub(
        claimed: UserType.senior,
        dob: DateTime(1955, 1, 1), // ~70
      ));
      expect(d.status, KycStatus.verified);
      expect(d.reasons.any((r) => r.contains('senior')), isTrue);
    });

    test('sends a student with the wrong document to manual review', () {
      final d = _verifier.verify(_sub(
        claimed: UserType.student,
        type: IdDocumentType.citizenship,
        number: '12-01-05-01234',
        dob: DateTime(2004, 3, 1),
      ));
      expect(d.status, KycStatus.pending);
      expect(d.reasons.any((r) => r.contains('student ID')), isTrue);
    });

    test('verifies a student with a student ID and institution', () {
      final d = _verifier.verify(_sub(
        claimed: UserType.student,
        type: IdDocumentType.studentId,
        number: 'EEC-2078-0142',
        institution: 'Everest Engineering College',
        dob: DateTime(2004, 3, 1),
      ));
      expect(d.status, KycStatus.verified);
    });
  });

  group('KycVerifier — address', () {
    test('an incomplete address drops a clean submission to review', () {
      final s = KycSubmission(
        fullName: 'Aditya Sharma',
        dob: DateTime(1995, 5, 20),
        documentType: IdDocumentType.nationalId,
        documentNumber: '12345678901',
        claimedType: UserType.regular,
        photoAttached: true,
        province: 'Bagmati',
        // district / municipality / ward missing
      );
      final d = _verifier.verify(s);
      expect(s.hasAddress, isFalse);
      expect(d.status, KycStatus.pending);
      expect(d.reasons.any((r) => r.contains('Address incomplete')), isTrue);
    });

    test('a complete address is noted and clears', () {
      final d = _verifier.verify(_sub());
      expect(d.status, KycStatus.verified);
      expect(d.reasons.any((r) => r.contains('Address on file')), isTrue);
    });
  });

  group('KycVerifier — photo and review', () {
    test('no photo drops a clean submission to manual review', () {
      final d = _verifier.verify(_sub(photo: false));
      expect(d.status, KycStatus.pending);
      expect(d.reasons.any((r) => r.contains('manual review')), isTrue);
    });

    test('a hard failure beats a missing photo — rejected, not pending', () {
      final d = _verifier.verify(_sub(number: 'bad', photo: false));
      expect(d.status, KycStatus.rejected);
    });
  });

  group('KYC gating on AppUser', () {
    AppUser user(String status, double balance) => AppUser(
          uid: 'u1',
          name: 'A',
          phone: '9800000000',
          type: UserType.regular,
          balance: balance,
          settings: const UserSettings(),
          createdAt: DateTime(2026, 1, 1),
          kycStatus: status,
        );

    test('unverified users cannot use credit and have a low cap', () {
      final u = user('unverified', 0);
      expect(u.isVerified, isFalse);
      expect(u.canUseCredit, isFalse);
      expect(u.balanceCap, KycLimits.unverifiedBalanceCap);
    });

    test('verified users get credit and the full cap', () {
      final u = user('verified', 0);
      expect(u.isVerified, isTrue);
      expect(u.canUseCredit, isTrue);
      expect(u.balanceCap, KycLimits.verifiedBalanceCap);
    });

    test('pending is not verified', () {
      expect(user('pending', 0).canUseCredit, isFalse);
    });
  });
}
