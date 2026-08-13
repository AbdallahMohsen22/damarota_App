import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/stories/cuibt/stories_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/cache_helper.dart';
import '../../../core/data/local_categories_data.dart';
import '../../../core/helpers/push_notifications.dart';
import '../../../core/live_updates_bus.dart';
import '../../../core/networking/api_constants.dart';
import '../../Get_all_stories/cuibt/all_stories_cuibt.dart';
import '../../home/screens/main_screens_of_nav_bar/model/Notification_repository.dart';
import '../model/stories_model.dart';

class StoriesCubit extends Cubit<StoriesState> {
  final Dio _dio;
  final String _baseUrl =
      '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyStories?userid=';

  final NotificationRepository _notificationRepo;

  StoriesCubit(this._dio)
    : _notificationRepo = NotificationRepository(CacheHelper.prefs),
      super(StoriesInitial());

  static StoriesCubit? get(context) => BlocProvider.of(context);

  List<File> storyFiles = [];
  TextEditingController titleController = TextEditingController();
  String? currentGate;
  String? currentCondition;
  final userId = CacheHelper.getData(key: "uId");

  List<Story> _onlyValid(List<Story> stories) {
    final now = DateTime.now();
    return stories.where((s) {
      final created = s.story.createdAt.subtract(const Duration(hours: -4));
      return now.difference(created).inHours < 24;
    }).toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // fetchStories  –  Stale-While-Revalidate
  // ─────────────────────────────────────────────────────────────────────────
  /// نفس نمط fetchReels:
  /// 1. اعرض Cache فوراً إذا كان موجوداً.
  /// 2. استدعِ الـ API في الخلفية وحدّث الـ UI بصمت.
  Future<void> fetchStories(String userId) async {
    final cacheKey = AppCacheService.storiesKey(userId);

    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final data = StoryResponse.fromJson({'story': cached});
        final reversed = data.story.reversed.toList();
        emit(StoriesLoaded(_onlyValid(reversed)));
        hadCache = true;
      } catch (e) {
        print('⚠️ [Stories] Cache parse error: $e');
      }
    } else {
      emit(StoriesLoading());
    }

    // ── الخطوة 2: API في الخلفية ─────────────────────────────────────────
    try {
      String contentTypeBody = 'application/json';
      var headers = {
        ApiConstants.contentTypeTitle: contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };
      final response = await _dio.get(
        '$_baseUrl$userId',
        options: Options(headers: headers),
      );

      final data = StoryResponse.fromJson(response.data);
      final reversedStories = data.story.reversed.toList();

      final rawList = response.data['story'];
      if (rawList != null) {
        await AppCacheService.saveJson(cacheKey, rawList);
      }

      emit(StoriesLoaded(_onlyValid(reversedStories)));
    } catch (error) {
      if (!hadCache) {
        emit(StoriesError(error.toString()));
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // بقية الدوال بدون تغيير
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> editStory({
    required int storyId,
    required String title,
    required String? gate,
    required String? condition,
    required List<File> newFiles,
    required List<String> deletedPaths,
  }) async {
    emit(EditStoryLoading());
    try {
      var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
      var formData = FormData.fromMap({
        'Titel': title.trim(),
        if (gate != null && gate.isNotEmpty) 'Gate': gate,
        if (condition != null && condition.isNotEmpty) 'Condition': condition,
      });
      if (newFiles.isNotEmpty) {
        final file = newFiles.first;
        formData.files.add(
          MapEntry('StoryFile', await MultipartFile.fromFile(file.path)),
        );
      }
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/UpdateStory?storyId=$storyId&userId=$userId',
        options: Options(headers: headers),
        data: formData,
      );
      if (response.statusCode == 200) {
        Constants.showToast(msg: "تم التعديل بنجاح");
        emit(EditStorySuccess());
      } else {
        emit(EditStoryError("فشل في التعديل"));
      }
    } catch (e) {
      emit(EditStoryError("حدث خطأ: $e"));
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
          final StoriesLoaded loadedState = state as StoriesLoaded;
          final storyIndex = loadedState.stories.indexWhere(
            (story) => story.story.storyId == storyId,
          );
          if (storyIndex != -1) {
            final updatedStory = loadedState.stories[storyIndex].copyWith(
              story: loadedState.stories[storyIndex].story.copyWith(
                viewCount: loadedState.stories[storyIndex].story.viewCount + 1,
              ),
            );
            emit(StoryViewed(storyId, updatedStory.story.viewCount));
          }
        }
      }
    } catch (e) {
      print('Error sending view: $e');
    }
  }

  Future<int?> getSubCategoryId(
    String mainCategoryName,
    String subCategoryName,
  ) async {
    emit(GetSubCategoryIdLoading());
    try {
      final subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
        mainCategoryName,
        subCategoryName,
      );
      if (subCategoryId != null) {
        emit(GetSubCategoryIdSuccess(subCategoryId));
        return subCategoryId;
      } else {
        emit(GetSubCategoryIdError('SubCategory not found'));
        return null;
      }
    } catch (e) {
      emit(GetSubCategoryIdError(e.toString()));
      return null;
    }
  }

  Future<void> addStories(int catId) async {
    emit(AddStoriesInitial());
    try {
      if (storyFiles.isEmpty) {
        emit(AddStoriesError("No files selected"));
        return;
      }

      final token = CacheHelper.getData(key: 'userToken') ?? '';
      print(
        '🔑 [AddStory] token=${token.isEmpty ? "EMPTY!" : token.substring(0, 20)}...',
      );
      print('👤 [AddStory] uId=$uId | catId=$catId');

      var headers = {
        'Authorization': 'Bearer $token',
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
      };

      final firstFile = storyFiles.first;
      print('📁 [AddStory] file path=${firstFile.path}');
      print('📁 [AddStory] file exists=${await firstFile.exists()}');

      final userCity =
          GlobalCacheHelper.getData('profileBusinessCity') ??
          GlobalCacheHelper.getData('profileBusinessZone') ??
          'Sell';
      final userGate =
          GlobalCacheHelper.getData('profileBusinessGate') ?? 'Sell';
      final gate = userCity == 'Trade' ? userGate : userCity;
      final titel = titleController.text.trim();

      print(
        '🏙️ [AddStory] userCity=$userCity | userGate=$userGate | gate=$gate',
      );
      print('📝 [AddStory] Titel=$titel');

      var formData = FormData.fromMap({'Titel': titel, "Gate": gate});
      formData.files.add(
        MapEntry('StoryFile', await MultipartFile.fromFile(firstFile.path)),
      );

      final url =
          '${ApiConstants.apiBaseUrl}${ApiConstants.addStories}?Userid=$uId&catId=$catId';
      print('🌐 [AddStory] URL=$url');
      print(
        '📦 [AddStory] formData fields=${formData.fields.map((e) => '${e.key}=${e.value}').toList()}',
      );
      print(
        '📦 [AddStory] formData files=${formData.files.map((e) => e.key).toList()}',
      );

      var dio = Dio();
      var response = await dio.post(
        url,
        options: Options(headers: headers),
        data: formData,
      );

      print('✅ [AddStory] statusCode=${response.statusCode}');
      print('✅ [AddStory] responseData=${response.data}');

      if (response.statusCode == 200) {
        await sendNotify(
          "New Story Added",
          "${CacheHelper.getData(key: 'userName')} added a new story",
        );
        AllStoriesCubit.refreshVersion++;
        LiveUpdatesBus.notifyStoriesAdded();
        emit(AddStoriesSuccess());
      } else if (response.statusCode == 500) {
        await sendNotify(
          "New Story Added",
          "${CacheHelper.getData(key: 'userName')} added a new story",
        );
        AllStoriesCubit.refreshVersion++;
        LiveUpdatesBus.notifyStoriesAdded();
        emit(AddStoriesSuccess());
      } else {
        emit(AddStoriesError("Failed with status: ${response.statusMessage}"));
      }
    } on DioException catch (e) {
      print('❌ [AddStory] DioException status=${e.response?.statusCode}');
      print('❌ [AddStory] DioException message=${e.message}');
      print('❌ [AddStory] DioException responseData=${e.response?.data}');
      print('❌ [AddStory] DioException headers=${e.response?.headers}');

      if (e.response?.statusCode == 500) {
        await sendNotify(
          "New Story Added",
          "${CacheHelper.getData(key: 'userName')} added a new story",
        );
        AllStoriesCubit.refreshVersion++;
        LiveUpdatesBus.notifyStoriesAdded();
        emit(AddStoriesSuccess());
        return;
      }
      String errorMessage = "Network or server error";
      if (e.message != null) errorMessage = "Network error: ${e.message}";
      emit(AddStoriesError(errorMessage));
    } catch (e) {
      print('❌ [AddStory] Unexpected error type=${e.runtimeType}');
      print('❌ [AddStory] Unexpected error=$e');
      emit(AddStoriesError("Unexpected error: ${e.toString()}"));
    }
  }

  Future<void> deleteStory(int storyId, String userId) async {
    emit(StoriesDeleting());
    try {
      final response = await _dio.delete(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/DeleteStoryAndReels/$storyId',
      );
      if (response.statusCode == 200) {
        if (state is StoriesLoaded) {
          final currentStories = (state as StoriesLoaded).stories;
          final updatedStories = currentStories
              .where((story) => story.story.storyId != storyId)
              .toList();
          emit(StoriesDeletedSuccess(updatedStories));

          // تحديث الـ Cache بعد الحذف
          await AppCacheService.saveJson(
            AppCacheService.storiesKey(userId),
            updatedStories.map((s) => s.toJson()).toList(),
          );
        }
      }
    } catch (error) {
      emit(StoriesError('Failed to delete story: ${error.toString()}'));
    }
  }
}
