import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:damarota_new/features/reels/cuibt/reels_state.dart';
import 'package:damarota_new/features/reels/model/reels_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/cache_helper.dart';
import '../../../core/data/local_categories_data.dart';
import '../../../core/helpers/push_notifications.dart';
import '../../../core/live_updates_bus.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../Get_all_reels/cuibt/all_reels_cuibt.dart';
import '../../like_on_reels_story/cuibt/reel_interaction/reel_reaction_type.dart';

class ReelsCubit extends Cubit<ReelsState> {
  final Dio _dio;
  final String _baseUrl =
      '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyReels?userid=';

  ReelsCubit(this._dio) : super(ReelsInitial());
  static ReelsCubit? get(context) => BlocProvider.of(context);

  File? storyFile;
  File? videoFile;
  TextEditingController titleController = TextEditingController();

  final userId = CacheHelper.getData(key: "uId");

  void _emitIfOpen(ReelsState state) {
    if (!isClosed) emit(state);
  }

  List<Reel> _onlyValid(List<Reel> reels) {
    final now = DateTime.now();
    return reels.where((r) {
      final created = r.reel.createdAt.subtract(const Duration(hours: -4));
      return now.difference(created).inHours < 24;
    }).toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // fetchReels  –  Stale-While-Revalidate
  // ─────────────────────────────────────────────────────────────────────────
  /// الخوارزمية:
  /// 1. اقرأ الـ Cache فوراً وأصدر ReelsLoaded إذا كان موجوداً (عرض فوري).
  /// 2. في كل الأحوال، استدعِ الـ API في الخلفية.
  /// 3. إذا نجح الـ API → احفظ النتيجة وأصدر ReelsLoaded جديد (تحديث صامت).
  /// 4. إذا فشل الـ API وكان في cache → لا تُظهر خطأ، يبقى المستخدم يرى آخر بيانات.
  /// 5. إذا فشل الـ API ولا يوجد cache → أصدر ReelsError.
  Future<void> fetchReels(String userId) async {
    final cacheKey = AppCacheService.reelsKey(userId);

    // ── الخطوة 1: جلب Cache ──────────────────────────────────────────────
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final data = ReelResponse.fromJson({'reel': cached});
        final reversed = data.reel.reversed.toList();
        _emitIfOpen(ReelsLoaded(_onlyValid(reversed)));
        hadCache = true;
        print('✅ [Reels] Loaded ${reversed.length} reels from cache instantly');
      } catch (e) {
        print('⚠️ [Reels] Cache parse error: $e');
      }
    } else {
      // أول مرة أو بعد مسح الـ cache → أظهر loading
      _emitIfOpen(ReelsLoading());
    }

    // ── الخطوة 2: API في الخلفية ─────────────────────────────────────────
    try {
      var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
      final response = await _dio.get(
        '$_baseUrl$userId',
        options: Options(headers: headers),
      );

      final data = ReelResponse.fromJson(response.data);
      final reversedReels = data.reel.reversed.toList();

      // حفظ في Cache (الـ reel array من الـ response الخام) — raw, unfiltered
      final rawList = response.data['reel'];
      if (rawList != null) {
        await AppCacheService.saveJson(cacheKey, rawList);
      }

      // تحديث الـ UI بصمت (المستخدم لا يلاحظ أي loading)
      _emitIfOpen(ReelsLoaded(_onlyValid(reversedReels)));
      print('✅ [Reels] API refreshed: ${reversedReels.length} reels');
    } catch (error) {
      print('⚠️ [Reels] API error: $error');
      if (!hadCache) {
        // لا cache ولا API → أظهر خطأ
        _emitIfOpen(ReelsError("Connection error: $error"));
      }
      // إذا كان في cache → المستخدم يرى آخر بيانات بدون أي خطأ
    }
  }
  // ─────────────────────────────────────────────────────────────────────────
  // بقية الدوال بدون تغيير
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> editReel({
    required int reelId,
    required String newTitle,
    File? newVideoFile,
  }) async {
    _emitIfOpen(EditReelLoading());
    try {
      String contentTypeBody = 'application/json';
      var headers = {
        ApiConstants.contentTypeTitle: contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };
      var formData = FormData.fromMap({
        'ReelId': reelId,
        'NewTitle': newTitle.trim(),
      });
      if (newVideoFile != null) {
        var multipartFile = await MultipartFile.fromFile(newVideoFile.path);
        formData.files.add(MapEntry('NewVideoFile', multipartFile));
      }
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/UpdateReels?reelId=$reelId&userId=$userId',
        options: Options(headers: headers),
        data: formData,
      );
      if (response.statusCode == 200) {
        Constants.showToast(msg: "تم تعديل الريلز بنجاح");
        _emitIfOpen(EditReelSuccess());
      } else {
        _emitIfOpen(EditReelError("فشل في تعديل الريلز"));
      }
    } catch (e) {
      if (e is DioError) print("DioError: ${e.response?.data}");
      _emitIfOpen(EditReelError("حدث خطأ: $e"));
    }
  }

  Future<int?> getSubCategoryId(
    String mainCategoryName,
    String subCategoryName,
  ) async {
    _emitIfOpen(GetSubCategoryIdLoading());
    try {
      final subCategoryId = LocalCategoriesData.getSubCategoryIdByNames(
        mainCategoryName,
        subCategoryName,
      );
      if (subCategoryId != null) {
        _emitIfOpen(GetSubCategoryIdSuccess(subCategoryId));
        return subCategoryId;
      } else {
        _emitIfOpen(GetSubCategoryIdError('SubCategory not found'));
        return null;
      }
    } catch (e) {
      _emitIfOpen(GetSubCategoryIdError(e.toString()));
      return null;
    }
  }

  Future<void> deleteReel(int reelId, String userId) async {
    _emitIfOpen(ReelsDeleting());
    try {
      var headers = {ApiConstants.tokenTitle: ApiConstants.tokenBody};
      final response = await _dio.delete(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/DeleteStoryAndReels/$reelId',
        options: Options(headers: headers),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        final currentReels = (state is ReelsLoaded)
            ? (state as ReelsLoaded).reels
            : [];
        final updatedReels = currentReels
            .where((r) => r.reel.storyId != reelId)
            .toList();
        final List<Reel> reelList = updatedReels
            .map((e) => Reel.fromJson(e))
            .toList();
        // Filter here too — a delete shouldn't be the moment a different
        // stale reel slips back into view.
        _emitIfOpen(ReelsLoaded(_onlyValid(reelList)));

        await AppCacheService.saveJson(
          AppCacheService.reelsKey(userId),
          reelList.map((r) => r.toJson()).toList(),
        );
      } else {
        _emitIfOpen(ReelsError("Failed to delete reel. Please try again."));
      }
    } catch (e) {
      _emitIfOpen(ReelsError("Connection error: $e"));
    }
  }

  void updateReelViewCount(int reelId, int newViewCount) {
    if (state is ReelsLoaded) {
      final currentState = state as ReelsLoaded;
      final reelsList = List<Reel>.from(currentState.reels);
      final index = reelsList.indexWhere((reel) => reel.reel.storyId == reelId);
      if (index != -1) {
        reelsList[index] = reelsList[index].copyWith(
          reel: reelsList[index].reel.copyWith(viewCount: newViewCount),
        );
        // No filter needed — we're mutating an already-filtered list in place,
        // not re-introducing anything from cache/API.
        _emitIfOpen(ReelsLoaded(reelsList));
      }
    }
  }

  Future<void> addReels(int catId) async {
    _emitIfOpen(AddReelsInitial());
    try {
      if (videoFile == null) {
        _emitIfOpen(AddReelsError("Please select a video file"));
        return;
      }
      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };
      final userCity =
          GlobalCacheHelper.getData('profileBusinessCity') ??
          GlobalCacheHelper.getData('profileBusinessZone') ??
          'Sell';
      final userGate =
          GlobalCacheHelper.getData('profileBusinessGate') ?? 'Sell';
      var data = FormData.fromMap({
        'Titel': titleController.text.trim(),
        "Gate": userCity == 'Trade' ? userGate : userCity,
        'Condition': profileBusinessActivity1,
      });
      data.files.add(
        MapEntry('StoryFile', await MultipartFile.fromFile(videoFile!.path)),
      );
      var dio = Dio();
      final url =
          '${ApiConstants.apiBaseUrl}${ApiConstants.addReels}?Userid=$uId&catId=$catId';
      var response = await dio.post(
        url,
        options: Options(headers: headers),
        data: data,
      );
      if (response.statusCode == 200) {
        await sendNotify(
          "New Reel Added",
          "${CacheHelper.getData(key: "userName")} added a new reel",
        );
        AllReelsCubit.refreshVersion++;
        LiveUpdatesBus.notifyReelsAdded();
        _emitIfOpen(AddReelsSuccess());
      } else if (response.statusCode == 500) {
        await sendNotify(
          "New Reel Added",
          "${CacheHelper.getData(key: "userName")} added a new reel",
        );
        AllReelsCubit.refreshVersion++;
        LiveUpdatesBus.notifyReelsAdded();
        _emitIfOpen(AddReelsSuccess());
      } else {
        _emitIfOpen(
          AddReelsError("Failed to add reel: Status ${response.statusCode}"),
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        await sendNotify(
          "New Reel Added",
          "${CacheHelper.getData(key: "userName")} added a new reel",
        );
        AllReelsCubit.refreshVersion++;
        LiveUpdatesBus.notifyReelsAdded();
        _emitIfOpen(AddReelsSuccess());
        return;
      }
      String errorMessage = "Network or server error";
      if (e.message != null) errorMessage = "Network error: ${e.message}";
      _emitIfOpen(AddReelsError(errorMessage));
    } catch (e) {
      _emitIfOpen(AddReelsError("Unexpected error: ${e.toString()}"));
    }
  }

  void updateReelReaction(int reelId, int newCount, ReelReactionType type) {
    if (state is ReelsLoaded) {
      final currentState = state as ReelsLoaded;
      final reelsList = List<Reel>.from(currentState.reels);
      final index = reelsList.indexWhere((r) => r.reel.storyId == reelId);
      if (index != -1) {
        switch (type) {
          case ReelReactionType.beep:
            reelsList[index] = reelsList[index].copyWith(
              reel: reelsList[index].reel.copyWith(countBeep: newCount),
            );
            break;
          case ReelReactionType.like:
            reelsList[index] = reelsList[index].copyWith(
              reel: reelsList[index].reel.copyWith(likeCount: newCount),
            );
            break;
          case ReelReactionType.call:
            reelsList[index] = reelsList[index].copyWith(
              reel: reelsList[index].reel.copyWith(countCall: newCount),
            );
            break;
          case ReelReactionType.whatsapp:
            reelsList[index] = reelsList[index].copyWith(
              reel: reelsList[index].reel.copyWith(countWhatsApp: newCount),
            );
            break;
          case ReelReactionType.share:
            reelsList[index] = reelsList[index].copyWith(
              reel: reelsList[index].reel.copyWith(countShare: newCount),
            );
            break;
        }
        _emitIfOpen(ReelsLoaded(reelsList));
      }
    }
  }

  void updateReels(List<Reel> newReels) {
    _emitIfOpen(ReelsLoaded(newReels));
  }
}
