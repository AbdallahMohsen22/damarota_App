import 'package:bloc/bloc.dart';
import 'package:damarota_new/features/post/model/post_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../../../../../core/networking/api_constants.dart';
import '../../../../../../../../core/shared_constants.dart';
import '../../../../../../../filtering_sorting/sort_filter_variable.dart';
part 'search_price_state.dart';

class SearchPriceCubit extends Cubit<SearchPriceState> {
  SearchPriceCubit() : super(SearchPriceInitial());

  final Dio _dio = Dio();
  List<Post> _previewPosts = [];
  List<Post> _resultsPosts = [];

  Future<void> searchPostsByPrice({
    required double minPrice,
    required double maxPrice,
    required String userId,
    required String businessGate,
    required String conditionMotor,
    bool isPreview = false,
    List<String>? rentTypes,
  }) async {
    emit(SearchPriceLoading());
    final effectiveUserId = userId.trim().isNotEmpty ? userId : guestUserId;

    List<Post> allPosts = [];
    String? lastId;
    bool hasMore = true;
    int pageCount = 0;

    try {
      while (hasMore && pageCount < 10) {
        // limit to 10 pages = 200 results
        final queryParameters = {
          'minPrice': minPrice,
          'maxPrice': maxPrice,
          'UserId': effectiveUserId,
          'businessGate': businessGate,
          'conditionMotor': conditionMotor,
          'SortMainCat': sortMiancat,
          'SortSubCat': sortSubcat,
          'pageSize': 20, // Backend ignores this, always returns 20
        };

        // Add lastId for pagination (cursor-based)
        if (lastId != null) {
          queryParameters['lastId'] = lastId;
        }

        final response = await _dio.get(
          '${ApiConstants.apiBaseUrl}Search/SearchInPostsUsingPrice',
          queryParameters: queryParameters,
        );

        if (response.statusCode == 200) {
          List<Post> posts = [];

          try {
            if (response.data is Map && response.data['result'] != null) {
              posts = (response.data['result'] as List)
                  .map((e) => Post.fromJson(e))
                  .toList();
            } else {
              final ListPost listPost = ListPost.fromJson(response.data);
              posts = listPost.result ?? [];
            }
          } catch (e) {
            final ListPost listPost = ListPost.fromJson(response.data);
            posts = listPost.result ?? [];
          }

          allPosts.addAll(posts);

          // Check pagination
          final pagination =
              response.data['pagination'] as Map<String, dynamic>?;
          hasMore = pagination?['hasMore'] ?? false;
          lastId = pagination?['lastId']?.toString();

          pageCount++;

          print(
            '✅ Fetched ${posts.length} posts (total: ${allPosts.length}, hasMore: $hasMore)',
          );
        } else {
          hasMore = false; // Stop pagination on error
        }
      }

      if (isPreview) {
        _previewPosts = allPosts;
        emit(SearchPricePreviewLoaded(_previewPosts));
      } else {
        _resultsPosts = allPosts;
        emit(SearchPriceSuccess(_resultsPosts));
      }
    } on DioException catch (e) {
      emit(SearchPriceError(e.message ?? ApiErrors.defaultError));
    } catch (e) {
      emit(SearchPriceError(ApiErrors.defaultError));
    }
  }

  int get previewCount => _previewPosts.length;

  // 🔽 FIX (Show Results re-running the API): the debounced preview call
  // that fires whenever the price range / rent type changes already fetches
  // the exact matching posts — there was previously no way for the UI to
  // read them back out, so "Show Results" had no choice but to call
  // searchPostsByPrice a second time (with isPreview: false) just to get a
  // list to pop the sheet with. Exposing the already-fetched list lets the
  // UI reuse it directly instead of re-hitting the API.
  List<Post> get previewPosts => _previewPosts;
}
