import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'bus.freezed.dart';
part 'bus.g.dart';

@freezed
abstract class Bus with _$Bus {
  const factory Bus({
    required String id,
    required String routeId,
    required String validatorId,
    required BusLocation location,
    required BusStatus status,
    // The validator only writes `lastSeen` on heartbeat, so a bus that has
    // published GPS but not yet heartbeated has no value here.
    @NullableTimestampConverter() DateTime? lastSeen,
  }) = _Bus;

  factory Bus.fromJson(Map<String, dynamic> json) => _$BusFromJson(json);
}

@freezed
abstract class BusLocation with _$BusLocation {
  const factory BusLocation({
    required double lat,
    required double lng,
    @Default(0) double speed,
    @Default(0) double bearing,
    @TimestampConverter() required DateTime timestamp,
  }) = _BusLocation;

  factory BusLocation.fromJson(Map<String, dynamic> json) =>
      _$BusLocationFromJson(json);
}

enum BusStatus {
  @JsonValue('active')
  active,
  @JsonValue('inactive')
  inactive,
  @JsonValue('maintenance')
  maintenance,
}
