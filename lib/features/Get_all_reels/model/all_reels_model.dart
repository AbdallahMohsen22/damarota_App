class ReelResponse {
  final List<Reel> reel;

  ReelResponse({required this.reel});

  factory ReelResponse.fromJson(Map<String, dynamic> json) {
    return ReelResponse(
      reel: (json['reel'] as List).map((item) => Reel.fromJson(item)).toList(),
    );
  }
}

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

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      user: User.fromJson(json['user']),
      reel: ReelDetails.fromJson(json['reel']),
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

class ReelDetails {
  final int storyId;
  final String reelsPath;
  final String storyText;
  final DateTime createdAt;
  final int? likeCount; // Nullable
  final int? viewCount; // Nullable
  final int? countCall; // Nullable
  final int? countBeep; // Nullable
  final int? countWhatsApp; // Nullable
  final int? countShare; // Nullable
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

  factory ReelDetails.fromJson(Map<String, dynamic> json) {
    return ReelDetails(
      storyId: json['storyId'] as int? ?? 0, // Default to 0 if null
      reelsPath:
          json['reelsPath'] as String? ?? '', // Default to empty string if null
      storyText:
          json['storyText'] as String? ?? '', // Default to empty string if null
      createdAt: DateTime.parse(json['createdAt'] as String? ??
          DateTime.now().toString()), // Default to current time if null
      likeCount: json['likeCount'] as int?,
      viewCount: json['viewCount'] as int?,
      countCall: json['countCall'] as int?,
      countBeep: json['countBeep'] as int?,
      countWhatsApp: json['countWhatsApp'] as int?,
      countShare: json['countShare'] as int?,
      isLike: json['isLike'] as bool? ?? false, // Default to false if null
      isFollow: json['isFollow'] as bool? ?? false, // Default to false if null
    );
  }
}
