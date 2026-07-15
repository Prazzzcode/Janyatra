// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Trip _$TripFromJson(Map<String, dynamic> json) => _Trip(
      id: json['id'] as String,
      userId: json['userId'] as String,
      cardUid: json['cardUid'] as String,
      busId: json['busId'] as String,
      tapIn: TapEvent.fromJson(json['tapIn'] as Map<String, dynamic>),
      tapOut: json['tapOut'] == null
          ? null
          : TapEvent.fromJson(json['tapOut'] as Map<String, dynamic>),
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      fare: (json['fare'] as num?)?.toDouble(),
      status: $enumDecode(_$TripStatusEnumMap, json['status']),
      createdAt: const TimestampConverter().fromJson(json['createdAt']),
      completedAt:
          const NullableTimestampConverter().fromJson(json['completedAt']),
      exitEstimated: json['exitEstimated'] as bool? ?? false,
      creditUsed: (json['creditUsed'] as num?)?.toDouble() ?? 0,
      flags:
          (json['flags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const <String>[],
    );

Map<String, dynamic> _$TripToJson(_Trip instance) => <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'cardUid': instance.cardUid,
      'busId': instance.busId,
      'tapIn': instance.tapIn,
      'tapOut': instance.tapOut,
      'distanceKm': instance.distanceKm,
      'fare': instance.fare,
      'status': _$TripStatusEnumMap[instance.status]!,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'completedAt':
          const NullableTimestampConverter().toJson(instance.completedAt),
      'exitEstimated': instance.exitEstimated,
      'creditUsed': instance.creditUsed,
      'flags': instance.flags,
    };

const _$TripStatusEnumMap = {
  TripStatus.active: 'active',
  TripStatus.completed: 'completed',
  TripStatus.incomplete: 'incomplete',
  TripStatus.flagged: 'flagged',
};

_TapEvent _$TapEventFromJson(Map<String, dynamic> json) => _TapEvent(
      stopId: json['stopId'] as String,
      stopName: json['stopName'] as String,
      stopNameNe: json['stopNameNe'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      timestamp: const TimestampConverter().fromJson(json['timestamp']),
    );

Map<String, dynamic> _$TapEventToJson(_TapEvent instance) => <String, dynamic>{
      'stopId': instance.stopId,
      'stopName': instance.stopName,
      'stopNameNe': instance.stopNameNe,
      'lat': instance.lat,
      'lng': instance.lng,
      'timestamp': const TimestampConverter().toJson(instance.timestamp),
    };
