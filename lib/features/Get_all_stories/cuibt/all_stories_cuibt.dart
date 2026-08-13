// lib/features/Get_all_stories/cuibt/all_stories_cuibt.dart
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../like_on_reels_story/cuibt/reel_interaction/reel_reaction_type.dart';
import 'all_stories_state.dart';
import '../../stories/model/stories_model.dart';

class AllStoriesCubit extends Cubit<AllStoriesState> {
  final Dio _dio;

  AllStoriesCubit(this._dio) : super(StoriesInitial());

  static AllStoriesCubit get(context) => BlocProvider.of(context);

  final ScrollController scrollController = ScrollController();

  static int refreshVersion = 0;

  // In-memory cache (fast path, no disk hit)
  final Map<String, List<Story>> _storiesCache = {};

  // ─── NEW: client-side 24h validity filter ───────────────────────
  // The backend eventually deletes stories older than 24h, but that
  // job doesn't run instantly. Any cache layer (memory or disk) can
  // therefore hand back a story that's already expired. We re-check
  // the real age every time we emit, so a stale cache entry can never
  // reach the UI as a tappable tile.
  List<Story> _onlyValid(List<Story> stories) {
    final now = DateTime.now();
    return stories.where((s) {
      // Same +4h adjustment used elsewhere in the app (timeAgo helpers)
      // so "valid" lines up with what's actually displayed as age.
      final created = s.story.createdAt.subtract(const Duration(hours: -4));
      return now.difference(created).inHours < 24;
    }).toList();
  }

  // Future<void> fetchStories({
  //   required int catId,
  //   required String? gate,
  //   String? condition,
  //   int page = 1,
  //   int pageSize = 10,
  //   bool forceRefresh = false,
  // }) async {
  //   final key = '${catId}_${gate}_${condition ?? ''}_${page}_$pageSize';
  //   final diskKey = AppCacheService.allStoriesKey(key);

  //   // ── Step 1: in-memory hit ────────────────────────────────
  //   if (!forceRefresh && _storiesCache.containsKey(key)) {
  //     if (!isClosed) emit(StoriesLoaded(_onlyValid(_storiesCache[key]!)));
  //     // still refresh in background silently
  //     _refreshFromApi(
  //       key: key,
  //       diskKey: diskKey,
  //       catId: catId,
  //       gate: gate ?? '',
  //       condition: condition,
  //       page: page,
  //       pageSize: pageSize,
  //     );
  //     return;
  //   }

  //   // ── Step 2: disk cache (24h TTL) ─────────────────────────
  //   bool hadCache = false;
  //   if (!forceRefresh) {
  //     final cached = await AppCacheService.getJsonIfFresh(diskKey);
  //     if (cached != null) {
  //       try {
  //         final data = StoryResponse.fromJson({'story': cached});
  //         final reversed = data.story.reversed.toList();
  //         _storiesCache[key] = reversed; // store raw; filter happens on read
  //         if (!isClosed) emit(StoriesLoaded(_onlyValid(reversed)));
  //         hadCache = true;
  //         print('✅ [AllStories] Loaded ${reversed.length} from disk cache');
  //       } catch (e) {
  //         print('⚠️ [AllStories] Disk cache parse error: $e');
  //       }
  //     }
  //   }

  //   if (!hadCache) {
  //     if (!isClosed) emit(StoriesLoading());
  //   }

  //   // ── Step 3: API ──────────────────────────────────────────
  //   await _refreshFromApi(
  //     key: key,
  //     diskKey: diskKey,
  //     catId: catId,
  //     gate: gate ?? '',
  //     condition: condition,
  //     page: page,
  //     pageSize: pageSize,
  //     hadCache: hadCache,
  //   );
  // }

  Future<void> fetchStories({
    required int catId,
    required String? gate,
    String? condition,
    int page = 1,
    int pageSize = 10,
    bool forceRefresh = false,
  }) async {
    final key = '${catId}_${gate ?? ''}_${condition ?? ''}_${page}_$pageSize';
    final diskKey = AppCacheService.allStoriesKey(key);

    // Step 1: in-memory cache — أسرع حاجة، مفيش أي flicker خالص
    if (!forceRefresh && _storiesCache.containsKey(key)) {
      if (!isClosed) emit(StoriesLoaded(_onlyValid(_storiesCache[key]!)));
      _refreshStoriesFromApi(
        key: key,
        diskKey: diskKey,
        catId: catId,
        gate: gate,
        condition: condition,
        page: page,
        pageSize: pageSize,
        hadCache: true,
      );
      return;
    }

    // Step 2: disk cache — بيمنع ظهور spinner حتى لو التطبيق اتقفل وفتح تاني
    bool hadCache = false;
    if (!forceRefresh) {
      final cached = await AppCacheService.getJson(diskKey);
      if (cached != null) {
        try {
          final data = StoryResponse.fromJson({'story': cached});
          final reversed = data.story.toList();
          _storiesCache[key] = reversed;
          if (!isClosed) emit(StoriesLoaded(_onlyValid(reversed)));
          hadCache = true;
        } catch (e) {
          print('⚠️ [AllStories] Disk cache parse error: $e');
        }
      }
    }

    if (!hadCache) {
      if (!isClosed) emit(StoriesLoading());
    }

    await _refreshStoriesFromApi(
      key: key,
      diskKey: diskKey,
      catId: catId,
      gate: gate,
      condition: condition,
      page: page,
      pageSize: pageSize,
      hadCache: hadCache,
    );
  }

  Future<void> _refreshStoriesFromApi({
    required String key,
    required String diskKey,
    required int catId,
    required String? gate,
    String? condition,
    required int page,
    required int pageSize,
    bool hadCache = false,
  }) async {
    try {
      var headers = {
        ApiConstants.contentTypeTitle: 'application/json',
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/GetAllStories',
        queryParameters: {
          'catId': catId,
          'UserId': uId ?? guestUserId,
          if (gate?.isNotEmpty == true) 'Gate': gate,
          if (condition != null) 'Condition': condition,
          'page': page,
          'pageSize': pageSize,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final json = response.data as Map<String, dynamic>;
        final rawList = json['story'];
        if (rawList == null) {
          _storiesCache[key] = [];
          await AppCacheService.saveJson(diskKey, []);
          if (!isClosed) emit(StoriesLoaded([]));
          return;
        }
        final data = StoryResponse.fromJson(json);
        final reversed = data.story.toList();

        _storiesCache[key] = reversed;
        await AppCacheService.saveJson(diskKey, rawList);

        if (!isClosed) emit(StoriesLoaded(_onlyValid(reversed)));
      } else {
        if (!hadCache && !isClosed) {
          emit(StoriesError("Failed to load stories."));
        }
      }
    } catch (error) {
      if (!hadCache && !isClosed) {
        emit(StoriesError(error.toString()));
      }
    }
  }

  Future<void> viewStory(int storyId, String viewerId) async {
    try {
      final url = "${ApiConstants.apiBaseUrl}LikeOnStories/ViewStory";
      final formData = FormData.fromMap({
        'storyId': storyId.toString(),
        'viewerId': viewerId,
      });
      final response = await _dio.post(
        url,
        data: formData,
        options: Options(headers: {'accept': 'text/plain'}),
      );
      if (response.statusCode == 200) {
        if (state is StoriesLoaded) {
          final loadedState = state as StoriesLoaded;
          final storyIndex = loadedState.stories.indexWhere(
            (story) => story.story.storyId == storyId,
          );
          if (storyIndex != -1) {
            final updatedStory = loadedState.stories[storyIndex].copyWith(
              story: loadedState.stories[storyIndex].story.copyWith(
                viewCount: loadedState.stories[storyIndex].story.viewCount + 1,
              ),
            );
            final List<Story> updatedStories = List<Story>.from(
              loadedState.stories,
            );
            updatedStories[storyIndex] = updatedStory;
            emit(StoryViewed(storyId, updatedStory.story.viewCount));
          }
        }
      }
    } catch (e) {
      print('Error sending view: $e');
    }
  }

  void clearCacheForCategory(int catId) {
    final prefix = '${catId}_';
    _storiesCache.removeWhere((key, value) => key.startsWith(prefix));
    // Also clear disk cache for this category
    // (disk keys prefixed with 'all_stories_${catId}_…')
  }

  void clearAllCache() {
    _storiesCache.clear();
  }
}
