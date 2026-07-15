// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crew.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CrewMember _$CrewMemberFromJson(Map<String, dynamic> json) => _CrewMember(
      phone: json['phone'] as String,
      name: json['name'] as String,
      role: $enumDecode(_$CrewRoleEnumMap, json['role']),
      uid: json['uid'] as String?,
      licenseNo: json['licenseNo'] as String?,
      busId: json['busId'] as String?,
      shiftId: json['shiftId'] as String?,
    );

Map<String, dynamic> _$CrewMemberToJson(_CrewMember instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'name': instance.name,
      'role': _$CrewRoleEnumMap[instance.role]!,
      'uid': instance.uid,
      'licenseNo': instance.licenseNo,
      'busId': instance.busId,
      'shiftId': instance.shiftId,
    };

const _$CrewRoleEnumMap = {
  CrewRole.driver: 'driver',
  CrewRole.conductor: 'conductor',
};

_Shift _$ShiftFromJson(Map<String, dynamic> json) => _Shift(
      id: json['id'] as String,
      crewPhone: json['crewPhone'] as String,
      crewName: json['crewName'] as String,
      role: $enumDecode(_$CrewRoleEnumMap, json['role']),
      busId: json['busId'] as String,
      startedAt: const TimestampConverter().fromJson(json['startedAt']),
      endedAt: const NullableTimestampConverter().fromJson(json['endedAt']),
      tripsServed: (json['tripsServed'] as num?)?.toInt() ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$ShiftToJson(_Shift instance) => <String, dynamic>{
      'id': instance.id,
      'crewPhone': instance.crewPhone,
      'crewName': instance.crewName,
      'role': _$CrewRoleEnumMap[instance.role]!,
      'busId': instance.busId,
      'startedAt': const TimestampConverter().toJson(instance.startedAt),
      'endedAt': const NullableTimestampConverter().toJson(instance.endedAt),
      'tripsServed': instance.tripsServed,
      'revenue': instance.revenue,
    };

_Incident _$IncidentFromJson(Map<String, dynamic> json) => _Incident(
      id: json['id'] as String,
      crewPhone: json['crewPhone'] as String,
      crewName: json['crewName'] as String,
      role: $enumDecode(_$CrewRoleEnumMap, json['role']),
      busId: json['busId'] as String,
      kind: $enumDecode(_$IncidentKindEnumMap, json['kind']),
      note: json['note'] as String? ?? '',
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      timestamp: const TimestampConverter().fromJson(json['timestamp']),
      status: json['status'] as String? ?? 'open',
    );

Map<String, dynamic> _$IncidentToJson(_Incident instance) => <String, dynamic>{
      'id': instance.id,
      'crewPhone': instance.crewPhone,
      'crewName': instance.crewName,
      'role': _$CrewRoleEnumMap[instance.role]!,
      'busId': instance.busId,
      'kind': _$IncidentKindEnumMap[instance.kind]!,
      'note': instance.note,
      'lat': instance.lat,
      'lng': instance.lng,
      'timestamp': const TimestampConverter().toJson(instance.timestamp),
      'status': instance.status,
    };

const _$IncidentKindEnumMap = {
  IncidentKind.sos: 'sos',
  IncidentKind.breakdown: 'breakdown',
  IncidentKind.accident: 'accident',
  IncidentKind.harassment: 'harassment',
  IncidentKind.dispute: 'dispute',
};
