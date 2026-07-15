import 'package:freezed_annotation/freezed_annotation.dart';

part 'route.freezed.dart';
part 'route.g.dart';

/// Named `TransitRoute` rather than `Route` to avoid colliding with Flutter's
/// `Route` from `package:flutter/material.dart`.
@freezed
abstract class TransitRoute with _$TransitRoute {
  const factory TransitRoute({
    required String id,
    required String name,
    required String nameNe,
    @Default(<String>[]) List<String> stopIds,
    required double baseFare,
    required double perKmRate,
    required String color,
  }) = _TransitRoute;

  factory TransitRoute.fromJson(Map<String, dynamic> json) =>
      _$TransitRouteFromJson(json);
}
