

import '../model/stories_model.dart';

abstract class StoriesState {}

class StoryViewed extends StoriesState {
  final int storyId;
  final int newViewCount;

  StoryViewed(this.storyId, this.newViewCount);
}

class StoriesInitial extends StoriesState {}
class StoriesLoading extends StoriesState {}
class StoriesLoaded extends StoriesState {
  final List<Story> stories;
  StoriesLoaded(this.stories);
}
class StoriesDeletedSuccess extends StoriesState {
  final List<Story> stories; // أضف هذه الخاصية

  StoriesDeletedSuccess(this.stories); // عدل المُنشئ
}

class StoriesDeletecomplete extends StoriesState {}

class StoriesError extends StoriesState {
  final String message;

  StoriesError(this.message);
}
class GetSubCategoryIdSuccess extends StoriesState {
  final int subCategoryId;
  GetSubCategoryIdSuccess(this.subCategoryId);
}

class GetSubCategoryIdError extends StoriesState {
  final String error;
  GetSubCategoryIdError(this.error);
}

class GetSubCategoryIdLoading extends StoriesState {}
class StoriesDeleting extends StoriesState {}

class AddStoriesInitial extends StoriesState {}
class AddStoriesLoading extends StoriesState {}
class AddStoriesSuccess extends StoriesState {
}

class AddStoriesError extends StoriesState {
  final String message;

  AddStoriesError(this.message);
}

class EditStoryLoading extends StoriesState {}
class EditStorySuccess extends StoriesState {}
class EditStoryError extends StoriesState {
  final String message;
  EditStoryError(this.message);
}