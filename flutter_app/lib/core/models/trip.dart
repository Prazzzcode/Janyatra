import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'trip.freezed.dart';
part 'trip.g.dart';

@freezed
abstract class Trip with _$Trip {
  const factory Trip({
    required String id,
    required String userId,
    required String cardUid,
    required String busId,
    required TapEvent tapIn,
    TapEvent? tapOut,
    double? distanceKm,
    double? fare,
    required TripStatus status,
    @TimestampConverter() required DateTime createdAt,
    @NullableTimestampConverter() DateTime? completedAt,

    /// The passenger never tapped out; the exit stop was inferred from the
    /// bus's GPS trail, so the fare is a best estimate rather than a measurement.
    @Default(false) bool exitEstimated,

    /// Paid with emergency credit because the balance could not cover the fare.
    @Default(0) double creditUsed,

    /// Anti-fraud findings, e.g. 'missing_tap_out', 'rapid_retap',
    /// 'card_shared'. Empty on a clean trip.
    @Default(<String>[]) List<String> flags,
  }) = _Trip;

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);
}

@freezed
abstract class TapEvent with _$TapEvent {
  const factory TapEvent({
    required String stopId,
    required String stopName,
    required String stopNameNe,
    required double lat,
    required double lng,
    @TimestampConverter() required DateTime timestamp,
  }) = _TapEvent;

  factory TapEvent.fromJson(Map<String, dynamic> json) => _$TapEventFromJson(json);
}

enum TripStatus {
  @JsonValue('active')
  active,
  @JsonValue('completed')
  completed,
  @JsonValue('incomplete')
  incomplete,
  @JsonValue('flagged')
  flagged,
}
