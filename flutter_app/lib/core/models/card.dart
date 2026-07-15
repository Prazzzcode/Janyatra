import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';
import 'user.dart';

part 'card.freezed.dart';
part 'card.g.dart';

/// Named `TransitCard` rather than `Card` to avoid colliding with the Material
/// `Card` widget in every screen that imports both.
@freezed
abstract class TransitCard with _$TransitCard {
  const factory TransitCard({
    required String uid,
    required String ownerUid,
    required CardStatus status,
    required UserType type,
    @TimestampConverter() required DateTime linkedAt,
  }) = _TransitCard;

  factory TransitCard.fromJson(Map<String, dynamic> json) =>
      _$TransitCardFromJson(json);
}

enum CardStatus {
  @JsonValue('active')
  active,
  @JsonValue('blocked')
  blocked,
  @JsonValue('lost')
  lost,
}
