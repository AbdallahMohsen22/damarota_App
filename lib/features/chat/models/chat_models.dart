import '../../../core/networking/api_constants.dart';

/// نوع محتوى الرسالة - جاهز للتوسعة (نص / صوت / موقع)
enum ChatMessageType { text, voice, location, image }

const List<String> _voiceExtensions = [
  '.mp3',
  '.wav',
  '.m4a',
  '.aac',
  '.ogg',
  '.wma',
];

class ChatMessage {
  final int id;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final String receiverId;
  final String receiverName;
  final String receiverEmail;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final DateTime? readAt;

  // ── حقول جاهزة للتوسعة (لو الباك اند اتحدث) ──────────────────
  final ChatMessageType type;
  final String? voiceUrl;
  final int? voiceDurationSeconds;
  final double? latitude;
  final double? longitude;
  final String? locationLabel;
  final bool isDelivered; // مؤقتًا = isRead لحد ما ييجي endpoint مخصص

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.receiverId,
    required this.receiverName,
    required this.receiverEmail,
    required this.content,
    required this.timestamp,
    required this.isRead,
    this.readAt,
    this.type = ChatMessageType.text,
    this.voiceUrl,
    this.voiceDurationSeconds,
    this.latitude,
    this.longitude,
    this.locationLabel,
    bool? isDelivered,
  }) : isDelivered = isDelivered ?? isRead;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawContent = json['content']?.toString() ?? '';

    // ✅ الـ endpoint الفعلي /api/Chat/voice بيرجع content = مسار الملف
    // الصوتي (مثال: "/uploads/voices/xxxx.mp3") مفيهوش حقل voiceUrl مستقل.
    // فبنكتشف إنها رسالة صوتية من امتداد الملف نفسه.
    final lowerContent = rawContent.toLowerCase();
    final isVoiceContent = _voiceExtensions.any(
      (ext) => lowerContent.endsWith(ext),
    );

    ChatMessageType type = ChatMessageType.text;
    String? resolvedVoiceUrl = json['voiceUrl']?.toString();

    if (isVoiceContent) {
      type = ChatMessageType.voice;
      resolvedVoiceUrl ??= "${ApiConstants.imageApi}$rawContent";
    } else if (json['latitude'] != null && json['longitude'] != null) {
      type = ChatMessageType.location;
    }

    return ChatMessage(
      id: json['id'] as int,
      senderId: json['senderId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? '',
      senderEmail: json['senderEmail']?.toString() ?? '',
      receiverId: json['receiverId']?.toString() ?? '',
      receiverName: json['receiverName']?.toString() ?? '',
      receiverEmail: json['receiverEmail']?.toString() ?? '',
      content: rawContent,
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'].toString())
          : null,
      type: type,
      voiceUrl: resolvedVoiceUrl,
      voiceDurationSeconds: json['voiceDurationSeconds'] as int?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationLabel: json['locationLabel']?.toString(),
      isDelivered: json['isDelivered'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'senderId': senderId,
    'senderName': senderName,
    'senderEmail': senderEmail,
    'receiverId': receiverId,
    'receiverName': receiverName,
    'receiverEmail': receiverEmail,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
    'isRead': isRead,
    'readAt': readAt?.toIso8601String(),
    if (voiceUrl != null) 'voiceUrl': voiceUrl,
    if (voiceDurationSeconds != null)
      'voiceDurationSeconds': voiceDurationSeconds,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (locationLabel != null) 'locationLabel': locationLabel,
  };

  ChatMessage copyWith({bool? isRead, DateTime? readAt, bool? isDelivered}) {
    return ChatMessage(
      id: id,
      senderId: senderId,
      senderName: senderName,
      senderEmail: senderEmail,
      receiverId: receiverId,
      receiverName: receiverName,
      receiverEmail: receiverEmail,
      content: content,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      type: type,
      voiceUrl: voiceUrl,
      voiceDurationSeconds: voiceDurationSeconds,
      latitude: latitude,
      longitude: longitude,
      locationLabel: locationLabel,
      isDelivered: isDelivered ?? this.isDelivered,
    );
  }
}

class ChatUser {
  final String id;
  final String userName;
  final String email;
  final bool isOnline;
  final DateTime? lastActive;
  final String? profilePicture;
  final String? firstName;
  final String? lastName;
  final String? firstNameArabic;
  final String? lastNameArabic;
  final String? usersType;
  final bool? follows;
  final bool? isVerified;

  ChatUser({
    required this.id,
    required this.userName,
    required this.email,
    required this.isOnline,
    this.lastActive,
    this.profilePicture,
    this.firstName,
    this.lastName,
    this.firstNameArabic,
    this.lastNameArabic,
    this.usersType,
    this.follows,
    this.isVerified,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: json['id']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isOnline: json['isOnline'] == true,
      lastActive: DateTime.tryParse(json['lastActive']?.toString() ?? ''),
      profilePicture: json['profilePicture']?.toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
      firstNameArabic: json['firstNameArabic']?.toString(),
      lastNameArabic: json['lastNameArabic']?.toString(),
      usersType: json['usersType']?.toString(),
      follows: json['follows'] as bool?,
      isVerified: json['isVerified'] as bool?,
    );
  }
}
