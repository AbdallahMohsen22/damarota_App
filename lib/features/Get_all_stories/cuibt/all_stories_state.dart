import '../../stories/model/stories_model.dart';

abstract class AllStoriesState {}

class StoriesInitial extends AllStoriesState {}

class StoriesLoading extends AllStoriesState {}

class StoriesLoaded extends AllStoriesState {
  final List<Story> stories;
  StoriesLoaded(this.stories);
}

class StoriesError extends AllStoriesState {
  final String message;
  StoriesError(this.message);
}

class StoryViewed extends AllStoriesState {
  final int storyId;
  final int newViewCount;

  StoryViewed(this.storyId, this.newViewCount);
}
