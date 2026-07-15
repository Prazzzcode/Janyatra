// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitRoute _$TransitRouteFromJson(Map<String, dynamic> json) =>
    _TransitRoute(
      id: json['id'] as String,
      name: json['name'] as String,
      nameNe: json['nameNe'] as String,
      stopIds: (json['stopIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      baseFare: (json['baseFare'] as num).toDouble(),
      perKmRate: (json['perKmRate'] as num).toDouble(),
      color: json['color'] as String,
    );

Map<String, dynamic> _$TransitRouteToJson(_TransitRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'nameNe': instance.nameNe,
      'stopIds': instance.stopIds,
      'baseFare': instance.baseFare,
      'perKmRate': instance.perKmRate,
      'color': instance.color,
    };
