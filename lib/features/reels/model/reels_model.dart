import 'package:json_annotation/json_annotation.dart';

part 'reels_model.g.dart';

@JsonSerializable()
class ReelResponse {
  final List<Reel> reel;

  ReelResponse({required this.reel});

  factory ReelResponse.fromJson(Map<String, dynamic> json) =>
      _$ReelResponseFromJson(json);

  Map<String, dynamic> toJson() => _$ReelResponseToJson(this);
}

@JsonSerializable()
class Reel {
  final User user;
  final ReelDetails reel;


  Reel({required this.user, required this.reel});

  Reel copyWith({
    User? user,
    ReelDetails? reel,
  }) {
    return Reel(
      user: user ?? this.user,
      reel: reel ?? this.reel,
    );
  }

  factory Reel.fromJson(Map<String, dynamic> json) => _$ReelFromJson(json);

  Map<String, dynamic> toJson() => _$ReelToJson(this);
}

@JsonSerializable()
class User {
  final String userId;
  final String imageCover;
  final String userName;
  final String phoneNumber;
  final String whatsAppNumber;
  final String city;
  final bool isVerified;


  User({
    required this.userId,
    required this.imageCover,
    required this.userName,
    required this.phoneNumber,
    required this.whatsAppNumber,
    required this.city,
    required this.isVerified ,

  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}

@JsonSerializable()
class ReelDetails {
  final int storyId;
  final String reelsPath;
  final String storyText;
  final DateTime createdAt;
  final int? likeCount;
  final int? viewCount;
  final int? countCall;
  final int? countBeep;
  final int? countWhatsApp;
  final int? countShare;
  final bool isLike;
  final bool isFollow;
  final String? gate;
  final String? condition;

  ReelDetails({
    required this.storyId,
    required this.reelsPath,
    required this.storyText,
    required this.createdAt,
    this.likeCount,
    this.viewCount,
    this.countCall,
    this.countBeep,
    this.countWhatsApp,
    this.countShare,
    required this.isLike,
    required this.isFollow,
    this.gate,
    this.condition,
  });

  ReelDetails copyWith({
    int? storyId,
    String? reelsPath,
    String? storyText,
    DateTime? createdAt,
    int? likeCount,
    int? viewCount,
    int? countCall,
    int? countBeep,
    int? countWhatsApp,
    int? countShare,
    bool? isLike,
    bool? isFollow,
    String? gate,
    String? condition,
  }) {
    return ReelDetails(
      storyId: storyId ?? this.storyId,
      reelsPath: reelsPath ?? this.reelsPath,
      storyText: storyText ?? this.storyText,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      viewCount: viewCount ?? this.viewCount,
      countCall: countCall ?? this.countCall,
      countBeep: countBeep ?? this.countBeep,
      countWhatsApp: countWhatsApp ?? this.countWhatsApp,
      countShare: countShare ?? this.countShare,
      isLike: isLike ?? this.isLike,
      isFollow: isFollow ?? this.isFollow,
      gate: gate ?? this.gate,
      condition: condition ?? this.condition,
    );
  }

  factory ReelDetails.fromJson(Map<String, dynamic> json) 
{  print("json: $json");
   return   _$ReelDetailsFromJson(json);}

  Map<String, dynamic> toJson() => _$ReelDetailsToJson(this);
}
