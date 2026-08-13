import 'dart:developer';

import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/app_cache_service.dart';
import '../../../core/live_updates_bus.dart';
import '../../post/model/post_model.dart';

abstract class AddTodayMotorStates {}

class AddTodayMotorInitial extends AddTodayMotorStates {}

class AddTodayMotorLoading extends AddTodayMotorStates {}

class AddTodayMotorSuccess extends AddTodayMotorStates {
  final int postId;
  AddTodayMotorSuccess(this.postId);
}

class AddTodayMotorError extends AddTodayMotorStates {
  final String error;
  AddTodayMotorError(this.error);
}

class AddTodayMotorPostsLoading extends AddTodayMotorStates {}

class AddTodayMotorPostsLoaded extends AddTodayMotorStates {
  final List<Post> posts;
  AddTodayMotorPostsLoaded(this.posts);
}

class AddTodayMotorPostsError extends AddTodayMotorStates {
  final String error;
  AddTodayMotorPostsError(this.error);
}

/////////////////////////////////////////////

abstract class TodayMotorStates {}

class TodayMotorInitial extends TodayMotorStates {}

class TodayMotorLoading extends TodayMotorStates {}

class TodayMotorLoaded extends TodayMotorStates {
  final List<Post> posts;
  TodayMotorLoaded(this.posts);
}

class TodayMotorError extends TodayMotorStates {
  final String error;
  TodayMotorError(this.error);
}

///////////////////////////////////////////////////////

class AddTodayMotorCubit extends Cubit<AddTodayMotorStates> {
  AddTodayMotorCubit() : super(AddTodayMotorInitial());

  static AddTodayMotorCubit get(BuildContext context) =>
      BlocProvider.of(context);

  late List<Post> _posts = [];

  List<Post> get posts => _posts;

  Future<void> fetchPosts(String userId) async {
    emit(AddTodayMotorPostsLoading());

    try {
      var headers = {
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Content-Type': 'application/json',
      };

      // ✅ 1) جلب كل بوستات اليوزر
      final response = await Dio().get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyPosts',
        queryParameters: {'UserId': userId},
        options: Options(headers: headers),
      );

      if (response.statusCode != 200) {
        emit(
          AddTodayMotorPostsError(
            "Failed to fetch posts: ${response.statusCode}",
          ),
        );
        return;
      }

      final data = response.data['posts'];
      List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
        data,
      );
      final allPosts = mapList.map((json) => Post.fromJson(json)).toList();

      // ✅ 2) جلب البوستات اللي عندها Turbo فعّال حاليًا (السيرفر بيرجّع
      // البوستات اللي الـ 24 ساعة بتاعتها لسه سارية بس، فمش محتاجين نحسب
      // فرق الوقت إحنا من عندنا)
      Set<int> activeTurboPostIds = {};
      try {
        final turboResponse = await Dio().get(
          '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyTodayMotor',
          queryParameters: {'UserId': userId},
          options: Options(headers: headers),
        );
        if (turboResponse.statusCode == 200) {
          final List<dynamic> turboJson = turboResponse.data['posts'] ?? [];
          activeTurboPostIds = turboJson
              .map((p) => p['post']?['id'])
              .where((id) => id != null)
              .map<int>((id) => id as int)
              .toSet();
        }
      } catch (e) {
        // لو الـ request ده فشل، منمنعش المستخدم من إضافة أي بوست بسبب خطأ شبكة جانبي
        print('⚠️ [AddTodayMotor] Failed to fetch active turbo posts: $e');
      }

      // ✅ 3) استبعاد المباع (sold == true) + استبعاد اللي عنده Turbo فعّال حاليًا
      _posts = allPosts.where((post) {
        final isSold = post.post?.sold == true;
        final hasActiveTurbo = activeTurboPostIds.contains(post.post?.id);
        return !isSold && !hasActiveTurbo;
      }).toList();

      emit(AddTodayMotorPostsLoaded(_posts));
    } catch (error) {
      emit(AddTodayMotorPostsError("An unexpected error occurred: $error"));
    }
  }

  Future<void> addPostToToday({
    required String userId,
    required int postId,
  }) async {
    print("🚀 [TodayMotor] ========== Starting addPostToToday ==========");
    print("📋 Parameters: userId=$userId, postId=$postId");

    emit(AddTodayMotorLoading());
    try {
      print("🔍 [TodayMotor] Checking if post already exists...");
      final checkUrl = '${ApiConstants.apiBaseUrl}TodayMotor/GetAllTodayMotor';
      final checkResponse = await Dio().get(
        checkUrl,
        queryParameters: {'UserId': userId},
      );

      if (checkResponse.statusCode == 200) {
        final List<dynamic> postsJson = checkResponse.data['posts'] ?? [];
        // final exists = postsJson.any((post) => post['Post']['Id'] == postId);
        final exists = postsJson.any((post) => post['post']?['id'] == postId);

        if (exists) {
          removePostFromList(postId);
          emit(AddTodayMotorError('هذا المنشور مضاف بالفعل ولا تزال صالحاً.'));
          return;
        }
      } else {
        emit(AddTodayMotorError('فشل في التحقق من المنشورات الحالية'));
        return;
      }

      final addUrl = '${ApiConstants.apiBaseUrl}TodayMotor/AddTodayMotor';
      final formData = FormData.fromMap({
        'UserId': userId,
        'MotorZoneRentExportPostsId': postId,
        'PlatPostsId': null,
      });

      final response = await Dio().post(
        addUrl,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) => true,
        ),
        data: formData,
      );

      print("✅ Add Response: ${response.statusCode} — ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 500) {
        print("🎉 [TodayMotor] Success! Post $postId added to Today Motor");
        removePostFromList(postId);

        // ✅ Invalidate ALL TodayMotor disk caches + set global refresh flag
        await TodayMotorCubit.invalidateAllDiskCache();
        TodayMotorCubit.needsGlobalRefresh = true;
        LiveUpdatesBus.notifyTodayMotorAdded();
        TodayMotorCubit.refreshVersion++;

        emit(AddTodayMotorSuccess(postId));
      } else {
        String errorMessage = 'فشل في الإضافة';
        try {
          if (response.data is Map<String, dynamic>) {
            errorMessage =
                response.data['message'] ??
                response.data['error'] ??
                response.statusMessage ??
                errorMessage;
          } else if (response.data is String) {
            errorMessage = response.data as String;
          }
        } catch (_) {}
        emit(AddTodayMotorError(errorMessage));
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        removePostFromList(postId);
        await TodayMotorCubit.invalidateAllDiskCache();
        TodayMotorCubit.needsGlobalRefresh = true;
        LiveUpdatesBus.notifyTodayMotorAdded();
        TodayMotorCubit.refreshVersion++;
        emit(AddTodayMotorSuccess(postId));
        return;
      }
      String errorMessage =
          e.response?.statusMessage ?? "Network or server error";
      emit(AddTodayMotorError(errorMessage));
    } catch (e) {
      emit(AddTodayMotorError('حدث خطأ: $e'));
    }
  }

  void removePostFromList(int? postId) {
    if (postId == null) return;
    _posts.removeWhere((post) => post.post?.id == postId);
    emit(AddTodayMotorPostsLoaded(_posts));
  }
}

/////////////////////////////////////////////////////
class TodayMotorCubit extends Cubit<TodayMotorStates> {
  TodayMotorCubit() : super(TodayMotorInitial());

  static TodayMotorCubit get(context) => BlocProvider.of(context);

  // ✅ Global flag — set true after any turbo is added from AddTodayMotors.
  // MotorZoneScreen and TodayMotorsScreen check this on init/resume
  // and force-refresh if true, then reset it to false.
  static bool needsGlobalRefresh = false;
  static int refreshVersion = 0;

  final Map<String, List<Post>> _todayMotorCache = {};

  static String _diskKey(String key) => 'today_motor_$key';

  // ✅ Clears ALL today_motor_* disk cache entries
  static Future<void> invalidateAllDiskCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith('app_cache_today_motor_'))
          .toList();
      for (final k in keys) {
        await prefs.remove(k);
      }
      print(
        '✅ [TodayMotor] All disk cache invalidated (${keys.length} entries)',
      );
    } catch (e) {
      print('⚠️ [TodayMotor] Cache invalidation error: $e');
    }
  }

  Future<void> getAllTodayMotor({
    required int subCatId,
    String? userId,
    String? businessGate,
    bool forceRefresh = false,
  }) async {
    if (!isClosed) emit(TodayMotorLoading());
    try {
      final dio = Dio();
      final effectiveUserId = (userId != null && userId.isNotEmpty)
          ? userId
          : guestUserId;
      final queryParams = <String, dynamic>{
        'subCatId': subCatId,
        'UserId': effectiveUserId,
      };
      if (businessGate != null && businessGate.trim().isNotEmpty) {
        queryParams['BusinessGate'] = businessGate;
      }

      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}TodayMotor/GetAllTodayMotor',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> postsJson = response.data['posts'] ?? [];
        final posts = postsJson.map((p) => Post.fromJson(p)).toList();
        if (!isClosed) emit(TodayMotorLoaded(posts));
      } else {
        if (!isClosed)
          emit(TodayMotorError('Failed to load posts: ${response.statusCode}'));
      }
    } catch (e) {
      if (!isClosed) emit(TodayMotorError('Error: $e'));
    }
  }

  Future<void> _refreshTodayMotorFromApi({
    required String key,
    required String diskKey,
    required int subCatId,
    String? userId,
    String? businessGate,
    bool hadCache = true,
  }) async {
    try {
      final dio = Dio();
      final effectiveUserId = (userId != null && userId.isNotEmpty)
          ? userId
          : guestUserId;
      final queryParams = <String, dynamic>{
        'subCatId': subCatId,
        'UserId': effectiveUserId,
      };
      if (businessGate != null && businessGate.trim().isNotEmpty) {
        queryParams['BusinessGate'] = businessGate;
      }

      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}TodayMotor/GetAllTodayMotor',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> postsJson = response.data['posts'] ?? [];
        final posts = postsJson.map((p) => Post.fromJson(p)).toList();
        _todayMotorCache[key] = posts;

        await AppCacheService.saveJson(
          diskKey,
          posts.map((p) => p.toJson()).toList(),
        );

        if (!isClosed) emit(TodayMotorLoaded(posts));
        print('✅ [TodayMotor] API refreshed: ${posts.length}');
      } else {
        if (!hadCache && !isClosed) {
          emit(TodayMotorError('Failed to load posts: ${response.statusCode}'));
        }
      }
    } catch (e) {
      print('⚠️ [TodayMotor] API error: $e');
      if (!hadCache && !isClosed) emit(TodayMotorError('Error: $e'));
    }
  }

  void clearCache() {
    _todayMotorCache.clear();
  }

  void clearCacheForCategory(int subCatId) {
    final prefix = '${subCatId}_';
    _todayMotorCache.removeWhere((key, value) => key.startsWith(prefix));
  }
}
