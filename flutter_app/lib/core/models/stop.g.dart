// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Stop _$StopFromJson(Map<String, dynamic> json) => _Stop(
      id: json['id'] as String,
      name: json['name'] as String,
      nameNe: json['nameNe'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      zone: json['zone'] as String,
      routeIds: (json['routeIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );

Map<String, dynamic> _$StopToJson(_Stop instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameNe': instance.nameNe,
      'lat': instance.lat,
      'lng': instance.lng,
      'zone': instance.zone,
      'routeIds': instance.routeIds,
    };
