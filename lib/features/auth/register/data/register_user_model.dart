import 'package:json_annotation/json_annotation.dart';
/*
 "id": "d2815e7e-d2db-41ff-8704-9cf820a5ab7a",
  "message": "Register Successfully",
  "username": "Hatems",
  "email": "Andrew55@gmial.com"

*/
part 'register_user_model.g.dart';
@JsonSerializable()
class RegisterUser {
  @JsonKey(name: 'id')
  String id;
  @JsonKey(name: 'message')
  String message;
  @JsonKey(name: 'username')
  String username;
  @JsonKey(name: 'email')
  String email;
  RegisterUser(
    this.id,
    this.message,
    this.username,
    this.email,
  );
  factory RegisterUser.fromJson(Map<String, dynamic> json) =>_$RegisterUserFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterUserToJson(this);
}
