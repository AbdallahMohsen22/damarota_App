// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Report _$ReportFromJson(Map<String, dynamic> json) => Report(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      userName: json['userName'] as String?,
      whatsAppNumber: json['whatsAppNumber'] as String?,
      postId: (json['postId'] as num?)?.toInt(),
      postuser: (json['postuser'] as List<dynamic>?)
          ?.map((e) => PostUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ReportToJson(Report instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'userName': instance.userName,
      'whatsAppNumber': instance.whatsAppNumber,
      'postId': instance.postId,
      'postuser': instance.postuser,
    };

PostUser _$PostUserFromJson(Map<String, dynamic> json) => PostUser(
      userName: json['userName'] as String?,
      whatsAppNumber: json['whatsAppNumber'] as String?,
      firstName: json['firstName'] as String?,
      lastName: json['lastName'] as String?,
    );

Map<String, dynamic> _$PostUserToJson(PostUser instance) => <String, dynamic>{
      'userName': instance.userName,
      'whatsAppNumber': instance.whatsAppNumber,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
    };
