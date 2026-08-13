import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_cache_service.dart';
import '../../../../core/networking/api_constants.dart';
import 'Userevaluation_state.dart';

import 'package:bloc/bloc.dart';

class UserEvaluationCubit extends Cubit<UserEvaluationState> {
  UserEvaluationCubit() : super(UserEvaluationInitial());

  final Dio _dio = Dio();
  final String baseUrl = "${ApiConstants.apiBaseUrl}Auth";

  /// جلب تقييم المستخدم حسب UserId (string)
  Future<void> fetchEvaluationByUserId(String userId) async {
    const cacheKey = 'user_evaluation';

    // Step 1: load from cache instantly
    final cached = await AppCacheService.getJson(cacheKey);
    if (cached != null) {
      try {
        final eval = cached as int;
        emit(UserEvaluationLoaded(eval));
      } catch (_) {}
    }

    // Step 2: refresh from API
    try {
      final response = await _dio.get(
        '$baseUrl/GetOneEvaluation/$userId',
        options: Options(headers: {
          ApiConstants.tokenTitle: ApiConstants.tokenBody,
          'Content-Type': 'application/json',
        }),
      );
      if (response.statusCode == 200 && response.data != null) {
        final evalValue = (response.data['evaluations'] as int?) ?? 0;
        await AppCacheService.saveJson(cacheKey, evalValue);
        emit(UserEvaluationLoaded(evalValue));
      }
    } catch (e) {
      if (cached == null) emit(UserEvaluationLoaded(0));
    }
  }

  static Future<void> clearCache() async {
    await AppCacheService.clear('user_evaluation');
  }

  /// إضافة تقييم جديد بناءً على UserId (string)
  Future<void> addOrUpdateEvaluation(String userId, int evaluation) async {
    emit(UserEvaluationLoading());

    try {
      final response = await _dio.post(
        '$baseUrl/AddOrUpdateEvaluation',
        data: FormData.fromMap({
          'UserId': userId,
          'Evaluations': evaluation,
        }),
        options: Options(headers: {
          'accept': '*/*',
          'Content-Type': 'multipart/form-data',
        }),
      );

      if (response.statusCode == 200) {
        final returnedEval = response.data['evaluations'];
        emit(UserEvaluationLoaded(returnedEval));
      } else {
        final errorMessage = response.data['Message'] ?? 'فشل في إرسال التقييم';
        emit(UserEvaluationError(errorMessage));
      }
    } catch (e) {
      emit(UserEvaluationError("خطأ أثناء إرسال التقييم: ${e.toString()}"));
    }
  }

  /// تعديل تقييم موجود بناءً على UserId (string)
  Future<void> updateEvaluation(String userId, int evaluation) async {
    emit(UserEvaluationLoading());
    try {
      final response = await _dio.put(
        '$baseUrl/UpdateEvaluation',
        data: {
          'userId': userId,
          'evaluations': evaluation,
        },
        options: Options(headers: {
          ApiConstants.tokenTitle: ApiConstants.tokenBody,
          'Content-Type': 'application/json', // ✅ JSON هنا
        }),
      );

      if (response.statusCode == 200) {
        emit(UserEvaluationLoaded(evaluation));
      } else {
        emit(UserEvaluationError("فشل في تعديل التقييم"));
      }
    } catch (e) {
      emit(UserEvaluationError("خطأ أثناء تعديل التقييم: ${e.toString()}"));
    }
  }
}
