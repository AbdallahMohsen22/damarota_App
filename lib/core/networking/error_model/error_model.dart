
import 'package:freezed_annotation/freezed_annotation.dart';
part 'error_model.g.dart';

@JsonSerializable()
class ErrorModel{
  String? field;
  String? message;
  ErrorModel(this.field,this.message);
  /*
    factory User.fromJson(Map<String ,dynamic> json)=>_$UserFromJson(json);
  Map<String ,dynamic> toJson()=>_$UserToJson(this);
   */

  factory ErrorModel.fromJson(Map<String,dynamic> json)=>_$ErrorModelFromJson(json);
  Map<String ,dynamic> toJson()=>_$ErrorModelToJson(this);
}