// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reels_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReelResponse _$ReelResponseFromJson(Map<String, dynamic> json) => ReelResponse(
      reel: (json['reel'] as List<dynamic>)
          .map((e) => Reel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ReelResponseToJson(ReelResponse instance) =>
    <String, dynamic>{
      'reel': instance.reel,
    };

Reel _$ReelFromJson(Map<String, dynamic> json) => Reel(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      reel: ReelDetails.fromJson(json['reel'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ReelToJson(Reel instance) => <String, dynamic>{
      'user': instance.user,
      'reel': instance.reel,
    };

User _$UserFromJson(Map<String, dynamic> json) => User(
      userId: json['userId'] as String,
      imageCover: json['imageCover'] as String,
      userName: json['userName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      whatsAppNumber: json['whatsAppNumber'] as String,
      city: json['city'] as String,
      isVerified: json['isVerified'] as bool,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'userId': instance.userId,
      'imageCover': instance.imageCover,
      'userName': instance.userName,
      'phoneNumber': instance.phoneNumber,
      'whatsAppNumber': instance.whatsAppNumber,
      'city': instance.city,
      'isVerified': instance.isVerified,
    };

ReelDetails _$ReelDetailsFromJson(Map<String, dynamic> json) => ReelDetails(
      storyId: (json['storyId'] as num).toInt(),
      reelsPath: json['reelsPath'] as String,
      storyText: json['storyText'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      likeCount: (json['likeCount'] as num?)?.toInt(),
      viewCount: (json['viewCount'] as num?)?.toInt(),
      countCall: (json['countCall'] as num?)?.toInt(),
      countBeep: (json['countBeep'] as num?)?.toInt(),
      countWhatsApp: (json['countWhatsApp'] as num?)?.toInt(),
      countShare: (json['countShare'] as num?)?.toInt(),
      isLike: json['isLike'] as bool,
      isFollow: json['isFollow'] as bool,
      gate: json['gate'] as String?,
      condition: json['condition'] as String?,
    );

Map<String, dynamic> _$ReelDetailsToJson(ReelDetails instance) =>
    <String, dynamic>{
      'storyId': instance.storyId,
      'reelsPath': instance.reelsPath,
      'storyText': instance.storyText,
      'createdAt': instance.createdAt.toIso8601String(),
      'likeCount': instance.likeCount,
      'viewCount': instance.viewCount,
      'countCall': instance.countCall,
      'countBeep': instance.countBeep,
      'countWhatsApp': instance.countWhatsApp,
      'countShare': instance.countShare,
      'isLike': instance.isLike,
      'isFollow': instance.isFollow,
      'gate': instance.gate,
      'condition': instance.condition,
    };
