import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/main_category/model/category_model.dart';
import 'package:dio/dio.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/networking/api_error_handler.dart';
import '../../sub_categories/model/sub_categories_model.dart';
import 'main_category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit() : super(CategoryInitial());

  final Dio _dio = Dio();

  // ─────────────────────────────────────────────────────────────────────────
  // fetchCategories  –  Stale-While-Revalidate
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> fetchCategories() async {
    const cacheKey = AppCacheService.categoriesKey;

    // ── الخطوة 1: Cache فوري ────────────────────────────────────────────
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final categories = _parseCategories(cached);
        final countPosts = categories.fold<int>(0, (sum, c) => sum + c.count);
        emit(CategoryLoaded(categories, countPosts));
        hadCache = true;
        print(
            '✅ [Categories] Loaded ${categories.length} from cache instantly');
      } catch (e) {
        print('⚠️ [Categories] Cache parse error: $e');
      }
    } else {
      emit(CategoryLoading());
    }

    // ── الخطوة 2: API في الخلفية ─────────────────────────────────────────
    try {
      final url = '${ApiConstants.baseUrl}/MainCategory';
      final response = await _dio.get(url);
      final dynamic data = response.data;

      late final List<Category> categories;
      int countPosts = 0;

      if (data is List) {
        categories = _parseCategories(data);
        countPosts = categories.fold<int>(0, (sum, c) => sum + c.count);
      } else if (data is Map<String, dynamic>) {
        final dynamic list =
            data['categories'] ?? data['result'] ?? data['data'];
        categories = list is List ? _parseCategories(list) : <Category>[];
        countPosts = (data['countPosts'] is int)
            ? data['countPosts'] as int
            : categories.fold<int>(0, (sum, c) => sum + c.count);
      } else {
        categories = <Category>[];
      }

      // حفظ في Cache (المصفوفة الخام)
      await AppCacheService.saveJson(
          cacheKey, data is List ? data : data['categories'] ?? data);

      emit(CategoryLoaded(categories, countPosts));
      print('✅ [Categories] API refreshed: ${categories.length} categories');
    } on DioException catch (e) {
      print('⚠️ [Categories] DioException: ${e.type} - ${e.message}');
      if (!hadCache) {
        String errorMessage = ResponseMessage.NO_INTERNET_CONNECTION;
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          errorMessage = ResponseMessage.CONNECT_TIMEOUT;
        } else if (e.response != null) {
          errorMessage = e.response?.data?['message'] ??
              e.response?.statusMessage ??
              'Error: ${e.response?.statusCode}';
        }
        emit(CategoryError(errorMessage));
      }
    } catch (error) {
      print('⚠️ [Categories] General error: $error');
      if (!hadCache) {
        emit(CategoryError('Failed to load categories: ${error.toString()}'));
      }
    }
  }

  List<Category> _parseCategories(dynamic list) {
    if (list is! List) return [];
    return list
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // بدون تغيير
  void fetchSubcategories(int categoryId) async {
    emit(SubCategoryLoading());
    try {
      final url =
          '${ApiConstants.apiBaseUrl}MainCategory/GetAllSubCategory?id=$categoryId';
      final response = await _dio.get(url);
      final rawDataList = response.data as List;
      final subcategories =
          rawDataList.map((json) => Subcategory.fromJson(json)).toList();
      emit(SubCategoryLoaded(subcategories));
    } on DioException catch (e) {
      String errorMessage = 'Failed to load subcategories';
      if (e.type == DioExceptionType.connectionError) {
        errorMessage = ResponseMessage.NO_INTERNET_CONNECTION;
      } else if (e.response != null) {
        errorMessage = e.response?.data?['message'] ??
            e.response?.statusMessage ??
            'Error: ${e.response?.statusCode}';
      } else {
        errorMessage = e.message ?? errorMessage;
      }
      emit(SubCategoryError(errorMessage));
    } catch (error) {
      emit(SubCategoryError(
          'Failed to load subcategories: ${error.toString()}'));
    }
  }
}
