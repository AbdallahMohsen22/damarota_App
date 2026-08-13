import 'package:dio/dio.dart';
import '../../../core/networking/api_constants.dart';
import '../models/chat_models.dart';

/// كل الـ endpoints اللي بعتها من الـ Swagger موصولة هنا 1:1
class ChatService {
  final Dio dio;
  ChatService(this.dio);

  static const String _base = 'Chat'; // apiBaseUrl already ends with /api/

  /// GET /api/Chat/conversation
  Future<List<ChatMessage>> getConversation({
    required String currentUserId,
    required String targetUserId,
    int page = 1,
    int pageSize = 50,
  }) async {
    final res = await dio.get(
      '${ApiConstants.apiBaseUrl}$_base/conversation',
      queryParameters: {
        'currentUserId': currentUserId,
        'targetUserId': targetUserId,
        'page': page,
        'pageSize': pageSize,
      },
    );
    final list = (res.data as List? ?? []);
    return list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/Chat/users
  Future<List<ChatUser>> getUsers({required String currentUserId}) async {
    final res = await dio.get(
      '${ApiConstants.apiBaseUrl}$_base/users',
      queryParameters: {'currentUserId': currentUserId},
    );
    final list = (res.data as List? ?? []);
    return list
        .map((e) => ChatUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/Chat/users/search
  Future<List<ChatUser>> searchUsers({
    required String currentUserId,
    required String query,
  }) async {
    final res = await dio.get(
      '${ApiConstants.apiBaseUrl}$_base/users/search',
      queryParameters: {'currentUserId': currentUserId, 'query': query},
    );
    final list = (res.data as List? ?? []);
    return list
        .map((e) => ChatUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// GET /api/Chat/unread/count
  Future<int> getUnreadCount({required String currentUserId}) async {
    final res = await dio.get(
      '${ApiConstants.apiBaseUrl}$_base/unread/count',
      queryParameters: {'currentUserId': currentUserId},
    );
    return (res.data as Map)['unreadCount'] as int? ?? 0;
  }

  /// GET /api/Chat/unread/messages
  Future<List<ChatMessage>> getUnreadMessages({
    required String currentUserId,
  }) async {
    final res = await dio.get(
      '${ApiConstants.apiBaseUrl}$_base/unread/messages',
      queryParameters: {'currentUserId': currentUserId},
    );
    final list = (res.data as List? ?? []);
    return list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/Chat/message
  /// ملحوظة: الـ endpoint الحالي بياخد senderId/receiverId/content بس.
  /// لو الباك اند اتحدث لدعم صوت/موقع، ضيف الحقول هنا (voiceUrl, latitude..)
  Future<ChatMessage> sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
  }) async {
    final res = await dio.post(
      '${ApiConstants.apiBaseUrl}$_base/message',
      data: {
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
      },
    );
    return ChatMessage.fromJson(res.data as Map<String, dynamic>);
  }

  /// POST /api/Chat/messages/read
  Future<int> markAsRead({
    required String currentUserId,
    required String senderId,
  }) async {
    final res = await dio.post(
      '${ApiConstants.apiBaseUrl}$_base/messages/read',
      queryParameters: {'currentUserId': currentUserId, 'senderId': senderId},
    );
    return (res.data as Map)['count'] as int? ?? 0;
  }

  /// DELETE /api/Chat/message/{messageId}
  Future<void> deleteMessage({
    required int messageId,
    required String currentUserId,
  }) async {
    await dio.delete(
      '${ApiConstants.apiBaseUrl}$_base/message/$messageId',
      queryParameters: {'currentUserId': currentUserId},
    );
  }

  // ────────────────────────────────────────────────────────────
  // ✅ الفويس اتفعّل فعليًا دلوقتي (endpoint حقيقي شغال).
  // ────────────────────────────────────────────────────────────

  /// POST /api/Chat/voice
  /// multipart/form-data: SenderId, ReceiverId, VoiceFile
  Future<ChatMessage> sendVoiceMessage({
    required String senderId,
    required String receiverId,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      'SenderId': senderId,
      'ReceiverId': receiverId,
      'VoiceFile': await MultipartFile.fromFile(filePath),
    });
    final res = await dio.post(
      '${ApiConstants.apiBaseUrl}$_base/voice',
      data: formData,
    );
    return ChatMessage.fromJson(res.data as Map<String, dynamic>);
  }

  // ────────────────────────────────────────────────────────────
  // 💤 مشاركة الموقع - متعملة comment مؤقتًا بناءً على طلبك،
  // لأن كل إعلان أصلاً فيه لوكيشن البائع. لو احتجتها تاني في
  // المستقبل، فك الكومنت هنا وفي chat_conversation_screen.dart.
  // ────────────────────────────────────────────────────────────

  // Future<ChatMessage> sendLocationMessage({
  //   required String senderId,
  //   required String receiverId,
  //   required double latitude,
  //   required double longitude,
  //   String? label,
  // }) async {
  //   final res = await dio.post(
  //     '${ApiConstants.apiBaseUrl}$_base/message/location', // ⚠️ افتراضي - أكّده مع الباك اند
  //     data: {
  //       'senderId': senderId,
  //       'receiverId': receiverId,
  //       'latitude': latitude,
  //       'longitude': longitude,
  //       'locationLabel': label,
  //     },
  //   );
  //   return ChatMessage.fromJson(res.data as Map<String, dynamic>);
  // }
}
