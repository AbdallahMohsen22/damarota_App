import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:logger/logger.dart';
import '../../../../../../../core/networking/api_constants.dart';

part 'categorycar_state.dart';

class CategoryCarAddCubit extends Cubit<CategoryCarState> {
  CategoryCarAddCubit() : super(CategoryCarInitial());

  final Dio _dio = Dio();
  final logger = Logger();

  Future<void> fetchPostCountByMotorWord({
    required String businessGate,
    required String conditionMotor,
    int? mainCategoryId,
    int? subCategoryId,
  }) async {
    emit(CategoryCarLoading());

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}SortAndFilter/GetPostCountsByMotorWord',
        queryParameters: {
          'businessGate': businessGate,
          'conditionMotor': conditionMotor,
          if (mainCategoryId != null) 'mainCategoryId': mainCategoryId,
          if (subCategoryId != null) 'subCategoryId': subCategoryId,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, int> stats =
            (response.data['statistics'] as Map<String, dynamic>).map(
                (key, value) =>
                    MapEntry(key, int.tryParse(value.toString()) ?? 0));
        final int totalPosts = response.data['totalPosts'];

        // طباعة النتائج (لأغراض التحقق أثناء التطوير)
        stats.forEach((key, value) {
          logger.i('Statistics: $stats');
        });

        emit(CategoryCarStatsSuccess(
          statistics: stats,
          totalPosts: totalPosts,
        ));
      } else {
        emit(CategoryCarStatsError(ApiErrors.defaultError));
      }
    } on DioException catch (e) {
      emit(CategoryCarStatsError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(CategoryCarStatsError(ApiErrors.defaultError));
    }
  }
}
