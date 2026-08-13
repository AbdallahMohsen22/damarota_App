// import 'dart:developer';

// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import '../../../../../core/app_cache_service.dart';
// import '../../../../../core/cache_helper.dart';
// import '../../../../../core/networking/api_constants.dart';
// import '../../../../post/model/post_model.dart';
// import '../../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_state.dart';

// class SellCubit extends Cubit<MotorZoneState> {
//   final ScrollController scrollController = ScrollController();

//   final Dio dio;
//   SellCubit(this.dio) : super(MotorZoneInitial());
//   static SellCubit get(context) => BlocProvider.of(context);

//   bool _isManualScroll = false;
//   bool get isManualScroll => _isManualScroll;

//   void scrollToIndex(int index) {
//     final position = index * 400;
//     scrollController.animateTo(
//       position.toDouble(),
//       duration: const Duration(milliseconds: 300),
//       curve: Curves.easeInOut,
//     );
//   }

//   void setManualScroll(bool value) {
//     _isManualScroll = value;
//   }

//   // ✅ بيانات الفئات الحالية
//   int? mainCategoryId;
//   int? subCategoryId;
//   String? businessGate; // Sell, Auction, Rental
//   String? conditionMotor; // New, Used, Damage

//   // ✅ All posts fetched per businessGate (before client-side condition filter)
//   final Map<String, List<Post>> _allPostsByGate = {};

//   // ✅ حالة الفلاترة
//   bool isFilterActive = false;
//   List<Post>? filteredPosts;

//   // ✅ علامات للوقاية من الطلبات المتكررة
//   bool isLoading = false;
//   bool _isLoadingMore = false;
//   bool get isLoadingMore => _isLoadingMore;

//   // ✅ Real Pagination variables
//   final Map<String, int> _currentPageMap = {};
//   final Map<String, int> _lastIdMap = {};
//   final Map<String, String> _lastDateMap = {};
//   final Map<String, int> _lastPriorityMap = {};
//   final Map<String, bool> _hasMoreMap = {};
//   final Map<String, int> _totalCountMap = {};
//   static const int pageSize = 10;
//   int? lastViewedPostId;

//   Future<void> increaseViewCount(int postId) async {
//     if (lastViewedPostId == postId) return;
//     lastViewedPostId = postId;

//     try {
//       final response = await Dio().post(
//         '${ApiConstants.apiBaseUrl}Posts/IncreaseViewCount/$postId',
//         options: Options(
//           validateStatus: (status) => status != null && status < 500,
//         ),
//       );
//       if (response.statusCode == 200) {
//         print('View count increased for post $postId');
//       } else if (response.statusCode != 404) {
//         print('Failed to increase view count: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Error increasing view count: $e');
//     }
//   }

//   /// ✅ Fetch posts using GetByCategoryAndGate, then filter client-side by conditionMotor
//   static String _diskKey(String gateKey) => 'sell_cubit_$gateKey';

//   Future<void> getPosts({
//     required int mainCategoryId,
//     required int subCategoryId,
//     required String businessGate,
//     String? conditionMotor,
//     bool refresh = false,
//   }) async {
//     final bool isRental = businessGate == 'Rental';
//     final apiGate = isRental ? 'Sell' : businessGate;
//     final gateKey = "$subCategoryId-$apiGate";
//     final diskKey = _diskKey(gateKey);

//     if (isLoading) return;

//     if (!refresh &&
//         _allPostsByGate.containsKey(gateKey) &&
//         _allPostsByGate[gateKey]!.isNotEmpty) {
//       emit(MotorZoneGetAllPostsSuccessState());
//       return;
//     }

//     bool hadCache = false;
//     if (!refresh) {
//       final cached = await AppCacheService.getJson(diskKey);
//       if (cached != null) {
//         try {
//           final posts = (cached as List<dynamic>)
//               .map((e) => Post.fromJson(e as Map<String, dynamic>))
//               .toList();
//           _allPostsByGate[gateKey] = posts;
//           emit(MotorZoneGetAllPostsSuccessState());
//           hadCache = true;
//           print(
//             '✅ [SellCubit] Loaded ${posts.length} from disk cache: $gateKey',
//           );
//         } catch (e) {
//           print('⚠️ [SellCubit] Disk cache parse error: $e');
//         }
//       }
//     }

//     if (!hadCache) emit(MotorZoneGetAllPostsLoadingState());
//     isLoading = true;

//     try {
//       final queryParams = <String, dynamic>{
//         "MainCategoryId": mainCategoryId,
//         "SubCategoryId": subCategoryId,
//         "BusinessGate": apiGate,
//         "UserId": uId ?? '09a063a2-af19-4929-b781-c8b123bb81fa',
//         // FIX: this endpoint is cursor-based (lastId/lastDate/lastPriority),
//         // not page-number based — it has no 'currentPage' in its response
//         // and was silently ignoring 'page' the whole time.
//         "lastId": 0,
//         "lastPriority": 0,
//         "pageSize": pageSize,
//       };

//       final response = await dio.get(
//         '${ApiConstants.apiBaseUrl}Posts/GetByCategoryAndGatePerformance',
//         queryParameters: queryParams,
//       );

//       if (response.statusCode == 200) {
//         log("✅ [SellCubit] GetByCategoryAndGate response: ${response.data}");
//         final List<dynamic> data = response.data['result'] ?? [];
//         final pagination = response.data['pagination'] ?? {};
//         final List<Post> posts = data
//             .map((item) => Post.fromJson(item))
//             .toList();

//         _allPostsByGate[gateKey] = posts;
//         _lastIdMap[gateKey] = pagination['lastId'] ?? 0;
//         _lastDateMap[gateKey] = pagination['lastDate'] ?? '';
//         _lastPriorityMap[gateKey] = pagination['lastPriority'] ?? 0;
//         _hasMoreMap[gateKey] = pagination['hasMore'] ?? false;

//         await AppCacheService.saveJson(
//           diskKey,
//           posts.take(pageSize).map((p) => p.toJson()).toList(),
//         );

//         if (posts.isNotEmpty) {
//           emit(MotorZoneGetAllPostsSuccessState());
//         } else {
//           if (!hadCache)
//             emit(
//               MotorZoneGetAllPostsErrorState(
//                 errorMessage: "لا يوجد إعلانات في هذا القسم",
//               ),
//             );
//         }
//       } else {
//         if (!hadCache)
//           emit(
//             MotorZoneGetAllPostsErrorState(
//               errorMessage: "حدث خطأ أثناء جلب البيانات",
//             ),
//           );
//       }
//     } catch (e) {
//       print('⚠️ [SellCubit] API error: $e');
//       if (!hadCache)
//         emit(
//           MotorZoneGetAllPostsErrorState(
//             errorMessage: "فشل في جلب البيانات: $e",
//           ),
//         );
//     } finally {
//       isLoading = false;
//     }
//   }

//   /// ✅ Load more posts (pagination)
//   Future<void> loadMorePosts({
//     required int mainCategoryId,
//     required int subCategoryId,
//     required String businessGate,
//     String? conditionMotor,
//   }) async {
//     final bool isRental = businessGate == 'Rental';
//     final apiGate = isRental ? 'Sell' : businessGate;
//     final gateKey = "$subCategoryId-$apiGate";

//     if (!_hasMoreMap.containsKey(gateKey) || !_hasMoreMap[gateKey]!) return;
//     if (_isLoadingMore || isLoading) return;

//     _isLoadingMore = true;

//     try {
//       final response = await dio.get(
//         '${ApiConstants.apiBaseUrl}Posts/GetByCategoryAndGatePerformance',
//         queryParameters: {
//           "MainCategoryId": mainCategoryId,
//           "SubCategoryId": subCategoryId,
//           "BusinessGate": apiGate,
//           "UserId": uId ?? '09a063a2-af19-4929-b781-c8b123bb81fa',
//           // FIX: cursor-based — same reasoning as getPosts above.
//           "lastId": _lastIdMap[gateKey] ?? 0,
//           if ((_lastDateMap[gateKey] ?? '').isNotEmpty)
//             "lastDate": _lastDateMap[gateKey],
//           "lastPriority": _lastPriorityMap[gateKey] ?? 0,
//           "pageSize": pageSize,
//         },
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> data = response.data['result'] ?? [];
//         final pagination = response.data['pagination'] ?? {};

//         final List<Post> newPosts = data
//             .map((item) => Post.fromJson(item))
//             .toList();

//         if (newPosts.isNotEmpty) {
//           // Dedup safety net, same as MotorZoneCubit/GetByFilter fix.
//           final existingIds = (_allPostsByGate[gateKey] ?? [])
//               .map((p) => p.post?.id)
//               .toSet();
//           final uniqueNewPosts = newPosts
//               .where(
//                 (p) => p.post?.id == null || !existingIds.contains(p.post?.id),
//               )
//               .toList();

//           if (uniqueNewPosts.isEmpty) {
//             _hasMoreMap[gateKey] = false;
//           } else {
//             _allPostsByGate[gateKey] = [
//               ...(_allPostsByGate[gateKey] ?? []),
//               ...uniqueNewPosts,
//             ];
//             _lastIdMap[gateKey] =
//                 pagination['lastId'] ?? _lastIdMap[gateKey] ?? 0;
//             _lastDateMap[gateKey] =
//                 pagination['lastDate'] ?? _lastDateMap[gateKey] ?? '';
//             _lastPriorityMap[gateKey] =
//                 pagination['lastPriority'] ?? _lastPriorityMap[gateKey] ?? 0;
//             _hasMoreMap[gateKey] = pagination['hasMore'] ?? false;
//           }

//           emit(MotorZoneGetAllPostsSuccessState());
//         } else {
//           _hasMoreMap[gateKey] = false;
//         }
//       }
//     } catch (e) {
//       log("Error loading more posts: $e");
//       emit(
//         MotorZoneGetAllPostsErrorState(
//           errorMessage: "فشل في تحميل المزيد من البيانات: $e",
//         ),
//       );
//     } finally {
//       _isLoadingMore = false;
//     }
//   }

//   /// ✅ Check if more posts available
//   bool hasMorePosts({
//     required int mainCategoryId,
//     required int subCategoryId,
//     required String businessGate,
//     String? conditionMotor,
//   }) {
//     final bool isRental = businessGate == 'Rental';
//     final apiGate = isRental ? 'Sell' : businessGate;
//     final gateKey = "$subCategoryId-$apiGate";
//     return _hasMoreMap[gateKey] ?? false;
//   }

//   /// ✅ Get posts filtered by conditionMotor client-side
//   List<Post> getPostsToShow([String? gate, String? condition]) {
//     final g = gate ?? businessGate;
//     final c = condition ?? conditionMotor;
//     final bool isRental = g == 'Rental';
//     final apiGate = isRental ? 'Sell' : g;
//     final gateKey = "$subCategoryId-$apiGate";

//     final allPosts = _allPostsByGate[gateKey] ?? [];

//     // For Rental or no condition: return all posts
//     if (isRental || c == null || c.isEmpty) {
//       return allPosts;
//     }

//     // Filter client-side by conditionMotor (field is on Post_info)
//     return allPosts.where((post) {
//       return post.post?.conditionMotor?.toLowerCase() == c.toLowerCase();
//     }).toList();
//   }

//   /// ✅ تعيين الفئة
//   void setCategory(int mainId, int subId) {
//     mainCategoryId = mainId;
//     subCategoryId = subId;
//   }

//   /// ✅ تحديد نوع العملية (Sell / Auction / Rental)
//   void setBusinessGate(String? type) {
//     businessGate = type;
//     loadPostsForCurrentCategory();
//   }

//   /// ✅ تحديد حالة السيارة (New / Used / Damage)
//   void setConditionMotor(String type) {
//     conditionMotor = type;
//     // No need to re-fetch - just emit to trigger rebuild with client-side filter
//     emit(MotorZoneGetAllPostsSuccessState());
//   }

//   /// ✅ جلب الإعلانات بناءً على الفئات الحالية
//   void loadPostsForCurrentCategory() {
//     if (mainCategoryId != null &&
//         subCategoryId != null &&
//         businessGate != null) {
//       getPosts(
//         mainCategoryId: mainCategoryId!,
//         subCategoryId: subCategoryId!,
//         businessGate: businessGate!,
//         conditionMotor: conditionMotor,
//       );
//     }
//   }

//   /// ✅ حفظ آخر فئة مختارة في الكاش
//   Future<void> saveLastSelectedCategory() async {
//     if (mainCategoryId != null) {
//       await CacheHelper.saveData(
//         key: 'lastMainCategoryId',
//         value: mainCategoryId,
//       );
//     }
//     if (subCategoryId != null) {
//       await CacheHelper.saveData(
//         key: 'lastSubCategoryId',
//         value: subCategoryId,
//       );
//     }
//   }

//   /// ✅ استرجاع آخر فئة محفوظة
//   Future<void> restoreLastCategory() async {
//     final mainId = CacheHelper.getData(key: 'lastMainCategoryId');
//     final subId = CacheHelper.getData(key: 'lastSubCategoryId');

//     if (mainId != null && subId != null) {
//       // ✅ Ensure proper type casting
//       final int mainIdInt = mainId is int
//           ? mainId
//           : int.tryParse(mainId.toString()) ?? 0;
//       final int subIdInt = subId is int
//           ? subId
//           : int.tryParse(subId.toString()) ?? 0;

//       if (mainIdInt > 0 && subIdInt > 0) {
//         setCategory(mainIdInt, subIdInt);
//         getPosts(
//           mainCategoryId: mainIdInt,
//           subCategoryId: subIdInt,
//           businessGate: businessGate ?? 'Sell',
//         );
//       }
//     } else if (mainCategoryId != null && subCategoryId != null) {
//       getPosts(
//         mainCategoryId: mainCategoryId!,
//         subCategoryId: subCategoryId!,
//         businessGate: businessGate ?? 'Sell',
//       );
//     }
//   }

//   bool issortcoloractive = false;

//   void applyFilterWithCustomList({
//     required String type,
//     required String condition,
//     required List<Post> customPosts,
//   }) {
//     isFilterActive = true;
//     filteredPosts = customPosts;
//     emit(MotorZoneGetAllPostsSuccessState());
//   }

//   void clearFilters() {
//     isFilterActive = false;
//     issortcoloractive = false;
//     filteredPosts = null;
//     emit(MotorZoneGetAllPostsSuccessState());
//   }

//   void performVoiceSearch(String query) {
//     if (query.isEmpty) return;
//     final lowerQuery = query.toLowerCase();
//     final allPosts = getPostsToShow(businessGate, conditionMotor);
//     final matched = allPosts.where((post) {
//       final p = post.post;
//       if (p == null) return false;
//       final searchFields = <String?>[
//         p.carMake,
//         p.carModel,
//         p.carTrim,
//         p.specsTrim,
//         p.bodyCategory,
//       ].where((s) => s != null).map((s) => s!.toLowerCase()).toList();
//       return searchFields.any((field) => field.contains(lowerQuery));
//     }).toList();
//     isFilterActive = true;
//     filteredPosts = matched;
//     emit(MotorZoneGetAllPostsSuccessState());
//   }

//   Future<void> refreshPosts() async {
//     final bool isRental = businessGate == 'Rental';
//     final apiGate = isRental ? 'Sell' : businessGate;
//     final gateKey = "$subCategoryId-$apiGate";

//     _allPostsByGate.remove(gateKey);
//     _lastIdMap.remove(gateKey);
//     _lastDateMap.remove(gateKey);
//     _lastPriorityMap.remove(gateKey);
//     _hasMoreMap.remove(gateKey);
//     _totalCountMap.remove(gateKey);

//     await getPosts(
//       mainCategoryId: mainCategoryId!,
//       subCategoryId: subCategoryId!,
//       businessGate: businessGate!,
//       conditionMotor: conditionMotor,
//       refresh: true,
//     );
//   }
// }

import 'dart:developer';

import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/app_cache_service.dart';
import '../../../../../core/cache_helper.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../post/model/post_model.dart';
import '../../damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_state.dart';

/// ✅ REWRITE: SellCubit used to call a different endpoint
/// (Posts/GetByCategoryAndGatePerformance) with no ConditionMotor filter
/// at all, producing a different result set than MotorZoneCubit (which
/// calls Posts/GetByFilter once per condition and merges). That mismatch
/// — not just missing pagination — is why the bottom-nav Sell/Rent tabs
/// showed different posts (including stray "string" test posts) than the
/// homepage Trade/Rental pages. This rewrite fetches through the exact
/// same endpoint, same params, same per-condition aggregation strategy
/// as MotorZoneCubit, so the two are backed by identical data.
class SellCubit extends Cubit<MotorZoneState> {
  final ScrollController scrollController = ScrollController();
  final Dio dio;
  SellCubit(this.dio) : super(MotorZoneInitial());
  static SellCubit get(context) => BlocProvider.of(context);

  bool _isManualScroll = false;
  bool get isManualScroll => _isManualScroll;

  void scrollToIndex(int index) {
    final position = index * 400;
    scrollController.animateTo(
      position.toDouble(),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void setManualScroll(bool value) {
    _isManualScroll = value;
  }

  int? mainCategoryId;
  int? subCategoryId;
  String? businessGate; // 'Sell' or 'Rental', as set by SellScreen
  String? conditionMotor; // kept for API compatibility; aggregation ignores it

  // Per (mainCat-subCat-gate-condition) storage — identical shape to
  // MotorZoneCubit._postsMap, so both cubits behave the same way.
  final Map<String, List<Post>> _postsMap = {};
  final Map<String, int> _lastIdMap = {};
  final Map<String, String> _lastDateMap = {};
  final Map<String, int> _lastPriorityMap = {};
  final Map<String, bool> _hasMoreMap = {};
  static const int pageSize = 10;
  int? lastViewedPostId;

  bool isLoading = false;
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool isFilterActive = false;
  List<Post>? filteredPosts;
  bool issortcoloractive = false;

  Future<void> increaseViewCount(int postId) async {
    if (lastViewedPostId == postId) return;
    lastViewedPostId = postId;
    try {
      final response = await Dio().post(
        '${ApiConstants.apiBaseUrl}Posts/IncreaseViewCount/$postId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      if (response.statusCode == 200) {
        print('View count increased for post $postId');
      } else if (response.statusCode != 404) {
        print('Failed to increase view count: ${response.statusCode}');
      }
    } catch (e) {
      print('Error increasing view count: $e');
    }
  }

  static String _diskKey(String key) => 'sell_cubit_$key';
  String _key(int mainCat, int subCat, String gate, String condition) =>
      "$mainCat-$subCat-$gate-$condition";

  /// ✅ Same aggregation semantics MotorZoneCubit uses:
  /// - Rental (subCategoryId 16): union across Sell/New, Sell/Damage,
  ///   Sell/Used, Auction/Damage, Auction/Used — exactly what
  ///   MotorZoneCubit.getAllRentalPosts() aggregates.
  /// - Sell tab: union across Sell/New, Sell/Damage, Sell/Used — the
  ///   same set a person would see cycling through Motor Zone's Sell
  ///   New/Damage/Used sub-tabs, combined into one feed.
  List<MapEntry<String, String>> _combosFor(bool isRental) {
    if (isRental) {
      return const [
        MapEntry('Sell', 'New'),
        MapEntry('Sell', 'Damage'),
        MapEntry('Sell', 'Used'),
        MapEntry('Auction', 'Damage'),
        MapEntry('Auction', 'Used'),
      ];
    }
    return const [
      MapEntry('Sell', 'New'),
      MapEntry('Sell', 'Damage'),
      MapEntry('Sell', 'Used'),
    ];
  }

  String get _effectiveUserId => CacheHelper.getData(key: 'uId') ?? guestUserId;

  Future<void> getPosts({
    required int mainCategoryId,
    required int subCategoryId,
    required String businessGate,
    String? conditionMotor,
    bool refresh = false,
  }) async {
    if (isLoading) return;

    final bool isRental = businessGate == 'Rental';
    final combos = _combosFor(isRental);
    final diskKey = _diskKey(
      "agg-$mainCategoryId-$subCategoryId-$businessGate",
    );

    if (!refresh && _hasAnyDataFor(mainCategoryId, subCategoryId, combos)) {
      emit(MotorZoneGetAllPostsSuccessState());
      return;
    }

    bool hadCache = false;
    if (!refresh) {
      final cached = await AppCacheService.getJson(diskKey);
      if (cached != null) {
        try {
          final posts = (cached as List<dynamic>)
              .map((e) => Post.fromJson(e as Map<String, dynamic>))
              .toList();
          final firstCombo = combos.first;
          _postsMap[_key(
                mainCategoryId,
                subCategoryId,
                firstCombo.key,
                firstCombo.value,
              )] =
              posts;
          emit(MotorZoneGetAllPostsSuccessState());
          hadCache = true;
          print(
            '✅ [SellCubit] Loaded ${posts.length} from disk cache: $diskKey',
          );
        } catch (e) {
          print('⚠️ [SellCubit] Disk cache parse error: $e');
        }
      }
    }

    if (!hadCache) emit(MotorZoneGetAllPostsLoadingState());
    isLoading = true;

    try {
      await Future.wait(
        combos.map(
          (c) => _fetchCombo(
            mainCategoryId: mainCategoryId,
            subCategoryId: subCategoryId,
            gate: c.key,
            condition: c.value,
          ),
        ),
      );

      final merged = getPostsToShow(businessGate, conditionMotor);

      await AppCacheService.saveJson(
        diskKey,
        merged.take(pageSize * combos.length).map((p) => p.toJson()).toList(),
      );

      if (merged.isNotEmpty) {
        emit(MotorZoneGetAllPostsSuccessState());
      } else if (!hadCache) {
        emit(
          MotorZoneGetAllPostsErrorState(
            errorMessage: "لا يوجد إعلانات في هذا القسم",
          ),
        );
      }
    } catch (e) {
      print('⚠️ [SellCubit] API error: $e');
      if (!hadCache) {
        emit(
          MotorZoneGetAllPostsErrorState(
            errorMessage: "فشل في جلب البيانات: $e",
          ),
        );
      }
    } finally {
      isLoading = false;
    }
  }

  bool _hasAnyDataFor(
    int mainCat,
    int subCat,
    List<MapEntry<String, String>> combos,
  ) {
    return combos.any((c) {
      final k = _key(mainCat, subCat, c.key, c.value);
      return _postsMap.containsKey(k) && _postsMap[k]!.isNotEmpty;
    });
  }

  /// ✅ Same endpoint, same params (MainCategoryId/SubCategoryId/
  /// BusinessGate/ConditionMotor/UserId/lastId/lastPriority/pageSize)
  /// that MotorZoneCubit._loadPostsForType uses.
  Future<void> _fetchCombo({
    required int mainCategoryId,
    required int subCategoryId,
    required String gate,
    required String condition,
  }) async {
    final key = _key(mainCategoryId, subCategoryId, gate, condition);
    try {
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
        queryParameters: {
          'MainCategoryId': mainCategoryId,
          'SubCategoryId': subCategoryId,
          'BusinessGate': gate,
          'ConditionMotor': condition,
          'UserId': _effectiveUserId,
          'lastId': 0,
          'lastPriority': 0,
          'pageSize': pageSize,
        },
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

        print('✅ [SellCubit] $key → ${posts.length} posts');
      } else if (!_postsMap.containsKey(key)) {
        _postsMap[key] = [];
      }
    } catch (e) {
      print('⚠️ [SellCubit] _fetchCombo error for $key: $e');
      if (!_postsMap.containsKey(key)) _postsMap[key] = [];
    }
  }

  /// ✅ Advances whichever combo(s) still have more, same cursor-based
  /// pagination MotorZoneCubit.loadMorePosts uses.
  Future<void> loadMorePosts({
    required int mainCategoryId,
    required int subCategoryId,
    required String businessGate,
    String? conditionMotor,
  }) async {
    if (_isLoadingMore || isLoading) return;

    final bool isRental = businessGate == 'Rental';
    final combos = _combosFor(isRental);
    final loadable = combos.where((c) {
      final k = _key(mainCategoryId, subCategoryId, c.key, c.value);
      return _hasMoreMap[k] ?? false;
    }).toList();
    if (loadable.isEmpty) return;

    _isLoadingMore = true;
    try {
      await Future.wait(
        loadable.map(
          (c) => _loadMoreCombo(
            mainCategoryId: mainCategoryId,
            subCategoryId: subCategoryId,
            gate: c.key,
            condition: c.value,
          ),
        ),
      );
      emit(MotorZoneGetAllPostsSuccessState());
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> _loadMoreCombo({
    required int mainCategoryId,
    required int subCategoryId,
    required String gate,
    required String condition,
  }) async {
    final key = _key(mainCategoryId, subCategoryId, gate, condition);
    try {
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetByFilter',
        queryParameters: {
          'MainCategoryId': mainCategoryId,
          'SubCategoryId': subCategoryId,
          'BusinessGate': gate,
          'ConditionMotor': condition,
          'UserId': _effectiveUserId,
          'lastId': _lastIdMap[key] ?? 0,
          if ((_lastDateMap[key] ?? '').isNotEmpty)
            'lastDate': _lastDateMap[key],
          'lastPriority': _lastPriorityMap[key] ?? 0,
          'pageSize': pageSize,
        },
      );

      if (response.statusCode == 200) {
        final json = response.data as Map<String, dynamic>;
        final data = json['result'] ?? [];
        final pagination = json['pagination'] as Map<String, dynamic>?;
        final newPosts = (data as List)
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
      }
    } catch (e) {
      print('⚠️ [SellCubit] _loadMoreCombo error for $key: $e');
    }
  }

  bool hasMorePosts({
    required int mainCategoryId,
    required int subCategoryId,
    required String businessGate,
    String? conditionMotor,
  }) {
    final bool isRental = businessGate == 'Rental';
    return _combosFor(isRental).any((c) {
      final k = _key(mainCategoryId, subCategoryId, c.key, c.value);
      return _hasMoreMap[k] ?? false;
    });
  }

  /// ✅ Merges the relevant combos, deduped by post id — same shape as
  /// MotorZoneCubit.getAllRentalPosts()/getPostsToShow().
  List<Post> getPostsToShow([String? gate, String? condition]) {
    if (mainCategoryId == null || subCategoryId == null) return [];
    final g = gate ?? businessGate ?? 'Sell';
    final bool isRental = g == 'Rental';
    final combos = _combosFor(isRental);

    final seenIds = <int>{};
    final merged = <Post>[];
    for (final c in combos) {
      final k = _key(mainCategoryId!, subCategoryId!, c.key, c.value);
      for (final p in (_postsMap[k] ?? [])) {
        final id = p.post?.id;
        if (id == null || seenIds.add(id)) merged.add(p);
      }
    }
    return merged;
  }

  void setCategory(int mainId, int subId) {
    mainCategoryId = mainId;
    subCategoryId = subId;
  }

  void setBusinessGate(String? type) {
    businessGate = type;
    loadPostsForCurrentCategory();
  }

  void setConditionMotor(String type) {
    conditionMotor = type;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  void loadPostsForCurrentCategory() {
    if (mainCategoryId != null &&
        subCategoryId != null &&
        businessGate != null) {
      getPosts(
        mainCategoryId: mainCategoryId!,
        subCategoryId: subCategoryId!,
        businessGate: businessGate!,
        conditionMotor: conditionMotor,
      );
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

  Future<void> restoreLastCategory() async {
    final mainId = CacheHelper.getData(key: 'lastMainCategoryId');
    final subId = CacheHelper.getData(key: 'lastSubCategoryId');

    if (mainId != null && subId != null) {
      final int mainIdInt = mainId is int
          ? mainId
          : int.tryParse(mainId.toString()) ?? 0;
      final int subIdInt = subId is int
          ? subId
          : int.tryParse(subId.toString()) ?? 0;

      if (mainIdInt > 0 && subIdInt > 0) {
        setCategory(mainIdInt, subIdInt);
        getPosts(
          mainCategoryId: mainIdInt,
          subCategoryId: subIdInt,
          businessGate: businessGate ?? 'Sell',
        );
      }
    } else if (mainCategoryId != null && subCategoryId != null) {
      getPosts(
        mainCategoryId: mainCategoryId!,
        subCategoryId: subCategoryId!,
        businessGate: businessGate ?? 'Sell',
      );
    }
  }

  void applyFilterWithCustomList({
    required String type,
    required String condition,
    required List<Post> customPosts,
  }) {
    isFilterActive = true;
    filteredPosts = customPosts;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  void clearFilters() {
    isFilterActive = false;
    issortcoloractive = false;
    filteredPosts = null;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  void performVoiceSearch(String query) {
    if (query.isEmpty) return;
    final lowerQuery = query.toLowerCase();
    final allPosts = getPostsToShow(businessGate, conditionMotor);
    final matched = allPosts.where((post) {
      final p = post.post;
      if (p == null) return false;
      final searchFields = <String?>[
        p.carMake,
        p.carModel,
        p.carTrim,
        p.specsTrim,
        p.bodyCategory,
      ].where((s) => s != null).map((s) => s!.toLowerCase()).toList();
      return searchFields.any((field) => field.contains(lowerQuery));
    }).toList();
    isFilterActive = true;
    filteredPosts = matched;
    emit(MotorZoneGetAllPostsSuccessState());
  }

  Future<void> refreshPosts() async {
    if (mainCategoryId == null || subCategoryId == null || businessGate == null)
      return;

    final bool isRental = businessGate == 'Rental';
    for (final c in _combosFor(isRental)) {
      final k = _key(mainCategoryId!, subCategoryId!, c.key, c.value);
      _postsMap.remove(k);
      _lastIdMap.remove(k);
      _lastDateMap.remove(k);
      _lastPriorityMap.remove(k);
      _hasMoreMap.remove(k);
    }

    await getPosts(
      mainCategoryId: mainCategoryId!,
      subCategoryId: subCategoryId!,
      businessGate: businessGate!,
      conditionMotor: conditionMotor,
      refresh: true,
    );
  }
}
