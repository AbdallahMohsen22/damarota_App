import '../model/mention_model.dart';

abstract class MentionState {}

class MentionInitial extends MentionState {}

class MentionLoading extends MentionState {}

class MentionSuccess extends MentionState {
  final List<Mention>? mentions;
  final String? message; // A message to confirm the mention was sent

  MentionSuccess({this.mentions, this.message});
}

class MentionError extends MentionState {
  final String message;

  MentionError(this.message);
}