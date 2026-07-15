import 'package:freezed_annotation/freezed_annotation.dart';

/// Firebase Realtime Database stores `ServerValue.timestamp` as epoch
/// milliseconds, but json_serializable's default DateTime handling expects an
/// ISO-8601 string. This accepts either and always writes back milliseconds so
/// the ESP32 firmware, the Python validator and the app agree on one encoding.
class TimestampConverter implements JsonConverter<DateTime, Object?> {
  const TimestampConverter();

  @override
  DateTime fromJson(Object? json) {
    if (json is int) return DateTime.fromMillisecondsSinceEpoch(json);
    if (json is double) return DateTime.fromMillisecondsSinceEpoch(json.toInt());
    if (json is String) {
      final asInt = int.tryParse(json);
      if (asInt != null) return DateTime.fromMillisecondsSinceEpoch(asInt);
      return DateTime.parse(json);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Object toJson(DateTime date) => date.millisecondsSinceEpoch;
}

/// Same as [TimestampConverter] for fields that may legitimately be absent
/// (e.g. a trip that has not been tapped out yet).
class NullableTimestampConverter implements JsonConverter<DateTime?, Object?> {
  const NullableTimestampConverter();

  @override
  DateTime? fromJson(Object? json) =>
      json == null ? null : const TimestampConverter().fromJson(json);

  @override
  Object? toJson(DateTime? date) => date?.millisecondsSinceEpoch;
}
