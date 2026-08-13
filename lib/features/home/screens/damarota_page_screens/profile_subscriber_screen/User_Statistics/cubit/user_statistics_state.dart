part of 'user_statistics_cubit.dart';

abstract class UserStatisticsState {}

class UserStatisticsInitial extends UserStatisticsState {}

class UserStatisticsLoading extends UserStatisticsState {}

class UserStatisticsLoaded extends UserStatisticsState {
  final UserStatistics statistics;

  UserStatisticsLoaded({required this.statistics});
}

class UserStatisticsError extends UserStatisticsState {
  final String message;

  UserStatisticsError({required this.message});
}

// --- Data Models ---

class UserStatistics {
  final PostStatistics posts;
  final StoryAndReelsStatistics storiesAndReels;

  UserStatistics({
    required this.posts,
    required this.storiesAndReels,
  });
}

class PostStatistics {

  final int totalPosts;
  final int totalCalls;
  final int totalLikes;
  final int totalSaves;
  final int totalViews;
  final int totalShares;
  final int totalBeeps;
  final int totalSends;
  final int totalReports;
  final int totalSoldPosts;
  final int totalAllPosts;
  final int totalCopies;




  PostStatistics({
    required this.totalPosts,
    required this.totalCalls,
    required this.totalLikes,
    required this.totalSaves,
    required this.totalViews,
    required this.totalShares,
    required this.totalBeeps,
    required this.totalSends,
    required this.totalReports,
    required this.totalSoldPosts,
    required this.totalAllPosts,
    required this.totalCopies,

  });

  //int get availablePosts => totalPosts - totalSoldPosts;

}

class StoryAndReelsStatistics {
  final int totalStoriesAndReels;
  final int totalLikes;
  final int totalCalls;
  final int totalWhatsApp;
  final int totalShares;
  final int totalViews;
  final int totalBeebs;


  StoryAndReelsStatistics({
    required this.totalStoriesAndReels,
    required this.totalLikes,
    required this.totalCalls,
    required this.totalWhatsApp,
    required this.totalShares,
    required this.totalViews,
    required this.totalBeebs,
  });
}