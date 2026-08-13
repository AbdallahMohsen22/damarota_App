part of 'reel_interaction_cubit.dart';

enum ReelInteractionType { call, share, whatsapp }

abstract class ReelInteractionState {}

class ReelInteractionInitial extends ReelInteractionState {}

class ReelInteractionLoading extends ReelInteractionState {
  final ReelInteractionType type;

  ReelInteractionLoading(this.type);
}

class ReelInteractionSuccess extends ReelInteractionState {
  final ReelInteractionType type;
  final String message;

  ReelInteractionSuccess(this.type, this.message);
}

class ReelInteractionError extends ReelInteractionState {
  final ReelInteractionType type;
  final String error;

  ReelInteractionError(this.type, this.error);
}
