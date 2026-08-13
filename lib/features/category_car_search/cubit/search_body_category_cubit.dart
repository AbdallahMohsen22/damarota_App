import 'package:bloc/bloc.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
part 'search_body_category_state.dart';

class SearchBodyCategoryCubit extends Cubit<SearchBodyCategoryState> {
  SearchBodyCategoryCubit() : super(SearchBodyCategoryInitial());

  final Dio _dio = Dio();

  Future<void> searchPostsByBodyCategory({
    required String bodyCategory,
    required String userId,
    required String businessGate,
    required String conditionMotor,
  }) async {
    emit(SearchBodyCategoryLoading());
    final effectiveUserId = userId.trim().isNotEmpty ? userId : guestUserId;

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}SortAndFilter/SearchInPostsUsingBodyCategory',
        queryParameters: {
          'bodyCategory': bodyCategory,
          'UserId': effectiveUserId,
          'businessGate': businessGate,
          'conditionMotor': conditionMotor,
        },
      );

      if (response.statusCode == 200) {
        final ListPost listPost = ListPost.fromJson(response.data);
        emit(SearchBodyCategorySuccess(listPost.result ?? []));
      } else {
        emit(SearchBodyCategoryError(ApiErrors.defaultError));
      }
    } on DioException catch (e) {
      emit(SearchBodyCategoryError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(SearchBodyCategoryError(ApiErrors.defaultError));
    }
  }



  Future<void> fetchPostCountByBodyCategory({
    required String businessGate,
    required String conditionMotor,
  }) async {
    emit(SearchBodyCategoryLoading());

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}SortAndFilter/GetPostCountsByBodyCategory',
        queryParameters: {
          'businessGate': businessGate,
          'conditionMotor': conditionMotor,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, int> stats = (response.data['statistics'] as Map<String, dynamic>)
            .map((key, value) => MapEntry(key, int.tryParse(value.toString()) ?? 0));
        final int totalPosts = response.data['totalPosts'];

        emit(SearchBodyCategoryStatsSuccess(
          statistics: stats,
          totalPosts: totalPosts,
        ));
      } else {
        emit(SearchBodyCategoryError(ApiErrors.defaultError));
      }
    } on DioException catch (e) {
      emit(SearchBodyCategoryError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(SearchBodyCategoryError(ApiErrors.defaultError));
    }
  }

  Future<void> fetchPostCountByMotorWord({
    required String businessGate,
    required String conditionMotor,
    int? mainCategoryId,
    int? subCategoryId,
  }) async {
    emit(SearchMotorWordLoading());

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
        final Map<String, int> stats = (response.data['statistics'] as Map<String, dynamic>)
            .map((key, value) => MapEntry(key, int.tryParse(value.toString()) ?? 0));
        final int totalPosts = response.data['totalPosts'];

        // طباعة النتائج (لأغراض التحقق أثناء التطوير)
        print("Statistics:");
        stats.forEach((key, value) {
          print('$key: $value');
        });

        emit(SearchMotorWordStatsSuccess(
          statistics: stats,
          totalPosts: totalPosts,
        ));
      } else {
        emit(SearchMotorWordError(ApiErrors.defaultError));
      }
    } on DioException catch (e) {
      emit(SearchMotorWordError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(SearchMotorWordError(ApiErrors.defaultError));
    }
  }

  Future<void> searchPostsByBodyCategoriesWithFilters({
    required List<String> bodyCategories,
    required String userId,
    required String businessGate,
    required String conditionMotor,
    int? mainCategoryId,   // تم تغيير النوع إلى int?
    int? subCategoryId,    // تم تغيير النوع إلى int?
  }) async {
    emit(SearchBodyCategoryLoading());
    final effectiveUserId = userId.trim().isNotEmpty ? userId : guestUserId;

    try {
      final Map<String, dynamic> queryParams = {
        // Send as list so backend receives MototrWorld as an array
        'MototrWorld': bodyCategories,
        'UserId': effectiveUserId,
        'businessGate': businessGate,
        'conditionMotor': conditionMotor,
      };

      // إضافة mainCategoryId و subCategoryId فقط إذا كانت غير null
      if (mainCategoryId != null) {
        queryParams['mainCategoryId'] = mainCategoryId.toString(); // تحويل إلى String لتوافق Dio
      }

      if (subCategoryId != null) {
        queryParams['subCategoryId'] = subCategoryId.toString(); // تحويل إلى String لتوافق Dio
      }

      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}SortAndFilter/SearchInPostsUsingBodyCategory', // اسم النقطة الجديدة
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['result'] != null) {
        final ListPost listPost = ListPost.fromJson(response.data);
        emit(SearchBodyCategorySuccess(listPost.result ?? []));
      } else if (response.statusCode == 200 && response.data['result'] == null) {
        // تم العثور على استجابة ناجحة ولكن بدون نتائج
        emit(SearchBodyCategorySuccess([])); // إرسال قائمة فارغة
      } else {
        emit(SearchBodyCategoryError(ApiErrors.defaultError));
      }
    } on DioException catch (e) {
      emit(SearchBodyCategoryError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(SearchBodyCategoryError(ApiErrors.defaultError));
    }
  }


}
