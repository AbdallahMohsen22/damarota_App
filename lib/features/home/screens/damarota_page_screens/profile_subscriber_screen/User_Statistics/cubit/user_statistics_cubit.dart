// lib/features/.../user_statistics_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../../../core/app_cache_service.dart';
import '../../../../../../../../core/networking/api_constants.dart';

part 'user_statistics_state.dart';

class UserStatisticsCubit extends Cubit<UserStatisticsState> {
  final Dio _dio;

  UserStatisticsCubit(this._dio) : super(UserStatisticsInitial());

  Future<void> fetchUserStatistics(String userId) async {
    final cacheKey = AppCacheService.userStatisticsKey(userId);

    // Step 1: load from cache instantly
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final statistics = _parseStatistics(cached as Map<String, dynamic>);
        emit(UserStatisticsLoaded(statistics: statistics));
        hadCache = true;
        print('✅ [UserStatistics] Loaded from cache');
      } catch (e) {
        print('⚠️ [UserStatistics] Cache parse error: $e');
      }
    } else {
      emit(UserStatisticsLoading());
    }

    // Step 2: API in background
    try {
      final response = await _dio.get(
        "${ApiConstants.apiBaseUrl}Profile/GetUserStatistics",
        queryParameters: {'userId': userId},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['statistics'];
        await AppCacheService.saveJson(cacheKey, data as Map<String, dynamic>);
        final statistics = _parseStatistics(data);
        emit(UserStatisticsLoaded(statistics: statistics));
        print('✅ [UserStatistics] API refreshed');
      } else {
        if (!hadCache)
          emit(UserStatisticsError(message: "فشل في تحميل الإحصائيات"));
      }
    } catch (e, stacktrace) {
      print('⚠️ [UserStatistics] API error: $e');
      if (!hadCache)
        emit(UserStatisticsError(message: "حدث خطأ: ${e.toString()}"));
    }
  }

  UserStatistics _parseStatistics(Map<String, dynamic> data) {
    final postStats = PostStatistics(
      totalPosts: data['posts']['totalPosts'] ?? 0,
      totalCalls: data['posts']['totalCalls'] ?? 0,
      totalLikes: data['posts']['totalLikes'] ?? 0,
      totalSaves: data['posts']['totalSaves'] ?? 0,
      totalViews: data['posts']['totalViews'] ?? 0,
      totalShares: data['posts']['totalShares'] ?? 0,
      totalBeeps: data['posts']['totalBeebs'] ?? 0,
      totalSends: data['posts']['totalSends'] ?? 0,
      totalReports: data['posts']['totalReports'] ?? 0,
      totalSoldPosts: data['posts']['totalSoldPosts'] ?? 0,
      totalAllPosts: data['posts']['totalAllPosts'] ?? 0,
      totalCopies: data['posts']['totalCopies'] ?? 0,
    );
    final storyReelStats = StoryAndReelsStatistics(
      totalStoriesAndReels:
          data['storiesAndReels']['totalStoriesAndReels'] ?? 0,
      totalLikes: data['storiesAndReels']['totalLikes'] ?? 0,
      totalCalls: data['storiesAndReels']['totalCalls'] ?? 0,
      totalWhatsApp: data['storiesAndReels']['totalWhatsApp'] ?? 0,
      totalShares: data['storiesAndReels']['totalShares'] ?? 0,
      totalViews: data['storiesAndReels']['totalViews'] ?? 0,
      totalBeebs: data['storiesAndReels']['totalBeebs'] ?? 0,
    );
    return UserStatistics(posts: postStats, storiesAndReels: storyReelStats);
  }
}
