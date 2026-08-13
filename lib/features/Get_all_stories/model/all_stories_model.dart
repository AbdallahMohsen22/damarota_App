class StoryResponse {
  final List<Story> story;

  StoryResponse({required this.story});

  factory StoryResponse.fromJson(Map<String, dynamic> json) {
    return StoryResponse(
      story:
          (json['story'] as List).map((item) => Story.fromJson(item)).toList(),
    );
  }
}

class Story {
  final User user;
  final StoryDetails story;

  Story({required this.user, required this.story});

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      user: User.fromJson(json['user']),
      story: StoryDetails.fromJson(json['story']),
    );
  }
}

class User {
  final String userId;
  final String imageCover;
  final String userName;
  final String phoneNumber;
  final String whatsAppNumber;
  final bool isVerified;

  User({
    required this.userId,
    required this.imageCover,
    required this.userName,
    required this.phoneNumber,
    required this.whatsAppNumber,
    required this.isVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'],
      imageCover: json['imageCover'],
      userName: json['userName'],
      phoneNumber: json['phoneNumber'],
      whatsAppNumber: json['whatsAppNumber'],
      isVerified: json['isVerified'],
    );
  }
}

class StoryDetails {
  final int storyId;
  final String storyPath;
  final String storyText;
  final DateTime createdAt;
  final int likeCount;
  final int viewCount;
  final int countCall;
  final int countBeep;
  final int countWhatsApp;
  final int countShare;
  final bool isLike;
  final bool isFollow;
  final String? gate;
  final String? condition;

  StoryDetails({
    required this.storyId,
    required this.storyPath,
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
    this.gate,
    this.condition,
  });

  factory StoryDetails.fromJson(Map<String, dynamic> json) {
    return StoryDetails(
      storyId: json['storyId'],
      storyPath: json['storyPath'],
      storyText: json['storyText'],
      createdAt: DateTime.parse(json['createdAt']),
      likeCount: json['likeCount'],
      viewCount: json['viewCount'],
      countCall: json['countCall'],
      countBeep: json['countBeep'],
      countWhatsApp: json['countWhatsApp'],
      countShare: json['countShare'],
      isLike: json['isLike'],
      isFollow: json['isFollow'],
      gate: json['gate']?.toString(),
      condition: json['condition']?.toString(),
    );
  }
}
