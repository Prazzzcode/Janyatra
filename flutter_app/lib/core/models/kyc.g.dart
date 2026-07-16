// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kyc.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_KycRecord _$KycRecordFromJson(Map<String, dynamic> json) => _KycRecord(
      uid: json['uid'] as String,
      fullName: json['fullName'] as String,
      dob: const NullableTimestampConverter().fromJson(json['dob']),
      gender: json['gender'] as String?,
      occupation: json['occupation'] as String?,
      province: json['province'] as String?,
      district: json['district'] as String?,
      municipality: json['municipality'] as String?,
      ward: (json['ward'] as num?)?.toInt(),
      tole: json['tole'] as String?,
      documentType: $enumDecode(_$IdDocumentTypeEnumMap, json['documentType']),
      documentNumber: json['documentNumber'] as String,
      institution: json['institution'] as String?,
      status: $enumDecode(_$KycStatusEnumMap, json['status']),
      reasons: (json['reasons'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      photoAttached: json['photoAttached'] as bool? ?? false,
      submittedAt: const TimestampConverter().fromJson(json['submittedAt']),
      decidedAt: const NullableTimestampConverter().fromJson(json['decidedAt']),
    );

Map<String, dynamic> _$KycRecordToJson(_KycRecord instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'fullName': instance.fullName,
      'dob': const NullableTimestampConverter().toJson(instance.dob),
      'gender': instance.gender,
      'occupation': instance.occupation,
      'province': instance.province,
      'district': instance.district,
      'municipality': instance.municipality,
      'ward': instance.ward,
      'tole': instance.tole,
      'documentType': _$IdDocumentTypeEnumMap[instance.documentType]!,
      'documentNumber': instance.documentNumber,
      'institution': instance.institution,
      'status': _$KycStatusEnumMap[instance.status]!,
      'reasons': instance.reasons,
      'confidence': instance.confidence,
      'photoAttached': instance.photoAttached,
      'submittedAt': const TimestampConverter().toJson(instance.submittedAt),
      'decidedAt':
          const NullableTimestampConverter().toJson(instance.decidedAt),
    };

const _$IdDocumentTypeEnumMap = {
  IdDocumentType.citizenship: 'citizenship',
  IdDocumentType.nationalId: 'national_id',
  IdDocumentType.license: 'license',
  IdDocumentType.passport: 'passport',
  IdDocumentType.studentId: 'student_id',
};

const _$KycStatusEnumMap = {
  KycStatus.unverified: 'unverified',
  KycStatus.pending: 'pending',
  KycStatus.verified: 'verified',
  KycStatus.rejected: 'rejected',
};
