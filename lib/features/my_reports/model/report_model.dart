import 'package:json_annotation/json_annotation.dart';

part 'report_model.g.dart';

@JsonSerializable()
class Report {
  final int? id;
  final String? title;
  final String? userName;
  final String? whatsAppNumber;
  final int? postId;
  final List<PostUser>? postuser;

  Report({
    this.id,
    this.title,
    this.userName,
    this.whatsAppNumber,
    this.postId,
    this.postuser,
  });

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);

  Map<String, dynamic> toJson() => _$ReportToJson(this);
}

@JsonSerializable()
class PostUser {
  final String? userName;
  final String? whatsAppNumber;
  final String? firstName;
  final String? lastName;

  PostUser({
    this.userName,
    this.whatsAppNumber,
    this.firstName,
    this.lastName,
  });

  factory PostUser.fromJson(Map<String, dynamic> json) =>
      _$PostUserFromJson(json);

  Map<String, dynamic> toJson() => _$PostUserToJson(this);
}
