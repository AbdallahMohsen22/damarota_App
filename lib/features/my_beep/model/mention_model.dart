import 'package:json_annotation/json_annotation.dart';

part 'mention_model.g.dart';

@JsonSerializable()
class Mention {
  // Owner of the post/story the beep relates to
  @JsonKey(name: 'UserId')
  final String? ownerId;

  @JsonKey(name: 'OwnerName')
  final String? ownerName;

  @JsonKey(name: 'ImageLogo')
  final String? ownerImage;

  // Id of this mention/beep record — used for delete
  @JsonKey(name: 'Id')
  final int? id;

  // The mentioned (current) user
  @JsonKey(name: 'MyId')
  final String? myId;

  @JsonKey(name: 'MyName')
  final String? myName;

  @JsonKey(name: 'IsVerifiedSeller')
  final bool? isVerifiedSeller;

  @JsonKey(name: 'Description')
  final String? description;

  Mention({
    this.ownerId,
    this.ownerName,
    this.ownerImage,
    this.id,
    this.myId,
    this.myName,
    this.isVerifiedSeller,
    this.description,
  });

  Mention copyWith({
    String? ownerId,
    String? ownerName,
    String? ownerImage,
    int? id,
    String? myId,
    String? myName,
    bool? isVerifiedSeller,
    String? description,
  }) {
    return Mention(
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      ownerImage: ownerImage ?? this.ownerImage,
      id: id ?? this.id,
      myId: myId ?? this.myId,
      myName: myName ?? this.myName,
      isVerifiedSeller: isVerifiedSeller ?? this.isVerifiedSeller,
      description: description ?? this.description,
    );
  }

  factory Mention.fromJson(Map<String, dynamic> json) =>
      _$MentionFromJson(json);

  Map<String, dynamic> toJson() => _$MentionToJson(this);
}
