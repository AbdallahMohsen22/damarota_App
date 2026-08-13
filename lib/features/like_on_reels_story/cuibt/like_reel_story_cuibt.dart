import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as context;

import '../../../core/shared_constants.dart';
import '../../reels/cuibt/reels_cuibt.dart';
import '../../reels/model/reels_model.dart';
import '../../stories/model/stories_model.dart';

class LikeReelStoryState {
  final bool isLiked;
  final int likeCount;
  final int callCount;
  final int shareCount;
  final int whatsAppCount;
  final int beepCount;

  LikeReelStoryState({
    required this.isLiked,
    required this.likeCount,
    required this.callCount,
    required this.shareCount,
    required this.whatsAppCount,
    required this.beepCount,
  });

  LikeReelStoryState copyWith({
    bool? isLiked,
    int? likeCount,
    int? callCount,
    int? shareCount,
    int? whatsAppCount,
    int? beepCount,
  }) {
    return LikeReelStoryState(
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      callCount: callCount ?? this.callCount,
      shareCount: shareCount ?? this.shareCount,
      whatsAppCount: whatsAppCount ?? this.whatsAppCount,
      beepCount: beepCount ?? this.beepCount,
    );
  }
}

class LikeReelStoryCubit extends Cubit<Map<int, LikeReelStoryState>> {
  final Dio _dio = Dio();
  bool _initialized = false;

  LikeReelStoryCubit() : super({});

  bool isInitializedFor(List<Reel> reels) {
    return _initialized &&
        reels.every((r) => state.containsKey(r.reel.storyId));
  }

  void updateLocalState({
    required int storyId,
    required bool isLiked,
    required int likeCount,
    required int callCount,
    required int shareCount,
    required int whatsAppCount,
    required int beepCount,
  }) {
    emit({
      ...state,
      storyId: LikeReelStoryState(
        isLiked: isLiked,
        likeCount: likeCount,
        callCount: callCount,
        shareCount: shareCount,
        whatsAppCount: whatsAppCount,
        beepCount: beepCount,
      ),
    });
  }

  void initializeFromReels(List<Reel> reels) {
    final Map<int, LikeReelStoryState> newState = {};
    for (var reel in reels) {
      if (!state.containsKey(reel.reel.storyId)) {
        newState[reel.reel.storyId] = LikeReelStoryState(
          isLiked: reel.reel.isLike ?? false,
          likeCount: reel.reel.likeCount ?? 0,
          callCount: reel.reel.countCall ?? 0,
          shareCount: reel.reel.countShare ?? 0,
          whatsAppCount: reel.reel.countWhatsApp ?? 0,
          beepCount: reel.reel.countBeep ?? 0,
        );
      }
    }

    emit({
      ...state,
      ...newState,
    });
  }

  void initializeFromServer(List<Story> stories, {bool replace = false}) {
    final Map<int, LikeReelStoryState> newState = {};
    for (var story in stories) {
      // تجنب الكتابة على حالة القصة إذا كانت موجودة مسبقاً
      if (!state.containsKey(story.story.storyId) || replace) {
        newState[story.story.storyId] = LikeReelStoryState(
          isLiked: story.story.isLike ?? false,
          likeCount: story.story.likeCount ?? 0,
          callCount: story.story.countCall ?? 0,
          shareCount: story.story.countShare ?? 0,
          whatsAppCount: story.story.countWhatsApp ?? 0,
          beepCount: story.story.countBeep ?? 0,
        );
      }
    }
    print("✅ تم تهيئة بيانات القصص في LikeReelStoryCubit:");
    for (var entry in newState.entries) {
      print(
          "Story ID: ${entry.key}, Like Count: ${entry.value.likeCount}, Is Liked: ${entry.value.isLiked}");
    }

    emit({
      if (!replace) ...state, // احتفظ بالحالات القديمة
      ...newState, // أضف الحالات الجديدة
    });
  }

  Future<void> toggleLike(int storyId, String userId) async {
    final currentState = state[storyId] ??
        LikeReelStoryState(
          isLiked: false,
          likeCount: 0,
          callCount: 0,
          shareCount: 0,
          whatsAppCount: 0,
          beepCount: 0,
        );
    final bool newIsLiked = !currentState.isLiked;
    print("🔄 بدء تعديل الإعجاب - Story ID: $storyId");
    print(
        "الحالة الحالية - Is Liked: ${currentState.isLiked}, Like Count: ${currentState.likeCount}");
    try {
      print("toggleLike newIsLiked ======>>>> $newIsLiked");
      if (newIsLiked) {
        await _addLike(storyId, userId);
      } else {
        await _removeLike(storyId, userId);
      }
      final int newLikeCount =
          newIsLiked ? currentState.likeCount + 1 : currentState.likeCount - 1;
      emit({
        ...state,
        storyId: currentState.copyWith(
          isLiked: newIsLiked,
          likeCount: newLikeCount,
        ),
      });
    } catch (e) {
      print("Error toggling like: $e");
    }
  }

  Future<void> _addLike(int storyId, String userId) async {
    final formData = FormData();
    formData.fields.addAll([
      MapEntry('StoryId', storyId.toString()),
      MapEntry('UserId', userId),
    ]);
    final response = await _dio.post(
      "${ApiConstants.apiBaseUrl}LikeOnStories/AddLikesOnStoryAndReels",
      data: formData,
      options: Options(
        headers: {
          'accept': 'text/plain',
          'Content-Type': 'application/json',
        },
      ),
    );
    print("Server responded with: ${response.statusCode} ${response.data}");
  }

  Future<void> _removeLike(int storyId, String userId) async {
    final formData = FormData();
    formData.fields.addAll([
      MapEntry('StoryId', storyId.toString()),
      MapEntry('UserId', userId),
    ]);
    final response = await _dio.delete(
      "${ApiConstants.apiBaseUrl}LikeOnStories/DeleteLike",
      data: formData,
      options: Options(
        headers: {
          'accept': 'text/plain',
          'Content-Type': 'application/json',
        },
      ),
    );
    print("Delete Like Response: ${response.statusCode} - ${response.data}");
  }

  // --- تفاعلات الاتصال والمشاركة ---
  Future<void> sendInteraction({
    required String endpoint,
    required String userId,
    required int postId,
    required Function(LikeReelStoryState) onInteractionUpdate,
    LikeReelStoryState? fallbackState,
  }) async {
    final currentState = state[postId] ?? fallbackState;
    if (currentState != null) {
      emit({
        ...state,
        postId: onInteractionUpdate(currentState),
      });
    }

    try {
      final formData = FormData.fromMap({
        'UserId': userId,
        'PostId': postId,
      });

      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/$endpoint',
        data: formData,
      );
      print("API sendInteraction response ======>>>> ${response.data}");

      final message = response.data['message'] ?? 'تمت العملية بنجاح';
      Constants.showToast(msg: message); // ← تأكد أن لديك دالة showToast
    } catch (e) {
      if (currentState != null) {
        emit({
          ...state,
          postId: currentState,
        });
      }

      final errorMessage = e is DioError
          ? (e.response?.data?["message"] ?? e.message)
          : e.toString();
      Constants.showToast(msg: "حدث خطأ أثناء العملية: $errorMessage");
    }
  }

  Future<void> addCall({
    required String userId,
    required int postId,
    LikeReelStoryState? fallbackState,
  }) async {
    print("📞 بدء تفاعل الاتصال - Story ID: $postId");

    await sendInteraction(
      endpoint: 'AddCallOnStory',
      userId: userId,
      postId: postId,
      fallbackState: fallbackState,
      onInteractionUpdate: (state) =>
          state.copyWith(callCount: state.callCount + 1),
    );
    print("✅ تم تنفيذ تفاعل الاتصال - Story ID: $postId");
  }

  Future<void> addShare({required String userId, required int postId}) async {
    await sendInteraction(
      endpoint: 'AddShareOnStory',
      userId: userId,
      postId: postId,
      onInteractionUpdate: (state) =>
          state.copyWith(shareCount: state.shareCount + 1),
    );
  }

  Future<void> addWhatsApp({
    required String userId,
    required int postId,
    LikeReelStoryState? fallbackState,
  }) async {
    await sendInteraction(
      endpoint: 'AddWhatsAppOnStory',
      userId: userId,
      postId: postId,
      fallbackState: fallbackState,
      onInteractionUpdate: (state) =>
          state.copyWith(whatsAppCount: state.whatsAppCount + 1),
    );
  }

  Future<void> addBeep({
    required String userId,
    required int postId,
    required String userMentionId,
    String? description,
  }) async {
    print("🔔 بدء تفاعل البيب - Story ID: $postId");
    print("🔔 بدء تفاعل البيب - userId ID: $userId");
    print("🔔 بدء تفاعل البيب - userMentionId ID: $userMentionId");

    try {
      final formData = FormData.fromMap({
        'StoryId': postId.toString(),
        'UserOwnerMentionId': userId,
        'UserMentionId': userMentionId,
        if (description != null) 'Description': description,
      });

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}ReelsAndStories/AddBeepOnStoryForUser",
        data: formData,
        options: Options(
          headers: {
            'accept': 'text/plain',
            'Content-Type': 'application/json',
          },
        ),
      );

      final currentState = state[postId];
      if (currentState != null) {
        final updatedState = currentState.copyWith(
          beepCount: currentState.beepCount + 1,
        );
        emit({
          ...state,
          postId: updatedState,
        });
      }

      final message = response.data['message'] ?? 'Beep added successfully';
      Constants.showToast(msg: message);
      print("✅ Beep interaction completed - Story ID: $postId");
    } catch (e) {
      final errorMessage = e is DioError
          ? (e.response?.data?["message"] ?? e.message)
          : e.toString();
      Constants.showToast(
          msg: "An error occurred while sending the Beep: $errorMessage");
    }
  }

  static LikeReelStoryCubit get(BuildContext context) {
    return BlocProvider.of<LikeReelStoryCubit>(context);
  }
}
