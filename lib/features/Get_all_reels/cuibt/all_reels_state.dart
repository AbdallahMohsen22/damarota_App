

import '../../reels/model/reels_model.dart';

abstract class AllReelsState {}

class ReelsInitial extends AllReelsState {}
class ReelsLoading extends AllReelsState {}
class ReelsLoaded extends AllReelsState {
  final List<Reel> reels;
  ReelsLoaded(this.reels);
}

class ReelsError extends AllReelsState {
  final String message;

  ReelsError(this.message);
}
class ReelViewed extends AllReelsState {
  final int reelId;
  final int newViewCount;

  ReelViewed(this.reelId,  this.newViewCount);
}

class ReelUpdated extends AllReelsState {
  final Reel updatedReel;
  ReelUpdated(this.updatedReel);
}