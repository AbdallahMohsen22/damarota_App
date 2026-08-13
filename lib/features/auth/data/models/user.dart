import 'package:json_annotation/json_annotation.dart';
part 'user.g.dart';
@JsonSerializable()
class User {
  @JsonKey(name: 'id')
  String id;
  @JsonKey(name: 'isAuthenticated')
  bool isAuthenticated;
  @JsonKey(name: 'message')
  String message;
  @JsonKey(name: 'username')
  String username;
  @JsonKey(name: 'email')
  String email;
  @JsonKey(name: 'roles')
  List<String> roles;
  @JsonKey(name: 'token')
  String token;
  @JsonKey(name: 'expiresOn')
  String expiresOn;
  @JsonKey(name: 'refreshTokenExpiration')
  String refreshTokenExpiration;

  User(this.id, this.isAuthenticated, this.message, this.username, this.email,
      this.roles, this.token, this.expiresOn, this.refreshTokenExpiration);

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String,dynamic> toJson()=>_$UserToJson(this);

}
