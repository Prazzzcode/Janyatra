import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'crew.freezed.dart';
part 'crew.g.dart';

/// Crew are keyed by phone number, not by Firebase uid: an operator registers a
/// driver long before that driver ever opens the app, so the phone number is
/// the only identifier that exists at seeding time. The uid is filled in on
/// first login.
@freezed
abstract class CrewMember with _$CrewMember {
  const factory CrewMember({
    required String phone,
    required String name,
    required CrewRole role,
    String? uid,
    String? licenseNo,

    /// The bus this crew member is currently signed on to. Null when off shift.
    String? busId,
    String? shiftId,
  }) = _CrewMember;

  factory CrewMember.fromJson(Map<String, dynamic> json) =>
      _$CrewMemberFromJson(json);
}

enum CrewRole {
  @JsonValue('driver')
  driver,
  @JsonValue('conductor')
  conductor,
}

extension CrewRoleExt on CrewRole {
  String get labelEn => switch (this) {
        CrewRole.driver => 'Driver',
        CrewRole.conductor => 'Conductor',
      };

  String get labelNe => switch (this) {
        CrewRole.driver => 'चालक',
        CrewRole.conductor => 'सहचालक',
      };
}

@freezed
abstract class Shift with _$Shift {
  const factory Shift({
    required String id,
    required String crewPhone,
    required String crewName,
    required CrewRole role,
    required String busId,
    @TimestampConverter() required DateTime startedAt,
    @NullableTimestampConverter() DateTime? endedAt,
    @Default(0) int tripsServed,
    @Default(0) double revenue,
  }) = _Shift;

  factory Shift.fromJson(Map<String, dynamic> json) => _$ShiftFromJson(json);

  const Shift._();

  bool get isOpen => endedAt == null;
}

/// How full the bus is. Reported by the conductor, consumed by passengers
/// deciding whether to wait for the next one.
enum Occupancy {
  @JsonValue('empty')
  empty,
  @JsonValue('seats')
  seats,
  @JsonValue('standing')
  standing,
  @JsonValue('full')
  full,
}

extension OccupancyExt on Occupancy {
  String get labelEn => switch (this) {
        Occupancy.empty => 'Empty',
        Occupancy.seats => 'Seats free',
        Occupancy.standing => 'Standing only',
        Occupancy.full => 'Full',
      };

  String get labelNe => switch (this) {
        Occupancy.empty => 'खाली',
        Occupancy.seats => 'सिट खाली',
        Occupancy.standing => 'उभिने ठाउँ',
        Occupancy.full => 'भरिएको',
      };
}

/// A crew-reported problem: breakdown, accident, harassment, or a passenger
/// dispute. Lands on the operator dashboard beside passenger SOS.
@freezed
abstract class Incident with _$Incident {
  const factory Incident({
    required String id,
    required String crewPhone,
    required String crewName,
    required CrewRole role,
    required String busId,
    required IncidentKind kind,
    @Default('') String note,
    double? lat,
    double? lng,
    @TimestampConverter() required DateTime timestamp,
    @Default('open') String status,
  }) = _Incident;

  factory Incident.fromJson(Map<String, dynamic> json) =>
      _$IncidentFromJson(json);
}

enum IncidentKind {
  @JsonValue('sos')
  sos,
  @JsonValue('breakdown')
  breakdown,
  @JsonValue('accident')
  accident,
  @JsonValue('harassment')
  harassment,
  @JsonValue('dispute')
  dispute,
}

extension IncidentKindExt on IncidentKind {
  String get labelEn => switch (this) {
        IncidentKind.sos => 'Emergency SOS',
        IncidentKind.breakdown => 'Breakdown',
        IncidentKind.accident => 'Accident',
        IncidentKind.harassment => 'Harassment',
        IncidentKind.dispute => 'Fare dispute',
      };

  String get labelNe => switch (this) {
        IncidentKind.sos => 'आपतकालीन',
        IncidentKind.breakdown => 'बिग्रियो',
        IncidentKind.accident => 'दुर्घटना',
        IncidentKind.harassment => 'दुर्व्यवहार',
        IncidentKind.dispute => 'भाडा विवाद',
      };
}
