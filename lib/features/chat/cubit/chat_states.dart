import '../models/chat_models.dart';

abstract class ChatState {}

class ChatInitial extends ChatState {}

// ── قائمة المحادثات (Users list) ──────────────────────────────
class ChatUsersLoading extends ChatState {}

class ChatUsersLoaded extends ChatState {
  final List<ChatUser> users;
  ChatUsersLoaded(this.users);
}

class ChatUsersError extends ChatState {
  final String message;
  ChatUsersError(this.message);
}

// ── محادثة واحدة (Conversation) ───────────────────────────────
class ConversationLoading extends ChatState {}

class ConversationLoaded extends ChatState {
  final List<ChatMessage> messages;
  final bool isSending;
  ConversationLoaded(this.messages, {this.isSending = false});
}

class ConversationError extends ChatState {
  final String message;
  ConversationError(this.message);
}

// ── عداد الرسائل غير المقروءة ──────────────────────────────────
class UnreadCountUpdated extends ChatState {
  final int count;
  UnreadCountUpdated(this.count);
}
