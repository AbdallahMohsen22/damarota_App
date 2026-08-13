// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      json['id'] as String,
      json['isAuthenticated'] as bool,
      json['message'] as String,
      json['username'] as String,
      json['email'] as String,
      (json['roles'] as List<dynamic>).map((e) => e as String).toList(),
      json['token'] as String,
      json['expiresOn'] as String,
      json['refreshTokenExpiration'] as String,
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'isAuthenticated': instance.isAuthenticated,
      'message': instance.message,
      'username': instance.username,
      'email': instance.email,
      'roles': instance.roles,
      'token': instance.token,
      'expiresOn': instance.expiresOn,
      'refreshTokenExpiration': instance.refreshTokenExpiration,
    };
