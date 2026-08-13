import 'package:json_annotation/json_annotation.dart';

part 'stories_model.g.dart';

@JsonSerializable()
class StoryResponse {
  final List<Story> story;

  StoryResponse({required this.story});

  factory StoryResponse.fromJson(Map<String, dynamic> json) =>
      _$StoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$StoryResponseToJson(this);
}

@JsonSerializable()
class Story {
  final User user;
  final StoryDetails story;

  Story({required this.user, required this.story});

  Story copyWith({
    User? user,
    StoryDetails? story,
  }) {
    return Story(
      user: user ?? this.user,
      story: story ?? this.story,
    );
  }

  factory Story.fromJson(Map<String, dynamic> json) => _$StoryFromJson(json);

  Map<String, dynamic> toJson() => _$StoryToJson(this);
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
    required this.isVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);
}

@JsonSerializable()
class StoryDetails {
  final int storyId;
  final String storyText;
  final String? reelsPath;
  final DateTime createdAt;
  final int likeCount;
  final int viewCount;
  final int countCall;
  final int countBeep;
  final int countWhatsApp;
  final int countShare;
  final bool isLike;
  final bool isFollow;

  @JsonKey(name: 'images')
  final List<String>? storyPaths;

  final String? gate;
  final String? condition;


  StoryDetails({
    required this.storyId,
    required this.storyText,
    required this.createdAt,
    required this.likeCount,
    required this.viewCount,
    required this.countCall,
    required this.countBeep,
    required this.countWhatsApp,
    required this.countShare,
    required this.isLike,
    required this.isFollow,
    this.storyPaths,
    this.reelsPath,
    this.gate,
    this.condition,
  });

  StoryDetails copyWith({
    int? storyId,
    String? storyText,
    String? reelsPath,
    DateTime? createdAt,
    int? likeCount,
    int? viewCount,
    int? countCall,
    int? countBeep,
    int? countWhatsApp,
    int? countShare,
    bool? isLike,
    bool? isFollow,
    List<String>? storyPaths,
    String? gate,
    String? condition,
  }) {
    return StoryDetails(
      storyId: storyId ?? this.storyId,
      storyText: storyText ?? this.storyText,
      reelsPath: reelsPath ?? this.reelsPath,
      createdAt: createdAt ?? this.createdAt,
      likeCount: likeCount ?? this.likeCount,
      viewCount: viewCount ?? this.viewCount,
      countCall: countCall ?? this.countCall,
      countBeep: countBeep ?? this.countBeep,
      countWhatsApp: countWhatsApp ?? this.countWhatsApp,
      countShare: countShare ?? this.countShare,
      isLike: isLike ?? this.isLike,
      isFollow: isFollow ?? this.isFollow,
      storyPaths: storyPaths ?? this.storyPaths,
      gate: gate ?? this.gate,
      condition: condition ?? this.condition,
    );
  }

  factory StoryDetails.fromJson(Map<String, dynamic> json) =>
      _$StoryDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$StoryDetailsToJson(this);
}
