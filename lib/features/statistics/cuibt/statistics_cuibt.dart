import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app_cache_service.dart';
import '../../../core/shared_constants.dart';
import '../model/statistics_model.dart';

class StatisticsState {}

class StatisticsInitial extends StatisticsState {}

class StatisticsLoading extends StatisticsState {}

class StatisticsLoaded extends StatisticsState {
  Statistics statistics = Statistics();
  StatisticsLoaded(this.statistics);
}

class StatisticsError extends StatisticsState {
  final String error;
  StatisticsError(this.error);
}

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit() : super(StatisticsInitial());

  static StatisticsCubit get(context) => BlocProvider.of(context);
  final Dio _dio = Dio();

  static String _cacheKey(String userId) => 'statistics_$userId';

  Future<void> fetchStatistics(String userId) async {
    final cacheKey = _cacheKey(userId);

    // ── Step 1: Load from cache instantly ──────────────────────
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final map = cached is List && cached.isNotEmpty
            ? cached.first as Map<String, dynamic>
            : cached is Map<String, dynamic>
                ? cached
                : <String, dynamic>{};
        emit(StatisticsLoaded(Statistics.fromJson(map)));
        hadCache = true;
        print('✅ [Statistics] Loaded from cache instantly');
      } catch (e) {
        print('⚠️ [Statistics] Cache parse error: $e');
      }
    } else {
      emit(StatisticsLoading());
    }

    // ── Step 2: Refresh from API in background ──────────────────
    try {
      final response = await _dio.get(
        "${ApiConstants.apiBaseUrl}Statistics/AllStatistics",
        queryParameters: {'userId': userId},
      );

      final data = response.data;
      final map = data is List && data.isNotEmpty
          ? data.first as Map<String, dynamic>
          : data is Map<String, dynamic>
              ? data
              : <String, dynamic>{};

      await AppCacheService.saveJson(cacheKey, map);
      emit(StatisticsLoaded(Statistics.fromJson(map)));
      print('✅ [Statistics] API refreshed');
    } catch (e) {
      print('⚠️ [Statistics] API error: $e');
      if (!hadCache) {
        emit(StatisticsError(e.toString()));
      }
    }
  }

  // ✅ Clear cache on logout
  static Future<void> clearCache(String userId) async {
    await AppCacheService.clear(_cacheKey(userId));
  }
}
