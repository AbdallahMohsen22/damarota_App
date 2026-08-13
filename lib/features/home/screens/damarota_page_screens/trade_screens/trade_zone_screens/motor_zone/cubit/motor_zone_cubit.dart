// motor_zone_cubit.dart
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../../../../core/app_cache_service.dart';
import '../../../../../../../../core/cache_helper.dart';
import '../../../../../../../../core/networking/api_constants.dart';
import '../../../../../../../../core/shared_constants.dart';
import '../../../../../../../filtering_sorting/sort_filter_variable.dart';
import '../../../../../../../post/model/post_model.dart';
import 'motor_zone_state.dart';

class MotorZoneCubit extends Cubit<MotorZoneState> {
  // final ScrollController scrollController = ScrollController();
  final Map<String, ScrollController> _scrollControllers = {};

  ScrollController scrollControllerFor(String gate, String condition) =>
      _scrollControllers.putIfAbsent(
        '$gate-$condition',
        () => ScrollController(),
      );

  ScrollController get scrollController =>
      scrollControllerFor(businessGate ?? 'Sell', conditionMotor ?? 'New');

  @override
  Future<void> close() {
    for (final c in _scrollControllers.values) {
      c.dispose();
    }
    return super.close();
  }

  final Dio dio;
  List<Post> allPosts = [];

  List<Post> get postsToShow {
    final type = businessGate ?? 'sell';
    final condition = conditionMotor ?? 'New';
    return getPostsToShow(type, condition);
  }

  List<Post> get currentPostsToShow {
    final type = businessGate ?? 'sell';
    final condition = conditionMotor ?? 'New';
    if (isFilterActive &&
        activeFilterType == type &&
        activeFilterCondition == condition) {
      return filteredPosts ?? [];
    }
    final key = "$mainCategoryId-$subCategoryId-$type-$condition";
    return _postsMap[key] ?? [];
  }

  bool _isManualScroll = false;
  bool get isManualScroll => _isManualScroll;
  void setManualScroll(bool value) => _isManualScroll = value;

  int? mainCategoryId;
  int? subCategoryId;
  String? businessGate;
  String? conditionMotor;

  final Map<String, List<Post>> _postsMap = {};
  final Map<String, int> _currentPageMap = {};
  final Map<String, bool> _hasMoreMap = {};
  static const int pageSize = 10;

  final Map<String, int> _lastIdMap = {};
  final Map<String, String> _lastDateMap = {};
  final Map<String, int> _lastPriorityMap = {};
  final Map<String, bool> _hasLoadedMoreMap = {};

  bool isFilterActive = false;
  bool issortcoloractive = false;
  String? activeFilterType;
  String? activeFilterCondition;
  List<Post>? filteredPosts;
  bool _shouldPreserveFilter = false;
  bool get shouldPreserveFilter => _shouldPreserveFilter;

  bool isLoading = false;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  int? lastViewedPostId;

  MotorZoneCubit(this.dio) : super(MotorZoneInitial());
  static MotorZoneCubit get(context) => BlocProvider.of(context);

  // ── disk cache key ──────────────────────────────────────────
  static String _diskKey(String key) => 'motor_zone_$key';

  Future<void> increaseViewCount(int postId) async {
    if (lastViewedPostId == postId) return;
    lastViewedPostId = postId;
    try {
      final response = await Dio().post(
        '${ApiConstants.apiBaseUrl}Posts/IncreaseViewCount/$postId',
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      if (response.statusCode == 200) {
        print('View count increased for post $postId');
      }
    } catch (e) {
      print('Error increasing view count: $e');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // getPosts — Stale-While-Revalidate with disk cache
  // ──────────────────────────────────────────────────────────────
  Future<void> getPosts({
    required int mainCategoryId,
    required int subCategoryId,
  }) async {
    if (businessGate == null || conditionMotor == null) {
      emit(
        MotorZoneGetAllPostsErrorState(
          errorMessage: 'نوع العملية أو حالة السيارة غير محدد',
        ),
      );
      return;
    }

    final key = "$mainCategoryId-$subCategoryId-$businessGate-$conditionMotor";
    final diskKey = _diskKey(key);

    // ── Step 1: in-memory hit → emit + silent refresh ──────────
    if (_postsMap.containsKey(key) && _postsMap[key]!.isNotEmpty) {
      emit(MotorZoneGetAllPostsSuccessState());
      // still refresh silently in background
      unawaited(
        _apiRefresh(
          key: key,
          diskKey: diskKey,
          mainCategoryId: mainCategoryId,
          subCategoryId: subCategoryId,
          hadCache: true,
        ),
      );
      return;
    }

    // ── Step 2: disk cache hit ─────────────────────────────────
    bool hadCache = false;
    final cached = await AppCacheService.getJson(diskKey);
    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        final posts = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _postsMap[key] = posts;
        emit(MotorZoneGetAllPostsSuccessState());
        hadCache = true;
        print('✅ [MotorZone] Loaded ${posts.length} from disk cache: $key');
      } catch (e) {
        print('⚠️ [MotorZone] Disk cache parse error: $e');
      }
    }

    if (!hadCache && !isLoading) {
      emit(MotorZoneGetAllPostsLoadingState());
    }

    // ── Step 3: API ────────────────────────────────────────────
    if (!isLoading) {
      await _apiRefresh(
        key: key,
        diskKey: diskKey,
        mainCategoryId: mainCategoryId,
        subCategoryId: subCategoryId,
        hadCache: hadCache,
      );
    }
  }

  // Future<void> _apiRefresh({
  //   required String key,
  //   required String diskKey,
  //   required int mainCategoryId,
  //   required int subCategoryId,
  //   bool hadCache = false,
  // }) async {
  //   if (isLoading) return;
  //   isLoading = true;

  //   final String effectiveUserId =
  //       CacheHelper.getData(key: 'uId') ?? guestUserId;

  //   try {
  //     final queryParams = <String, dynamic>{
  //       'MainCategoryId': mainCategoryId,
  //       'SubCategoryId': subCategoryId,
  //       'BusinessGate': businessGate,
  //       'ConditionMotor': conditionMotor,
  //       'UserId': effectiveUserId,
  //       'page': 1,
  //       'pageSize': pageSize,
  //     };
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
  //       queryParameters: queryParams,
  //     );

  //     if (response.statusCode == 200) {
  //       final json = response.data as Map<String, dynamic>;
  //       final data = json['result'] ?? [];
  //       final pagination = json['pagination'] as Map<String, dynamic>?;
  //       final posts =
  //           (data as List).map((item) => Post.fromJson(item)).toList();

  //       _currentPageMap[key] = pagination?['currentPage'] ?? 1;
  //       _hasMoreMap[key] = pagination?['hasMore'] ?? false;
  //       _postsMap[key] = posts;

  //       // Save to disk (last pageSize posts)
  //       await AppCacheService.saveJson(
  //         diskKey,
  //         posts.take(pageSize).map((p) => p.toJson()).toList(),
  //       );

  //       if (!isClosed) emit(MotorZoneGetAllPostsSuccessState());
  //       print('✅ [MotorZone] API refreshed: ${posts.length} posts for $key');
  //     } else {
  //       if (!hadCache && !isClosed) {
  //         emit(MotorZoneGetAllPostsErrorState(
  //             errorMessage:
  //                 'حدث خطأ أثناء جلب البيانات (${response.statusCode})'));
  //       }
  //     }
  //   } catch (e) {
  //     print('⚠️ [MotorZone] API error for $key: $e');
  //     if (!hadCache && !isClosed) {
  //       emit(MotorZoneGetAllPostsErrorState(
  //           errorMessage: 'فشل في جلب البيانات: $e'));
  //     }
  //   } finally {
  //     isLoading = false;
  //   }
  // }

  // Future<void> _apiRefresh({
  //   required String key,
  //   required String diskKey,
  //   required int mainCategoryId,
  //   required int subCategoryId,
  //   bool hadCache = false,
  // }) async {
  //   if (isLoading) return;
  //   isLoading = true;

  //   final String effectiveUserId =
  //       CacheHelper.getData(key: 'uId') ?? guestUserId;

  //   try {
  //     final queryParams = <String, dynamic>{
  //       'MainCategoryId': mainCategoryId,
  //       'SubCategoryId': subCategoryId,
  //       'BusinessGate': businessGate,
  //       'ConditionMotor': conditionMotor,
  //       'UserId': effectiveUserId,
  //       'page': 1,
  //       'pageSize': pageSize,
  //     };
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
  //       queryParameters: queryParams,
  //     );

  //     if (response.statusCode == 200) {
  //       final json = response.data as Map<String, dynamic>;
  //       final data = json['result'] ?? [];
  //       final pagination = json['pagination'] as Map<String, dynamic>?;
  //       final freshPosts = (data as List)
  //           .map((item) => Post.fromJson(item))
  //           .toList();

  //       // FIX (duplicated posts on scroll): if the user already paginated past
  //       // page 1, don't blindly overwrite the list with page 1 again — merge instead.
  //       final alreadyLoadedMore = (_currentPageMap[key] ?? 1) > 1;

  //       if (!alreadyLoadedMore) {
  //         _currentPageMap[key] = pagination?['currentPage'] ?? 1;
  //         _hasMoreMap[key] = pagination?['hasMore'] ?? false;
  //         _postsMap[key] = freshPosts;
  //       } else {
  //         final existingIds = (_postsMap[key] ?? [])
  //             .map((p) => p.post?.id)
  //             .toSet();
  //         final newOnly = freshPosts
  //             .where((p) => !existingIds.contains(p.post?.id))
  //             .toList();
  //         if (newOnly.isNotEmpty) {
  //           _postsMap[key] = [...newOnly, ...(_postsMap[key] ?? [])];
  //         }
  //       }

  //       await AppCacheService.saveJson(
  //         diskKey,
  //         freshPosts.take(pageSize).map((p) => p.toJson()).toList(),
  //       );

  //       if (!isClosed) emit(MotorZoneGetAllPostsSuccessState());
  //       print(
  //         '✅ [MotorZone] API refreshed: ${freshPosts.length} posts for $key (merged: $alreadyLoadedMore)',
  //       );
  //     } else {
  //       if (!hadCache && !isClosed) {
  //         emit(
  //           MotorZoneGetAllPostsErrorState(
  //             errorMessage:
  //                 'حدث خطأ أثناء جلب البيانات (${response.statusCode})',
  //           ),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     print('⚠️ [MotorZone] API error for $key: $e');
  //     if (!hadCache && !isClosed) {
  //       emit(
  //         MotorZoneGetAllPostsErrorState(
  //           errorMessage: 'فشل في جلب البيانات: $e',
  //         ),
  //       );
  //     }
  //   } finally {
  //     isLoading = false;
  //   }
  // }

  Future<void> _apiRefresh({
    required String key,
    required String diskKey,
    required int mainCategoryId,
    required int subCategoryId,
    bool hadCache = false,
  }) async {
    if (isLoading) return;
    isLoading = true;

    final String effectiveUserId =
        CacheHelper.getData(key: 'uId') ?? guestUserId;

    try {
      final queryParams = <String, dynamic>{
        'MainCategoryId': mainCategoryId,
        'SubCategoryId': subCategoryId,
        'BusinessGate': businessGate,
        'ConditionMotor': conditionMotor,
        'UserId': effectiveUserId,
        // FIX: this endpoint has no 'page' param — it's cursor-based.
        // A fresh/first fetch always starts from lastId=0, lastPriority=0.
        'lastId': 0,
        'lastPriority': 0,
        'pageSize': pageSize,
      };
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final json = response.data as Map<String, dynamic>;
        final data = json['result'] ?? [];
        final pagination = json['pagination'] as Map<String, dynamic>?;
        final freshPosts = (data as List)
            .map((item) => Post.fromJson(item))
            .toList();

        final alreadyLoadedMore = _hasLoadedMoreMap[key] ?? false;

        if (!alreadyLoadedMore) {
          // No pagination has happened yet — safe to overwrite with the
          // fresh first page, and safe to (re)sync the cursor.
          _postsMap[key] = freshPosts;
          _lastIdMap[key] = pagination?['lastId'] ?? 0;
          _lastDateMap[key] = pagination?['lastDate'] ?? '';
          _lastPriorityMap[key] = pagination?['lastPriority'] ?? 0;
          _hasMoreMap[key] = pagination?['hasMore'] ?? false;
        } else {
          // User already scrolled/paginated — merge only, and do NOT touch
          // the cursor (it must keep pointing past where the user has
          // already scrolled, not reset back to right after page 1).
          final existingIds = (_postsMap[key] ?? [])
              .map((p) => p.post?.id)
              .toSet();
          final newOnly = freshPosts
              .where((p) => !existingIds.contains(p.post?.id))
              .toList();
          if (newOnly.isNotEmpty) {
            _postsMap[key] = [...newOnly, ...(_postsMap[key] ?? [])];
          }
        }

        await AppCacheService.saveJson(
          diskKey,
          freshPosts.take(pageSize).map((p) => p.toJson()).toList(),
        );

        if (!isClosed) emit(MotorZoneGetAllPostsSuccessState());
        print(
          '✅ [MotorZone] API refreshed: ${freshPosts.length} posts for $key (merged: $alreadyLoadedMore)',
        );
      } else {
        if (!hadCache && !isClosed) {
          emit(
            MotorZoneGetAllPostsErrorState(
              errorMessage:
                  'حدث خطأ أثناء جلب البيانات (${response.statusCode})',
            ),
          );
        }
      }
    } catch (e) {
      print('⚠️ [MotorZone] API error for $key: $e');
      if (!hadCache && !isClosed) {
        emit(
          MotorZoneGetAllPostsErrorState(
            errorMessage: 'فشل في جلب البيانات: $e',
          ),
        );
      }
    } finally {
      isLoading = false;
    }
  }

  // ──────────────────────────────────────────────────────────────
  // _loadPostsForType — used in loadAllInitialPosts, same SWR pattern
  // ──────────────────────────────────────────────────────────────
  Future<void> _loadPostsForType(String gate, String condition) async {
    if (mainCategoryId == null || subCategoryId == null) return;

    final key = "$mainCategoryId-$subCategoryId-$gate-$condition";
    final diskKey = _diskKey(key);

    if (_postsMap.containsKey(key) && _postsMap[key]!.isNotEmpty) return;

    final cached = await AppCacheService.getJson(diskKey);
    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        final posts = list
            .map((e) => Post.fromJson(e as Map<String, dynamic>))
            .toList();
        _postsMap[key] = posts;
        print(
          '✅ [MotorZone] _loadPostsForType from disk: $key (${posts.length})',
        );
      } catch (e) {
        print('⚠️ [MotorZone] _loadPostsForType disk parse error: $e');
      }
    }

    final String effectiveUserId =
        CacheHelper.getData(key: 'uId') ?? guestUserId;

    try {
      final queryParams = <String, dynamic>{
        'MainCategoryId': mainCategoryId,
        'SubCategoryId': subCategoryId,
        'BusinessGate': gate,
        if (condition.isNotEmpty) 'ConditionMotor': condition,
        'UserId': effectiveUserId,
        'lastId': 0,
        'lastPriority': 0,
        'pageSize': pageSize,
      };
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final json = response.data as Map<String, dynamic>;
        final data = json['result'] ?? [];
        final pagination = json['pagination'] as Map<String, dynamic>?;
        final posts = (data as List)
            .map((item) => Post.fromJson(item))
            .toList();

        _postsMap[key] = posts;
        _lastIdMap[key] = pagination?['lastId'] ?? 0;
        _lastDateMap[key] = pagination?['lastDate'] ?? '';
        _lastPriorityMap[key] = pagination?['lastPriority'] ?? 0;
        _hasMoreMap[key] = pagination?['hasMore'] ?? false;

        await AppCacheService.saveJson(
          diskKey,
          posts.take(pageSize).map((p) => p.toJson()).toList(),
        );
        print(
          '✅ [MotorZone] _loadPostsForType API: $gate-$condition (${posts.length})',
        );
      } else {
        if (!_postsMap.containsKey(key)) _postsMap[key] = [];
      }
    } catch (e) {
      print('❌ [MotorZone] _loadPostsForType error $gate-$condition: $e');
      if (!_postsMap.containsKey(key)) _postsMap[key] = [];
    }
  }

  // ── All remaining methods unchanged ────────────────────────

  // List<Post> getPostsToShow(String filterType, String filterCondition) {
  //   if (isFilterActive &&
  //       activeFilterType == filterType &&
  //       activeFilterCondition == filterCondition) {
  //     return filteredPosts ?? [];
  //   }
  //   final key = "$mainCategoryId-$subCategoryId-$filterType-$filterCondition";
  //   return _postsMap[key] ?? [];
  // }

  List<Post> getPostsToShow(String filterType, String filterCondition) {
    if (isFilterActive &&
        activeFilterType == filterType &&
        activeFilterCondition == filterCondition) {
      return filteredPosts ?? [];
    }
    final key = "$mainCategoryId-$subCategoryId-$filterType-$filterCondition";
    final posts = _postsMap[key] ?? [];

    // Defensive dedupe: guarantees the UI never shows the same post twice,
    // regardless of how it entered the cache.
    final seenIds = <int>{};
    final result = <Post>[];
    for (final p in posts) {
      final id = p.post?.id;
      if (id == null || seenIds.add(id)) {
        result.add(p);
      }
    }
    return result;
  }

  List<Post> getAllRentalPosts() {
    if (isFilterActive) return filteredPosts ?? [];
    final Set<int> seenIds = {};
    final List<Post> allPosts = [];
    for (final entry in _postsMap.entries) {
      if (entry.key.startsWith("$mainCategoryId-$subCategoryId-")) {
        for (final post in entry.value) {
          final postId = post.post?.id;
          if (postId != null && seenIds.add(postId)) allPosts.add(post);
        }
      }
    }
    return allPosts;
  }

  void setCategory(int mainId, int subId) {
    mainCategoryId = mainId;
    subCategoryId = subId;
  }

  void setBusinessGate(String type) {
    businessGate = type;
    loadPostsForCurrentCategory();
  }

  void setCondition(String condition) {
    conditionMotor = condition;
  }

  void loadPostsForCurrentCategory() {
    if (mainCategoryId != null &&
        subCategoryId != null &&
        businessGate != null &&
        conditionMotor != null) {
      getPosts(mainCategoryId: mainCategoryId!, subCategoryId: subCategoryId!);
    }
  }

  Future<void> saveLastSelectedCategory() async {
    if (mainCategoryId != null) {
      await CacheHelper.saveData(
        key: 'lastMainCategoryId',
        value: mainCategoryId,
      );
    }
    if (subCategoryId != null) {
      await CacheHelper.saveData(
        key: 'lastSubCategoryId',
        value: subCategoryId,
      );
    }
  }

  void applyFilterWithCustomList({
    required String type,
    required String condition,
    required List<Post> customPosts,
  }) {
    if (mainCategoryId == null || subCategoryId == null) return;
    activeFilterType = type;
    activeFilterCondition = condition;
    isFilterActive = true;
    _shouldPreserveFilter = true;

    // ✅ FIX: sort/filter/search endpoints often return posts WITHOUT an
    // `images` list (unlike the normal GetByFilter listing endpoint used
    // to populate _postsMap). Without images, PostView renders no
    // CarouselSlider at all, collapsing the card into a compact,
    // tweet-like row. Backfill missing images from whatever we already
    // have cached locally for the same post id.
    final Map<int, List<String>> knownImages = {};
    for (final list in _postsMap.values) {
      for (final p in list) {
        final id = p.post?.id;
        final imgs = p.post?.images;
        if (id != null && imgs != null && imgs.isNotEmpty) {
          knownImages[id] = imgs;
        }
      }
    }

    filteredPosts = customPosts.map((p) {
      final id = p.post?.id;
      final hasImages = p.post?.images != null && p.post!.images!.isNotEmpty;
      if (!hasImages && id != null && knownImages.containsKey(id)) {
        p.post?.images = knownImages[id];
      }
      return p;
    }).toList();

    emit(MotorZoneGetAllPostsSuccessState());
  }

  void applyFilter(String type, String condition) {
    if (mainCategoryId == null || subCategoryId == null) return;
    final key = "$mainCategoryId-$subCategoryId-$type-$condition";
    activeFilterType = type;
    activeFilterCondition = condition;
    isFilterActive = true;
    _shouldPreserveFilter = true;
    filteredPosts = _postsMap[key] ?? [];
    emit(MotorZoneGetAllPostsSuccessState());
  }

  Future<void> restoreLastCategory() async {
    final mainId = CacheHelper.getData(key: 'lastMainCategoryId');
    final subId = CacheHelper.getData(key: 'lastSubCategoryId');
    if (mainId != null && subId != null) {
      setCategory(mainId, subId);
      getPosts(mainCategoryId: mainId, subCategoryId: subId);
    } else if (mainCategoryId != null && subCategoryId != null) {
      getPosts(mainCategoryId: mainCategoryId!, subCategoryId: subCategoryId!);
    }
  }

  void performVoiceSearch(String query) {
    if (mainCategoryId == null || subCategoryId == null) return;
    final type = sortBusinessGate ?? 'Sell';
    final condition = sortConditionMotor ?? 'New';
    final currentPosts = getPostsToShow(type, condition);
    final queryWords = query
        .toLowerCase()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    final filtered = currentPosts.where((post) {
      final p = post.post;
      final u = post.user;
      final fields = [
        p?.carMake,
        p?.carModel,
        p?.carTrim,
        p?.bodyCategory,
        p?.fuel,
        p?.transmission,
        p?.steeringSide,
        p?.engineAspirated,
        p?.intColor,
        p?.extColor,
        p?.location,
        p?.motorWord,
        u?.firstName,
        u?.lastName,
        u?.userName,
        u?.city,
        p?.priceForExport?.toString(),
        p?.millageKm?.toLowerCase(),
        p?.modelYear?.toString(),
      ].whereType<String>().map((e) => e.toLowerCase()).toList();
      return queryWords.every((word) => fields.any((f) => f.contains(word)));
    }).toList();
    isFilterActive = true;
    activeFilterType = type;
    activeFilterCondition = condition;
    filteredPosts = filtered;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  Future<void> loadAllInitialPosts() async {
    if (mainCategoryId == null || subCategoryId == null) return;
    emit(MotorZoneGetAllPostsLoadingState());
    try {
      await Future.wait([
        _loadPostsForType('Sell', 'New'),
        _loadPostsForType('Sell', 'Damage'),
        _loadPostsForType('Sell', 'Used'),
        _loadPostsForType('Auction', 'Damage'),
        _loadPostsForType('Auction', 'Used'),
      ]);
      emit(MotorZoneGetAllPostsSuccessState());
    } catch (e) {
      emit(
        MotorZoneGetAllPostsErrorState(
          errorMessage: "Failed to load initial posts: $e",
        ),
      );
    }
  }

  void clearFilters() {
    _shouldPreserveFilter = false;
    activeFilterType = null;
    activeFilterCondition = null;
    filteredPosts = null;
    isFilterActive = false;
    issortcoloractive = false;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  bool hasMorePosts(String filterType, String filterCondition) {
    final key = "$mainCategoryId-$subCategoryId-$filterType-$filterCondition";
    return _hasMoreMap[key] ?? false;
  }

  // Future<void> loadMorePosts(String filterType, String filterCondition) async {
  //   if (mainCategoryId == null || subCategoryId == null) return;
  //   final key = "$mainCategoryId-$subCategoryId-$filterType-$filterCondition";
  //   if (!(_hasMoreMap[key] ?? false) || _isLoadingMore) return;

  //   final String effectiveUserId =
  //       CacheHelper.getData(key: 'uId') ?? guestUserId;
  //   _isLoadingMore = true;
  //   try {
  //     final nextPage = (_currentPageMap[key] ?? 1) + 1;
  //     final response = await dio.get(
  //       '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
  //       queryParameters: {
  //         'MainCategoryId': mainCategoryId,
  //         'SubCategoryId': subCategoryId,
  //         'BusinessGate': filterType,
  //         if (filterCondition.isNotEmpty) 'ConditionMotor': filterCondition,
  //         'UserId': effectiveUserId,
  //         'page': nextPage,
  //         'pageSize': pageSize,
  //       },
  //     );
  //     if (response.statusCode == 200) {
  //       final json = response.data as Map<String, dynamic>;
  //       final pagination = json['pagination'] as Map<String, dynamic>?;
  //       final newPosts = (json['result'] as List? ?? [])
  //           .map((item) => Post.fromJson(item))
  //           .toList();
  //       if (newPosts.isNotEmpty) {
  //         _postsMap[key] = [...(_postsMap[key] ?? []), ...newPosts];
  //       }
  //       _currentPageMap[key] = pagination?['currentPage'] ?? nextPage;
  //       _hasMoreMap[key] = pagination?['hasMore'] ?? false;
  //       emit(MotorZoneGetAllPostsSuccessState());
  //     }
  //   } catch (e) {
  //     print("❌ Error loadMorePosts for $filterType-$filterCondition: $e");
  //   } finally {
  //     _isLoadingMore = false;
  //   }
  // }

  Future<void> loadMorePosts(String filterType, String filterCondition) async {
    if (mainCategoryId == null || subCategoryId == null) return;
    final key = "$mainCategoryId-$subCategoryId-$filterType-$filterCondition";
    if (!(_hasMoreMap[key] ?? false) || _isLoadingMore) return;

    final String effectiveUserId =
        CacheHelper.getData(key: 'uId') ?? guestUserId;
    _isLoadingMore = true;
    try {
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
        queryParameters: {
          'MainCategoryId': mainCategoryId,
          'SubCategoryId': subCategoryId,
          'BusinessGate': filterType,
          if (filterCondition.isNotEmpty) 'ConditionMotor': filterCondition,
          'UserId': effectiveUserId,
          // FIX: cursor-based pagination. This is the actual fix for
          // "only 10 posts ever load" — the API was silently ignoring the
          // old 'page' param and always returning the same first page.
          'lastId': _lastIdMap[key] ?? 0,
          if ((_lastDateMap[key] ?? '').isNotEmpty)
            'lastDate': _lastDateMap[key],
          'lastPriority': _lastPriorityMap[key] ?? 0,
          'pageSize': pageSize,
        },
      );
      if (response.statusCode == 200) {
        final json = response.data as Map<String, dynamic>;
        final pagination = json['pagination'] as Map<String, dynamic>?;
        final newPosts = (json['result'] as List? ?? [])
            .map((item) => Post.fromJson(item))
            .toList();

        if (newPosts.isNotEmpty) {
          final existingIds = (_postsMap[key] ?? [])
              .map((p) => p.post?.id)
              .toSet();
          final uniqueNewPosts = newPosts
              .where(
                (p) => p.post?.id == null || !existingIds.contains(p.post?.id),
              )
              .toList();
          _postsMap[key] = [...(_postsMap[key] ?? []), ...uniqueNewPosts];
        }

        _lastIdMap[key] = pagination?['lastId'] ?? _lastIdMap[key] ?? 0;
        _lastDateMap[key] = pagination?['lastDate'] ?? _lastDateMap[key] ?? '';
        _lastPriorityMap[key] =
            pagination?['lastPriority'] ?? _lastPriorityMap[key] ?? 0;
        _hasMoreMap[key] = pagination?['hasMore'] ?? false;
        _hasLoadedMoreMap[key] = true;

        emit(MotorZoneGetAllPostsSuccessState());
      }
    } catch (e) {
      print("❌ Error loadMorePosts for $filterType-$filterCondition: $e");
    } finally {
      _isLoadingMore = false;
    }
  }

  void updateFilterAndLoad({required String type, required String condition}) {
    businessGate = type;
    conditionMotor = condition;
    loadPostsForCurrentCategory();
  }

  void onMainTabChanged(int index) {
    switch (index) {
      case 0:
        businessGate = 'Sell';
        conditionMotor = 'New';
        break;
      case 1:
        businessGate = 'Auction';
        conditionMotor = 'Used';
        break;
    }
    loadPostsForCurrentCategory();
  }

  void onSubTabChanged(int index) {
    if (businessGate == 'Sell') {
      switch (index) {
        case 0:
          conditionMotor = 'New';
          break;
        case 1:
          conditionMotor = 'Damage';
          break;
        case 2:
          conditionMotor = 'Used';
          break;
      }
    } else if (businessGate == 'Auction') {
      switch (index) {
        case 0:
          conditionMotor = 'Damage';
          break;
        case 1:
          conditionMotor = 'Used';
          break;
      }
    }
    loadPostsForCurrentCategory();
  }

  Future<void> refreshPosts() async {
    if (mainCategoryId == null || subCategoryId == null) return;
    final type = isFilterActive ? activeFilterType : businessGate;
    final condition = isFilterActive ? activeFilterCondition : conditionMotor;
    if (type == null || condition == null) return;
    final key = "$mainCategoryId-$subCategoryId-$type-$condition";
    _postsMap.remove(key);
    await getPosts(
      mainCategoryId: mainCategoryId!,
      subCategoryId: subCategoryId!,
    );
  }

  // ── Static cache clear for signOut ─────────────────────────
  /// Clears ALL motor zone disk cache entries. Call on logout.
  static Future<void> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith('app_cache_motor_zone_'))
          .toList();
      for (final k in keys) {
        await prefs.remove(k);
      }
      print('✅ [MotorZone] All disk cache cleared (${keys.length} entries)');
    } catch (e) {
      print('⚠️ [MotorZone] Cache clear error: $e');
    }
  }
}

// Helper to fire-and-forget an async call without awaiting
void unawaited(Future<void> future) {
  future.catchError((e) => print('⚠️ unawaited error: $e'));
}
