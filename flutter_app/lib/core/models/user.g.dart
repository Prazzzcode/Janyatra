// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
      uid: json['uid'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      type: $enumDecode(_$UserTypeEnumMap, json['type']),
      balance: (json['balance'] as num).toDouble(),
      cardUids: (json['cardUids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      settings: UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
      outstandingCredit: (json['outstandingCredit'] as num?)?.toDouble() ?? 0,
      creditDueAt:
          const NullableTimestampConverter().fromJson(json['creditDueAt']),
      suspended: json['suspended'] as bool? ?? false,
      kycStatus: json['kycStatus'] as String? ?? 'unverified',
    );

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'phone': instance.phone,
      'type': _$UserTypeEnumMap[instance.type]!,
      'balance': instance.balance,
      'cardUids': instance.cardUids,
      'settings': instance.settings,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'outstandingCredit': instance.outstandingCredit,
      'creditDueAt':
          const NullableTimestampConverter().toJson(instance.creditDueAt),
      'suspended': instance.suspended,
      'kycStatus': instance.kycStatus,
    };

const _$UserTypeEnumMap = {
  UserType.student: 'student',
  UserType.regular: 'regular',
  UserType.senior: 'senior',
  UserType.tourist: 'tourist',
};

_UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) =>
    _UserSettings(
      language: json['language'] as String? ?? 'ne',
      darkMode: json['darkMode'] as bool? ?? false,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      sosEnabled: json['sosEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$UserSettingsToJson(_UserSettings instance) =>
    <String, dynamic>{
      'language': instance.language,
      'darkMode': instance.darkMode,
      'notificationsEnabled': instance.notificationsEnabled,
      'sosEnabled': instance.sosEnabled,
    };
