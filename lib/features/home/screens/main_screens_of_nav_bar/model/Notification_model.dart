import '../../../../../core/networking/api_constants.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  bool isRead;
  final String? imageUrl;
  final String? senderId;
  final int? contentId;

  /// From API: "new_post", "new_turbo", "new_reel", "new_story", etc.
  final String? actionType;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
    this.imageUrl,
    this.senderId,
    this.contentId,
    this.actionType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'imageUrl': imageUrl,
      'senderId': senderId,
      'contentId': contentId,
      'actionType': actionType,
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'],
      title: map['title'],
      body: map['body'],
      timestamp: DateTime.parse(map['timestamp']),
      isRead: map['isRead'],
      imageUrl: map['imageUrl'],
      senderId: map['senderId'],
      contentId: map['contentId'] != null
          ? int.tryParse(map['contentId'].toString())
          : map['contentid'] != null
              ? int.tryParse(map['contentid'].toString())
              : null,
      actionType: map['actionType'] as String?,
    );
  }

  /// Parses a notification item from GetGeneralNotifications /
  /// GetUserNotifications API response.
  ///
  /// • title is left empty ('') when both fromUserName and userName are null
  ///   so the UI can substitute S.of(context).unknownSender at render time.
  static NotificationModel fromApiMap(Map<String, dynamic> map) {
    final id = map['id']?.toString() ?? '';

    // Member notifications use fromUserName; general ones use userName.
    // If both are absent/empty we store '' — the widget replaces it with the
    // localized "Unknown" string so Arabic/English is respected.
    final rawName = (map['fromUserName'] as String?)?.trim().isNotEmpty == true
        ? map['fromUserName'] as String
        : (map['userName'] as String?)?.trim() ?? '';

    final message = map['message'] as String? ?? '';
    final isRead = map['isRead'] as bool? ?? true;
    final createdAt = map['createdAt'] != null
        ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
        : DateTime.now();

    // Member notifications use fromUserImage; general ones use userImage.
    final rawImage =
        (map['fromUserImage'] as String?)?.trim().isNotEmpty == true
            ? map['fromUserImage'] as String
            : (map['userImage'] as String?);

    final imageUrl = _buildImageUrl(rawImage);

    // Member notifications use fromUserId; general ones use userId.
    final userId = (map['fromUserId']?.toString())?.trim().isNotEmpty == true
        ? map['fromUserId']?.toString()
        : map['userId']?.toString();

    final postId = map['postId'] as int?;
    final storyOrReelsId = map['storyOrReelsId'] as int?;
    final turboId = map['turboId'] as int?;
    final contentId = postId ?? storyOrReelsId ?? turboId;
    final actionType = map['actionType'] as String?;

    return NotificationModel(
      id: id,
      title: rawName, // '' when sender is unknown — widget handles display
      body: message,
      timestamp: createdAt,
      isRead: isRead,
      imageUrl: imageUrl,
      senderId: userId,
      contentId: contentId,
      actionType: actionType,
    );
  }

  /// Safely builds a full image URL from a raw value that may be:
  /// - null / empty → returns null
  /// - already a full URL (starts with http) → returns as-is
  /// - a relative path → prepends ApiConstants.imageApi
  static String? _buildImageUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.toLowerCase().startsWith('http')) return raw;
    final clean = raw.startsWith('/') ? raw.substring(1) : raw;
    final base = ApiConstants.imageApi.endsWith('/')
        ? ApiConstants.imageApi
        : '${ApiConstants.imageApi}/';
    return '$base$clean';
  }
}
