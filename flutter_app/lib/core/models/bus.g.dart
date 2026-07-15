// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bus.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Bus _$BusFromJson(Map<String, dynamic> json) => _Bus(
      id: json['id'] as String,
      routeId: json['routeId'] as String,
      validatorId: json['validatorId'] as String,
      location: BusLocation.fromJson(json['location'] as Map<String, dynamic>),
      status: $enumDecode(_$BusStatusEnumMap, json['status']),
      lastSeen: const NullableTimestampConverter().fromJson(json['lastSeen']),
    );

Map<String, dynamic> _$BusToJson(_Bus instance) => <String, dynamic>{
      'id': instance.id,
      'routeId': instance.routeId,
      'validatorId': instance.validatorId,
      'location': instance.location,
      'status': _$BusStatusEnumMap[instance.status]!,
      'lastSeen': const NullableTimestampConverter().toJson(instance.lastSeen),
    };

const _$BusStatusEnumMap = {
  BusStatus.active: 'active',
  BusStatus.inactive: 'inactive',
  BusStatus.maintenance: 'maintenance',
};

_BusLocation _$BusLocationFromJson(Map<String, dynamic> json) => _BusLocation(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      speed: (json['speed'] as num?)?.toDouble() ?? 0,
      bearing: (json['bearing'] as num?)?.toDouble() ?? 0,
      timestamp: const TimestampConverter().fromJson(json['timestamp']),
    );

Map<String, dynamic> _$BusLocationToJson(_BusLocation instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
      'speed': instance.speed,
      'bearing': instance.bearing,
      'timestamp': const TimestampConverter().toJson(instance.timestamp),
    };
