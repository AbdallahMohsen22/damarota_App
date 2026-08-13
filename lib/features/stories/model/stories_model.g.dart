// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stories_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StoryResponse _$StoryResponseFromJson(Map<String, dynamic> json) =>
    StoryResponse(
      story: (json['story'] as List<dynamic>)
          .map((e) => Story.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$StoryResponseToJson(StoryResponse instance) =>
    <String, dynamic>{
      'story': instance.story,
    };

Story _$StoryFromJson(Map<String, dynamic> json) => Story(
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      story: StoryDetails.fromJson(json['story'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StoryToJson(Story instance) => <String, dynamic>{
      'user': instance.user,
      'story': instance.story,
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

StoryDetails _$StoryDetailsFromJson(Map<String, dynamic> json) => StoryDetails(
      storyId: (json['storyId'] as num).toInt(),
      storyText: json['storyText'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      likeCount: (json['likeCount'] as num).toInt(),
      viewCount: (json['viewCount'] as num).toInt(),
      countCall: (json['countCall'] as num).toInt(),
      countBeep: (json['countBeep'] as num).toInt(),
      countWhatsApp: (json['countWhatsApp'] as num).toInt(),
      countShare: (json['countShare'] as num).toInt(),
      isLike: json['isLike'] as bool,
      isFollow: json['isFollow'] as bool,
      storyPaths:
          (json['images'] as List<dynamic>?)?.map((e) => e as String).toList(),
      reelsPath: json['reelsPath'] as String?,
      gate: json['gate'] as String?,
      condition: json['condition'] as String?,
    );

Map<String, dynamic> _$StoryDetailsToJson(StoryDetails instance) =>
    <String, dynamic>{
      'storyId': instance.storyId,
      'storyText': instance.storyText,
      'reelsPath': instance.reelsPath,
      'createdAt': instance.createdAt.toIso8601String(),
      'likeCount': instance.likeCount,
      'viewCount': instance.viewCount,
      'countCall': instance.countCall,
      'countBeep': instance.countBeep,
      'countWhatsApp': instance.countWhatsApp,
      'countShare': instance.countShare,
      'isLike': instance.isLike,
      'isFollow': instance.isFollow,
      'images': instance.storyPaths,
      'gate': instance.gate,
      'condition': instance.condition,
    };
