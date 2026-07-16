import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'kyc.freezed.dart';
part 'kyc.g.dart';

enum KycStatus {
  @JsonValue('unverified')
  unverified,
  @JsonValue('pending')
  pending,
  @JsonValue('verified')
  verified,
  @JsonValue('rejected')
  rejected,
}

extension KycStatusExt on KycStatus {
  String get labelEn => switch (this) {
        KycStatus.unverified => 'Not verified',
        KycStatus.pending => 'Under review',
        KycStatus.verified => 'Verified',
        KycStatus.rejected => 'Rejected',
      };

  String get labelNe => switch (this) {
        KycStatus.unverified => 'प्रमाणित छैन',
        KycStatus.pending => 'समीक्षामा',
        KycStatus.verified => 'प्रमाणित',
        KycStatus.rejected => 'अस्वीकृत',
      };

  bool get isVerified => this == KycStatus.verified;
}

/// The documents a Nepali passenger can present. Each has a different number
/// format, which is what the verifier actually checks.
enum IdDocumentType {
  @JsonValue('citizenship')
  citizenship,
  @JsonValue('national_id')
  nationalId,
  @JsonValue('license')
  license,
  @JsonValue('passport')
  passport,
  @JsonValue('student_id')
  studentId,
}

extension IdDocumentTypeExt on IdDocumentType {
  String get labelEn => switch (this) {
        IdDocumentType.citizenship => 'Citizenship Certificate',
        IdDocumentType.nationalId => 'National ID',
        IdDocumentType.license => 'Driving Licence',
        IdDocumentType.passport => 'Passport',
        IdDocumentType.studentId => 'Student ID Card',
      };

  String get labelNe => switch (this) {
        IdDocumentType.citizenship => 'नागरिकता',
        IdDocumentType.nationalId => 'राष्ट्रिय परिचयपत्र',
        IdDocumentType.license => 'सवारी चालक अनुमतिपत्र',
        IdDocumentType.passport => 'राहदानी',
        IdDocumentType.studentId => 'विद्यार्थी परिचयपत्र',
      };

  /// A hint shown under the number field, so the user knows the shape expected.
  String get numberHint => switch (this) {
        IdDocumentType.citizenship => 'e.g. 12-01-75-01234',
        IdDocumentType.nationalId => '11 digits',
        IdDocumentType.license => 'e.g. 03-06-00123456',
        IdDocumentType.passport => 'e.g. PA1234567',
        IdDocumentType.studentId => 'Your college ID number',
      };

  /// Student IDs prove enrolment, not legal identity, so we ask which college.
  bool get needsInstitution => this == IdDocumentType.studentId;
}

/// A submitted verification request, plus the automated engine's decision.
///
/// The document *photo* is intentionally not stored here — see KycVerifier.
@freezed
abstract class KycRecord with _$KycRecord {
  const factory KycRecord({
    required String uid,
    required String fullName,
    @NullableTimestampConverter() DateTime? dob,
    String? gender,
    String? occupation,
    // Address. Captured and stored, but — like the ID — not verified against a
    // registry in this build; that is a labelled production step.
    String? province,
    String? district,
    String? municipality,
    int? ward,
    String? tole,
    required IdDocumentType documentType,
    required String documentNumber,
    String? institution,
    required KycStatus status,
    @Default(<String>[]) List<String> reasons,
    @Default(0) double confidence,
    @Default(false) bool photoAttached,
    @TimestampConverter() required DateTime submittedAt,
    @NullableTimestampConverter() DateTime? decidedAt,
  }) = _KycRecord;

  factory KycRecord.fromJson(Map<String, dynamic> json) =>
      _$KycRecordFromJson(json);
}

/// Nepal's seven provinces, for the address step's dropdown.
const nepalProvinces = <String>[
  'Koshi',
  'Madhesh',
  'Bagmati',
  'Gandaki',
  'Lumbini',
  'Karnali',
  'Sudurpashchim',
];

const genderOptions = <String>['Male', 'Female', 'Other'];
