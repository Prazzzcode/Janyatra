import '../models/kyc.dart';
import '../models/user.dart';

class KycSubmission {
  final String fullName;
  final DateTime? dob;
  final String? gender;
  final String? occupation;
  final String? province;
  final String? district;
  final String? municipality;
  final int? ward;
  final String? tole;
  final IdDocumentType documentType;
  final String documentNumber;
  final String? institution;
  final bool photoAttached;

  /// The concession the passenger registered as, so the engine can catch a
  /// "senior" who is 25 or a "student" with no student ID.
  final UserType claimedType;

  const KycSubmission({
    required this.fullName,
    required this.dob,
    required this.documentType,
    required this.documentNumber,
    required this.claimedType,
    this.gender,
    this.occupation,
    this.province,
    this.district,
    this.municipality,
    this.ward,
    this.tole,
    this.institution,
    this.photoAttached = false,
  });

  bool get hasAddress =>
      (province ?? '').isNotEmpty &&
      (district ?? '').trim().isNotEmpty &&
      (municipality ?? '').trim().isNotEmpty &&
      ward != null;
}

class KycDecision {
  final KycStatus status;

  /// Plain-language findings — both the checks that passed and the ones that
  /// failed — so the user sees *why*, not just a verdict.
  final List<String> reasons;
  final double confidence;

  const KycDecision({
    required this.status,
    required this.reasons,
    required this.confidence,
  });
}

/// Automated identity verification.
///
/// What this genuinely does, on-device and deterministically: validates the
/// document number against the real format for its type, checks the date of
/// birth is a plausible past date, and cross-checks the claimed age concession
/// against that date. It reaches a decision by itself — verified, needs review,
/// or rejected — with the reasons it used.
///
/// What it does NOT do, and what the UI must never pretend it does: read the
/// document photo (OCR needs a mobile ML model absent on web) or confirm the ID
/// against a government registry (no public API). In production those two steps
/// slot in ahead of this engine; here the photo is captured for confirmation
/// only and never uploaded, because demo-grade database rules are no place for
/// real identity documents.
class KycVerifier {
  const KycVerifier();

  static const int seniorAge = 60; // Nepal senior-citizen threshold
  static const int minAge = 5;
  static const int maxAge = 120;

  KycDecision verify(KycSubmission s) {
    final reasons = <String>[];
    var hardFail = false;
    var softFail = false;

    // -- Name -----------------------------------------------------------
    if (s.fullName.trim().length < 3) {
      reasons.add('✗ Full name is missing or too short');
      hardFail = true;
    } else {
      reasons.add('✓ Name present');
    }

    // -- Document number format ----------------------------------------
    final numberOk = _numberValid(s.documentType, s.documentNumber);
    if (numberOk) {
      reasons.add('✓ ${s.documentType.labelEn} number format is valid');
    } else {
      reasons.add('✗ ${s.documentType.labelEn} number format looks wrong');
      hardFail = true;
    }

    // -- Date of birth --------------------------------------------------
    final dob = s.dob;
    int? age;
    if (dob == null) {
      reasons.add('✗ Date of birth not provided');
      hardFail = true;
    } else {
      age = _age(dob);
      if (dob.isAfter(DateTime.now())) {
        reasons.add('✗ Date of birth is in the future');
        hardFail = true;
      } else if (age < minAge || age > maxAge) {
        reasons.add('✗ Age ($age) is out of a plausible range');
        hardFail = true;
      } else {
        reasons.add('✓ Date of birth is valid (age $age)');
      }
    }

    // -- Concession consistency ----------------------------------------
    // The one check that stops fare fraud: your ID has to match the discount
    // you registered for.
    if (age != null && !hardFail) {
      switch (s.claimedType) {
        case UserType.senior:
          if (age >= seniorAge) {
            reasons.add('✓ Age confirms senior-citizen concession');
          } else {
            reasons.add(
                '✗ Registered as senior, but age $age is under $seniorAge');
            hardFail = true;
          }
        case UserType.student:
          if (s.documentType != IdDocumentType.studentId) {
            reasons.add('⚠ Student concession needs a student ID document');
            softFail = true;
          } else if ((s.institution ?? '').trim().length < 2) {
            reasons.add('⚠ Student ID needs the institution name');
            softFail = true;
          } else {
            reasons.add('✓ Student ID and institution provided');
          }
        case UserType.regular:
        case UserType.tourist:
          break;
      }
    }

    // -- Address --------------------------------------------------------
    // Completeness only. We store the address but do not claim to have
    // verified it — no registry cross-check exists here.
    if (s.hasAddress) {
      reasons.add('✓ Address on file (${s.district})');
    } else {
      reasons.add('⚠ Address incomplete — manual review recommended');
      softFail = true;
    }

    // -- Photo ----------------------------------------------------------
    if (s.photoAttached) {
      reasons.add('✓ Document photo attached (OCR & registry check in prod)');
    } else {
      reasons.add('⚠ No document photo — manual review recommended');
      softFail = true;
    }

    // -- Decision -------------------------------------------------------
    final passes = reasons.where((r) => r.startsWith('✓')).length;
    final confidence = passes / reasons.length;

    final KycStatus status;
    if (hardFail) {
      status = KycStatus.rejected;
    } else if (softFail) {
      // Nothing disqualifying, but something a human should glance at.
      status = KycStatus.pending;
    } else {
      status = KycStatus.verified;
    }

    return KycDecision(status: status, reasons: reasons, confidence: confidence);
  }

  static int _age(DateTime dob) {
    final now = DateTime.now();
    var age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }

  /// Real format rules per document. Deliberately permissive where Nepal has no
  /// single national format (citizenship is district-issued), strict where it
  /// does (National ID is 11 digits).
  static bool _numberValid(IdDocumentType type, String raw) {
    final v = raw.trim();
    if (v.isEmpty) return false;
    final digits = v.replaceAll(RegExp(r'\D'), '');

    return switch (type) {
      // 11-digit national identification number.
      IdDocumentType.nationalId => digits.length == 11,
      // District-issued; grouped digits, commonly 9–15 total.
      IdDocumentType.citizenship =>
        RegExp(r'^[0-9]{1,2}-?[0-9]{1,2}-?[0-9]{1,2}-?[0-9]{3,6}$')
                .hasMatch(v) ||
            (digits.length >= 6 && digits.length <= 15),
      // Licence: grouped digits, ~12–14.
      IdDocumentType.license => digits.length >= 8 && digits.length <= 15,
      // One or two letters then 6–8 digits.
      IdDocumentType.passport =>
        RegExp(r'^[A-Za-z]{1,2}[0-9]{6,8}$').hasMatch(v),
      // Institutional, no national format — just needs to be substantial.
      IdDocumentType.studentId => v.length >= 3,
    };
  }
}
