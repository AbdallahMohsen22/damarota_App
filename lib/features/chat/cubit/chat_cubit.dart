import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/chat_models.dart';
import '../services/chat_service.dart';
import 'chat_states.dart';

/// ChatCubit مسؤول بس عن: قائمة اليوزرز + المحادثة (رسائل).
/// ملحوظة مهمة: ده لوحده مبقاش بيعمل emit لـ UnreadCountUpdated خالص،
/// عشان ده كان سبب اختفاء الرسائل لحظيًا كل ما الـ polling يحصل.
/// عداد الرسائل غير المقروءة بقى ليه كيوبت مستقل (ChatUnreadCubit تحت).
class ChatCubit extends Cubit<ChatState> {
  final ChatService service;
  ChatCubit(this.service) : super(ChatInitial());

  Timer? _pollTimer;

  String? currentUserId;
  String? targetUserId;
  List<ChatMessage> _messages = [];

  // ── قائمة المحادثات (كل اليوزرز) ──────────────────────────────
  Future<void> loadUsers(String currentUserId) async {
    emit(ChatUsersLoading());
    try {
      final users = await service.getUsers(currentUserId: currentUserId);
      emit(ChatUsersLoaded(users));
    } catch (e) {
      emit(ChatUsersError('فشل تحميل المحادثات: $e'));
    }
  }

  Future<void> searchUsers(String currentUserId, String query) async {
    if (query.trim().isEmpty) {
      return loadUsers(currentUserId);
    }
    emit(ChatUsersLoading());
    try {
      final users = await service.searchUsers(
        currentUserId: currentUserId,
        query: query,
      );
      emit(ChatUsersLoaded(users));
    } catch (e) {
      emit(ChatUsersError('فشل البحث: $e'));
    }
  }

  // ── فتح محادثة معينة + بدء polling ────────────────────────────
  Future<void> openConversation({
    required String currentUserId,
    required String targetUserId,
  }) async {
    this.currentUserId = currentUserId;
    this.targetUserId = targetUserId;
    emit(ConversationLoading());
    await _fetchConversation();
    await markConversationAsRead();

    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _fetchConversation(silent: true);
    });
  }

  Future<void> _fetchConversation({bool silent = false}) async {
    if (currentUserId == null || targetUserId == null) return;
    try {
      final msgs = await service.getConversation(
        currentUserId: currentUserId!,
        targetUserId: targetUserId!,
      );
      msgs.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      // ✅ تجنّب emit لو الرسائل نفسها متغيرتش (يقلل rebuilds ويمنع أي فلاش)
      if (!silent || !_sameMessages(msgs, _messages)) {
        _messages = msgs;
        emit(ConversationLoaded(_messages));
      } else {
        _messages = msgs;
      }
    } catch (e) {
      if (!silent) emit(ConversationError('فشل تحميل الرسائل: $e'));
    }
  }

  bool _sameMessages(List<ChatMessage> a, List<ChatMessage> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].isRead != b[i].isRead) return false;
    }
    return true;
  }

  /// ✅ بقت مستقلة تمامًا عن state المحادثة - بس تعمل network call
  /// وتنادي على [onUnreadChanged] لو حابب حد يستفاد بالنتيجة (اختياري)،
  /// من غير ما تعمل emit في نفس الـ ChatCubit خالص.
  Future<void> markConversationAsRead({
    void Function(int count)? onUnreadChanged,
  }) async {
    if (currentUserId == null || targetUserId == null) return;
    try {
      await service.markAsRead(
        currentUserId: currentUserId!,
        senderId: targetUserId!,
      );
      if (onUnreadChanged != null) {
        final count = await service.getUnreadCount(
          currentUserId: currentUserId!,
        );
        onUnreadChanged(count);
      }
    } catch (_) {}
  }

  // ── إرسال رسالة نصية ──────────────────────────────────────────
  Future<void> sendText(String content) async {
    if (currentUserId == null ||
        targetUserId == null ||
        content.trim().isEmpty) {
      return;
    }
    emit(ConversationLoaded(_messages, isSending: true));
    try {
      final sent = await service.sendMessage(
        senderId: currentUserId!,
        receiverId: targetUserId!,
        content: content.trim(),
      );
      _messages = [..._messages, sent];
      emit(ConversationLoaded(_messages));
    } catch (e) {
      emit(ConversationError('فشل إرسال الرسالة: $e'));
      emit(ConversationLoaded(_messages));
    }
  }

  /// إرسال صوت - هيشتغل بس لو الـ endpoint اتضاف في الباك اند
  Future<void> sendVoice(String filePath) async {
    if (currentUserId == null || targetUserId == null) return;
    emit(ConversationLoaded(_messages, isSending: true));
    try {
      final sent = await service.sendVoiceMessage(
        senderId: currentUserId!,
        receiverId: targetUserId!,
        filePath: filePath,
      );
      _messages = [..._messages, sent];
      emit(ConversationLoaded(_messages));
    } catch (e) {
      emit(
        ConversationError(
          'خاصية الرسائل الصوتية محتاجة endpoint من الباك اند لسه مش موجود: $e',
        ),
      );
      emit(ConversationLoaded(_messages));
    }
  }

  // ────────────────────────────────────────────────────────────
  // 💤 مشاركة الموقع - متعملة comment مؤقتًا (اللوكيشن مش مهمة لإن
  // كل إعلان أصلاً فيه لوكيشن البائع). لو احتجتها تاني، فك الكومنت
  // هنا وفي chat_service.dart وفي chat_conversation_screen.dart.
  // ────────────────────────────────────────────────────────────
  // Future<void> sendLocation({
  //   required double latitude,
  //   required double longitude,
  //   String? label,
  // }) async {
  //   if (currentUserId == null || targetUserId == null) return;
  //   emit(ConversationLoaded(_messages, isSending: true));
  //   try {
  //     final sent = await service.sendLocationMessage(
  //       senderId: currentUserId!,
  //       receiverId: targetUserId!,
  //       latitude: latitude,
  //       longitude: longitude,
  //       label: label,
  //     );
  //     _messages = [..._messages, sent];
  //     emit(ConversationLoaded(_messages));
  //   } catch (e) {
  //     emit(ConversationError(
  //         'خاصية مشاركة الموقع محتاجة endpoint من الباك اند لسه مش موجود: $e'));
  //     emit(ConversationLoaded(_messages));
  //   }
  // }

  Future<void> deleteMessage(int messageId) async {
    if (currentUserId == null) return;
    try {
      await service.deleteMessage(
        messageId: messageId,
        currentUserId: currentUserId!,
      );
      _messages = _messages.where((m) => m.id != messageId).toList();
      emit(ConversationLoaded(_messages));
    } catch (e) {
      emit(ConversationError('فشل حذف الرسالة: $e'));
    }
  }

  void stopConversationPolling() {
    _pollTimer?.cancel();
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    return super.close();
  }
}

// ════════════════════════════════════════════════════════════════
// كيوبت مستقل تمامًا - مسؤول بس عن عداد الرسائل غير المقروءة
// (للبادج في bottom nav / app bar). منفصل خالص عن ChatCubit فوق
// عشان لا يأثر على state المحادثة.
// ════════════════════════════════════════════════════════════════
class ChatUnreadCubit extends Cubit<ChatState> {
  final ChatService service;
  ChatUnreadCubit(this.service) : super(ChatInitial());

  Timer? _timer;

  Future<void> refresh(String currentUserId) async {
    try {
      final count = await service.getUnreadCount(currentUserId: currentUserId);
      emit(UnreadCountUpdated(count));
    } catch (_) {}
  }

  void startPolling(String currentUserId) {
    _timer?.cancel();
    refresh(currentUserId);
    _timer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => refresh(currentUserId),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
