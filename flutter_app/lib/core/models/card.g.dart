// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransitCard _$TransitCardFromJson(Map<String, dynamic> json) => _TransitCard(
      uid: json['uid'] as String,
      ownerUid: json['ownerUid'] as String,
      status: $enumDecode(_$CardStatusEnumMap, json['status']),
      type: $enumDecode(_$UserTypeEnumMap, json['type']),
      linkedAt: const TimestampConverter().fromJson(json['linkedAt']),
    );

Map<String, dynamic> _$TransitCardToJson(_TransitCard instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'ownerUid': instance.ownerUid,
      'status': _$CardStatusEnumMap[instance.status]!,
      'type': _$UserTypeEnumMap[instance.type]!,
      'linkedAt': const TimestampConverter().toJson(instance.linkedAt),
    };

const _$CardStatusEnumMap = {
  CardStatus.active: 'active',
  CardStatus.blocked: 'blocked',
  CardStatus.lost: 'lost',
};

const _$UserTypeEnumMap = {
  UserType.student: 'student',
  UserType.regular: 'regular',
  UserType.senior: 'senior',
  UserType.tourist: 'tourist',
};
