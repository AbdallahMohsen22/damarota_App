part of 'story_interaction_cubit.dart';

enum StoryInteractionType { call, share, whatsapp }

abstract class StoryInteractionState {}

class StoryInteractionInitial extends StoryInteractionState {}

class StoryInteractionLoading extends StoryInteractionState {
  final StoryInteractionType type;

  StoryInteractionLoading(this.type);
}

class StoryInteractionSuccess extends StoryInteractionState {
  final StoryInteractionType type;
  final String message;

  StoryInteractionSuccess(this.type, this.message);
}

class StoryInteractionError extends StoryInteractionState {
  final StoryInteractionType type;
  final String error;

  StoryInteractionError(this.type, this.error);
}
