import 'package:freezed_annotation/freezed_annotation.dart';

part 'stop.freezed.dart';
part 'stop.g.dart';

@freezed
abstract class Stop with _$Stop {
  const factory Stop({
    required String id,
    required String name,
    required String nameNe,
    required double lat,
    required double lng,
    required String zone,
    @Default(<String>[]) List<String> routeIds,
  }) = _Stop;

  factory Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);
}
