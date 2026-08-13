

import '../model/reels_model.dart';

abstract class ReelsState {}

class ReelsInitial extends ReelsState {}
class ReelsLoading extends ReelsState {}
class ReelsLoaded extends ReelsState {
  final List<Reel> reels;
  ReelsLoaded(this.reels);
}
class ReelViewed extends ReelsState {
  final int reelId;
  final int newViewCount;

  ReelViewed(this.reelId,  this.newViewCount);
}
class ReelsError extends ReelsState {
  final String message;

  ReelsError(this.message);
}
class GetSubCategoryIdSuccess extends ReelsState {
  final int subCategoryId;
  GetSubCategoryIdSuccess(this.subCategoryId);
}

class GetSubCategoryIdError extends ReelsState {
  final String error;
  GetSubCategoryIdError(this.error);
}

class GetSubCategoryIdLoading extends ReelsState {}


class AddReelsInitial extends ReelsState {}
class AddReelsLoading extends ReelsState {}
class AddReelsSuccess extends ReelsState {
}

class AddReelsError extends ReelsState {
  final String message;

  AddReelsError(this.message);
}

class ReelsDeleting extends ReelsState {}


abstract class EditReelState extends ReelsState {}

class EditReelInitial extends EditReelState {
  @override
  List<Object?> get props => [];
}

class EditReelLoading extends EditReelState {
  @override
  List<Object?> get props => [];
}

class EditReelSuccess extends EditReelState {
  @override
  List<Object?> get props => [];
}

class EditReelError extends EditReelState {
  final String message;

  EditReelError(this.message);

  @override
  List<Object?> get props => [message];
}
class UpdateEditVideoState extends ReelsState {}
