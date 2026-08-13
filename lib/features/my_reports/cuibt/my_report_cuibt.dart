// lib/features/my_reports/cuibt/report_cuibt.dart
import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/my_reports/model/report_model.dart';
import 'package:dio/dio.dart';
import '../../../core/app_cache_service.dart';
import 'my_report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  ReportCubit() : super(ReportInitial());

  final Dio _dio = Dio();

  Future<void> getReports(String userId) async {
    final cacheKey = AppCacheService.reportsKey(userId);

    // Step 1: load from cache instantly
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        final reports = list
            .map((e) => Report.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(ReportSuccess(reports));
        hadCache = true;
        print('✅ [Reports] Loaded ${reports.length} from cache');
      } catch (e) {
        print('⚠️ [Reports] Cache parse error: $e');
      }
    } else {
      emit(ReportLoading());
    }

    // Step 2: API in background
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Admin/GetAllMyReport?userId=$userId',
      );

      final reports = (response.data['getMyReport'] as List)
          .map((json) => Report.fromJson(json))
          .toList();

      await AppCacheService.saveJson(
        cacheKey,
        reports.map((r) => r.toJson()).toList(),
      );

      emit(ReportSuccess(reports));
      print('✅ [Reports] API refreshed: ${reports.length}');
    } catch (error) {
      print('⚠️ [Reports] API error: $error');
      if (!hadCache) {
        emit(ReportError('Failed to fetch reports. Please try again.'));
      }
    }
  }
}
