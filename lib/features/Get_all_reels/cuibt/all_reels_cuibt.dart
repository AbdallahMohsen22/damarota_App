// lib/features/Get_all_reels/cuibt/all_reels_cuibt.dart
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../like_on_reels_story/cuibt/reel_interaction/reel_reaction_type.dart';
import 'all_reels_state.dart';
import '../../reels/model/reels_model.dart';

class AllReelsCubit extends Cubit<AllReelsState> {
  final Dio _dio;

  AllReelsCubit(this._dio) : super(ReelsInitial());

  static AllReelsCubit get(context) => BlocProvider.of(context);

  final ScrollController scrollController = ScrollController();

  final Map<String, List<Reel>> _reelsCache = {};
  static int refreshVersion = 0;

  List<Reel> _onlyValid(List<Reel> reels) {
    final now = DateTime.now();
    return reels.where((r) {
      final created = r.reel.createdAt.subtract(const Duration(hours: -4));
      return now.difference(created).inHours < 24;
    }).toList();
  }

  void updateReels(List<Reel> newReels) {
    emit(ReelsLoaded(newReels)); // caller-provided, already fresh — leave as-is
  }

  // Future<void> fetchReels({
  //   required int catId,
  //   String? userId,
  //   String? gate,
  //   String? condition,
  //   int page = 1,
  //   int pageSize = 10,
  //   bool forceRefresh = false,
  // }) async {
  //   final key =
  //       '${catId}_${userId ?? ''}_${gate ?? ''}_${condition ?? ''}_${page}_$pageSize';
  //   final diskKey = AppCacheService.allReelsKey(key);

  //   if (!forceRefresh && _reelsCache.containsKey(key)) {
  //     if (!isClosed) emit(ReelsLoaded(_onlyValid(_reelsCache[key]!)));
  //     _refreshFromApi(
  //       key: key,
  //       diskKey: diskKey,
  //       catId: catId,
  //       userId: userId,
  //       gate: gate,
  //       condition: condition,
  //       page: page,
  //       pageSize: pageSize,
  //     );
  //     return;
  //   }

  //   bool hadCache = false;
  //   if (!forceRefresh) {
  //     final cached = await AppCacheService.getJsonIfFresh(diskKey);
  //     if (cached != null) {
  //       try {
  //         final data = ReelResponse.fromJson({'reel': cached});
  //         final reversed = data.reel.reversed.toList();
  //         _reelsCache[key] = reversed;
  //         if (!isClosed) emit(ReelsLoaded(_onlyValid(reversed)));
  //         hadCache = true;
  //       } catch (e) {
  //         print('⚠️ [AllReels] Disk cache parse error: $e');
  //       }
  //     }
  //   }

  //   if (!hadCache) {
  //     if (!isClosed) emit(ReelsLoading());
  //   }

  //   await _refreshFromApi(
  //     key: key,
  //     diskKey: diskKey,
  //     catId: catId,
  //     userId: userId,
  //     gate: gate,
  //     condition: condition,
  //     page: page,
  //     pageSize: pageSize,
  //     hadCache: hadCache,
  //   );
  // }

  Future<void> fetchReels({
    required int catId,
    String? userId,
    String? gate,
    String? condition,
    int page = 1,
    int pageSize = 10,
    bool forceRefresh = false,
  }) async {
    final effectiveUserId = (userId != null && userId.isNotEmpty)
        ? userId
        : guestUserId;
    final key =
        '${catId}_${effectiveUserId}_${gate ?? ''}_${condition ?? ''}_${page}_$pageSize';
    final diskKey = AppCacheService.allReelsKey(key);

    // Step 1: in-memory cache
    if (!forceRefresh && _reelsCache.containsKey(key)) {
      if (!isClosed) emit(ReelsLoaded(_onlyValid(_reelsCache[key]!)));
      _refreshReelsFromApi(
        key: key,
        diskKey: diskKey,
        catId: catId,
        userId: effectiveUserId ?? '',
        gate: gate,
        condition: condition,
        page: page,
        pageSize: pageSize,
        hadCache: true,
      );
      return;
    }

    // Step 2: disk cache
    bool hadCache = false;
    if (!forceRefresh) {
      final cached = await AppCacheService.getJson(diskKey);
      if (cached != null) {
        try {
          final data = ReelResponse.fromJson({'reel': cached});
          final reversed = data.reel.toList();
          _reelsCache[key] = reversed;
          if (!isClosed) emit(ReelsLoaded(_onlyValid(reversed)));
          hadCache = true;
        } catch (e) {
          print('⚠️ [AllReels] Disk cache parse error: $e');
        }
      }
    }

    if (!hadCache) {
      if (!isClosed) emit(ReelsLoading());
    }

    await _refreshReelsFromApi(
      key: key,
      diskKey: diskKey,
      catId: catId,
      userId: effectiveUserId ?? '',
      gate: gate,
      condition: condition,
      page: page,
      pageSize: pageSize,
      hadCache: hadCache,
    );
  }

  Future<void> _refreshReelsFromApi({
    required String key,
    required String diskKey,
    required int catId,
    required String userId,
    String? gate,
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
        '${ApiConstants.apiBaseUrl}ReelsAndStories/GetAllReels',
        options: Options(headers: headers),
        queryParameters: {
          'catId': catId,
          'UserId': userId,
          if (gate != null && gate.isNotEmpty) 'Gate': gate,
          if (condition != null && condition.isNotEmpty) 'Condition': condition,
          'page': page,
          'pageSize': pageSize,
        },
      );

      final json = response.data as Map<String, dynamic>;
      final rawList = json['reel'];
      if (rawList == null) {
        _reelsCache[key] = [];
        await AppCacheService.saveJson(diskKey, []);
        if (!isClosed) emit(ReelsLoaded([]));
        return;
      }
      final data = ReelResponse.fromJson(json);
      final reversed = data.reel.toList();

      _reelsCache[key] = reversed;
      await AppCacheService.saveJson(diskKey, rawList);

      if (!isClosed) emit(ReelsLoaded(_onlyValid(reversed)));
    } catch (error) {
      if (!hadCache && !isClosed) {
        emit(ReelsError("Connection error: $error"));
      }
    }
  }

  void updateReelViewCount(int reelId, int newViewCount) {
    if (state is ReelsLoaded) {
      final reelsList = List<Reel>.from((state as ReelsLoaded).reels);
      final index = reelsList.indexWhere((reel) => reel.reel.storyId == reelId);
      if (index != -1) {
        reelsList[index] = reelsList[index].copyWith(
          reel: reelsList[index].reel.copyWith(viewCount: newViewCount),
        );
        emit(ReelsLoaded(reelsList));
      }
    }
  }

  void updateReelReaction(int reelId, int newCount, ReelReactionType type) {
    if (state is ReelsLoaded) {
      final reelsList = List<Reel>.from((state as ReelsLoaded).reels);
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
        emit(ReelsLoaded(reelsList));
      }
    }
  }

  void clearCache() {
    _reelsCache.clear();
  }

  void clearCacheForCategory(int catId) {
    final prefix = '${catId}_';
    _reelsCache.removeWhere((key, value) => key.startsWith(prefix));
  }
}
