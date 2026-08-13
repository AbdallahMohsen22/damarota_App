// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mention_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Mention _$MentionFromJson(Map<String, dynamic> json) => Mention(
  ownerId: json['UserId'] as String?,
  ownerName: json['OwnerName'] as String?,
  ownerImage: json['ImageLogo'] as String?,
  id: (json['Id'] as num?)?.toInt(),
  myId: json['MyId'] as String?,
  myName: json['MyName'] as String?,
  isVerifiedSeller: json['IsVerifiedSeller'] as bool?,
  description: json['Description'] as String?,
);

Map<String, dynamic> _$MentionToJson(Mention instance) => <String, dynamic>{
  'UserId': instance.ownerId,
  'OwnerName': instance.ownerName,
  'ImageLogo': instance.ownerImage,
  'Id': instance.id,
  'MyId': instance.myId,
  'MyName': instance.myName,
  'IsVerifiedSeller': instance.isVerifiedSeller,
  'Description': instance.description,
};
