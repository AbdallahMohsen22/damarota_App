import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/posts/cuibt/post_error_codes.dart';
import 'package:damarota_new/features/posts/cuibt/post_state.dart';
import 'package:dio/dio.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/helpers/refresh_manager.dart';
import '../../../core/networking/api_constants.dart';
import '../../post/model/post_model.dart';

class PostCubit extends Cubit<PostState> {
  final Dio _dio;

  PostCubit(this._dio) : super(PostInitial());
  List<Post>? postList = [];

  void _emitIfOpen(PostState state) {
    if (!isClosed) emit(state);
  }

  void removePostById(int postId) {
    if (state is PostLoaded) {
      final currentPosts = List<Post>.from((state as PostLoaded).posts);
      currentPosts.removeWhere((post) => post.post?.id == postId);
      emit(PostLoaded(currentPosts));
    }
  }

  void updatePost(Post updatedPost) {
    if (state is PostLoaded) {
      final posts = List<Post>.from((state as PostLoaded).posts);
      final index = posts.indexWhere((p) => p.post?.id == updatedPost.post?.id);
      if (index != -1) {
        posts[index] = updatedPost;
        _emitIfOpen(PostLoaded(posts));
      }
    }
  }

  // ── fetchPosts: cache last 10 posts, never auto-clear ──────
  Future<void> fetchPosts(String userId) async {
    final cacheKey = AppCacheService.postsKey(userId);

    // Step 1: load up to 10 cached posts instantly
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        postList = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _emitIfOpen(PostLoaded(postList!));
        hadCache = true;
        print('✅ [Posts] Loaded ${postList!.length} from cache instantly');
      } catch (e) {
        print('⚠️ [Posts] Cache parse error: $e');
      }
    } else {
      _emitIfOpen(PostLoading());
    }

    // Step 2: API in background
    try {
      var headers = {
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Content-Type': 'application/json',
      };
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyPosts',
        queryParameters: {'UserId': userId},
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['posts'];
        List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
          data,
        );
        postList = mapList.map((json) => Post.fromJson(json)).toList();

        // Save only last 10 to cache (never auto-clear)
        final toCache = postList!.take(10).toList();
        await AppCacheService.saveJson(
          cacheKey,
          toCache.map((p) => p.toJson()).toList(),
        );

        _emitIfOpen(PostLoaded(postList!));
        print('✅ [Posts] API refreshed: ${postList!.length} posts');
      } else {
        if (!hadCache) {
          _emitIfOpen(
            PostError(
              PostErrorCodes.fetchPostsFailed,
              detail: '${response.statusCode}',
            ),
          );
        }
      }
    } catch (error, s) {
      print('⚠️ [Posts] API error: $error');
      if (!hadCache) {
        if (error is DioException) {
          _emitIfOpen(
            PostError(
              PostErrorCodes.fetchPostsFailed,
              detail: '${error.response?.data ?? error.message}',
            ),
          );
        } else {
          _emitIfOpen(
            PostError(
              PostErrorCodes.fetchPostsUnexpected,
              detail: error.toString(),
            ),
          );
        }
      }
    }
  }

  // ── fetchSavedPosts (cache last 10) ────────────────────────
  Future<void> fetchSavedPosts(String userId) async {
    final cacheKey = 'saved_posts_$userId';

    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        postList = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _emitIfOpen(PostLoaded(postList!));
        hadCache = true;
        print('✅ [SavedPosts] Loaded ${postList!.length} from cache');
      } catch (e) {
        print('⚠️ [SavedPosts] Cache parse error: $e');
      }
    } else {
      _emitIfOpen(PostLoading());
    }

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMySavePosts',
        queryParameters: {'UserId': userId},
        options: Options(
          headers: {ApiConstants.tokenTitle: ApiConstants.tokenBody},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        List<Post> allSavedPosts = [];

        if (data['savedPosts'] != null && data['savedPosts'] is List) {
          allSavedPosts.addAll(
            (data['savedPosts'] as List).whereType<Map<String, dynamic>>().map(
              (json) => Post.fromJson(json),
            ),
          );
        }
        if (data['savedPlatPosts'] != null && data['savedPlatPosts'] is List) {
          allSavedPosts.addAll(
            (data['savedPlatPosts'] as List)
                .whereType<Map<String, dynamic>>()
                .map((json) => Post.fromJson(json)),
          );
        }

        postList = allSavedPosts;
        final toCache = postList!.take(10).toList();
        await AppCacheService.saveJson(
          cacheKey,
          toCache.map((p) => p.toJson()).toList(),
        );

        _emitIfOpen(PostLoaded(postList!));
      } else {
        if (!hadCache) {
          _emitIfOpen(PostError(PostErrorCodes.savedPostsFailed));
        }
      }
    } on DioException catch (e) {
      if (!hadCache) {
        _emitIfOpen(PostError(PostErrorCodes.savedPostsNetworkError));
      }
    } catch (e, s) {
      if (!hadCache) {
        _emitIfOpen(PostError(PostErrorCodes.savedPostsUnexpected));
      }
    }
  }

  // ── fetchLikedPosts ────────────────────────────────────────
  Future<void> fetchLikedPosts(String userId) async {
    final cacheKey = 'liked_posts_$userId';
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        postList = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _emitIfOpen(PostLoaded(postList!));
        hadCache = true;
      } catch (e) {
        print('⚠️ [LikedPosts] Cache parse error: $e');
      }
    } else {
      _emitIfOpen(PostLoading());
    }

    try {
      var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllLikePosts?userid=$userId',
        options: Options(headers: headers),
      );
      final data = response.data['posts'];
      List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
        data,
      );
      postList = mapList.map((json) => Post.fromJson(json)).toList();

      final toCache = postList!.take(10).toList();
      await AppCacheService.saveJson(
        cacheKey,
        toCache.map((p) => p.toJson()).toList(),
      );

      _emitIfOpen(PostLoaded(postList!));
    } catch (error) {
      if (!hadCache) {
        _emitIfOpen(PostError(PostErrorCodes.likedPostsFailed));
      }
      logger.e("Error fetching liked posts: $error", error: error);
    }
  }

  // ── fetchSoldPosts ─────────────────────────────────────────
  Future<void> fetchSoldPosts(String userId) async {
    final cacheKey = AppCacheService.soldPostsKey(userId);
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        postList = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _emitIfOpen(PostLoaded(postList!));
        hadCache = true;
      } catch (e) {
        print('⚠️ [SoldPosts] Cache parse error: $e');
      }
    } else {
      _emitIfOpen(PostLoading());
    }

    var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
    try {
      final value = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyPostsSold',
        queryParameters: {"UserId": userId},
        options: Options(headers: headers),
      );
      if (value.statusCode == 200) {
        final data = value.data['posts'];
        List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
          data,
        );
        postList = mapList.map((json) => Post.fromJson(json)).toList();

        final toCache = postList!.take(10).toList();
        await AppCacheService.saveJson(
          cacheKey,
          toCache.map((p) => p.toJson()).toList(),
        );

        _emitIfOpen(PostLoaded(postList!));
      } else {
        if (!hadCache) {
          _emitIfOpen(PostError(PostErrorCodes.soldPostsFailed));
        }
      }
    } catch (e, s) {
      if (!hadCache) {
        _emitIfOpen(PostError(PostErrorCodes.soldPostsUnexpected));
      }
    }
  }

  // ── fetchTodayMotorsPosts (cache last 10) ─────────────────
  Future<void> fetchTodayMotorsPosts(String userId) async {
    final cacheKey = 'today_motors_$userId';
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        postList = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        if (postList!.isNotEmpty) {
          _emitIfOpen(PostLoaded(postList!));
          hadCache = true;
          print('✅ [TodayMotors] Loaded ${postList!.length} from cache');
        }
      } catch (e) {
        print('⚠️ [TodayMotors] Cache parse error: $e');
      }
    }

    if (!hadCache) {
      _emitIfOpen(PostLoading());
    }

    try {
      var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyTodayMotor?userId=$userId',
        options: Options(headers: headers),
      );
      if (response.statusCode == 200) {
        final data = response.data['posts'];
        if (data != null && data.isNotEmpty) {
          List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
            data,
          );
          postList = mapList.map((json) => Post.fromJson(json)).toList();

          // Save to cache
          final toCache = postList!.take(10).toList();
          await AppCacheService.saveJson(
            cacheKey,
            toCache.map((p) => p.toJson()).toList(),
          );

          _emitIfOpen(PostLoaded(postList!));
          print('✅ [TodayMotors] API refreshed: ${postList!.length}');
        } else {
          // API returned empty — only show empty if we have no cache
          if (!hadCache) {
            _emitIfOpen(PostEmpty(PostErrorCodes.todayMotorsEmpty));
          }
        }
      } else {
        if (!hadCache) {
          _emitIfOpen(
            PostError(
              PostErrorCodes.fetchPostsFailed,
              detail: '${response.statusCode}',
            ),
          );
        }
      }
    } catch (error) {
      print('⚠️ [TodayMotors] API error: $error');
      // If no cache AND no internet → show empty state, NOT error
      // (better UX than showing an error message for turbos tab)
      if (!hadCache) {
        _emitIfOpen(PostEmpty(PostErrorCodes.todayMotorsOffline));
      }
    }
  }

  Future MakeFeature({required int postId}) async {
    _emitIfOpen(FeatureLoading());
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.featurePosts}$postId',
        queryParameters: {'Numberday': 1},
      );
      if (response.statusCode == 200) {
        logger.t('${response.data['messages']}');
        await RefreshManager.setLastRefresh(postId, prefix: 'feature_');
        _emitIfOpen(FeatureSuccess(msg: response.data['messages']));
      } else {
        _emitIfOpen(FeatureFailed(code: PostErrorCodes.featureFailed));
      }
    } catch (e, stackTracer) {
      logger.e('Error featuring post: $e');
      _emitIfOpen(FeatureFailed(code: PostErrorCodes.featureUnexpected));
    }
  }

  Future Refreshpost({required int postId}) async {
    final canRefresh = await RefreshManager.canRefresh(postId);
    if (!canRefresh) {
      _emitIfOpen(RefreshFailed(code: PostErrorCodes.refreshOnce24h));
      return;
    }
    _emitIfOpen(RefreshLoading());
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.refreshPosts}$postId',
      );
      if (response.statusCode == 200) {
        logger.t('${response.data['messages']}');
        await RefreshManager.setLastRefresh(postId);
        _emitIfOpen(RefreshSuccess(msg: response.data['messages']));
      } else {
        _emitIfOpen(RefreshFailed(code: PostErrorCodes.refreshFailed));
      }
    } catch (e, stackTracer) {
      logger.e('Error refreshing post: $e');
      _emitIfOpen(RefreshFailed(code: PostErrorCodes.refreshFailed));
    }
  }
}
