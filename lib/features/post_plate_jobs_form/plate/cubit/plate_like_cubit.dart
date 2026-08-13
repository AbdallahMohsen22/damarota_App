import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/post/model/plate_model.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/plate_posts_service.dart';

/// State for a single plate post's like/save/counts (matches API).
class PlateLikeState {
  final bool isLiked;
  final bool isSaved;
  final int likeCount;
  final int saveCount;
  final int shareCount;
  final int callCount;
  final int whatsAppCount;
  final int beepCount;

  PlateLikeState({
    required this.isLiked,
    required this.isSaved,
    required this.likeCount,
    required this.saveCount,
    required this.shareCount,
    required this.callCount,
    required this.whatsAppCount,
    required this.beepCount,
  });

  PlateLikeState copyWith({
    bool? isLiked,
    bool? isSaved,
    int? likeCount,
    int? saveCount,
    int? shareCount,
    int? callCount,
    int? whatsAppCount,
    int? beepCount,
  }) {
    return PlateLikeState(
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      likeCount: likeCount ?? this.likeCount,
      saveCount: saveCount ?? this.saveCount,
      shareCount: shareCount ?? this.shareCount,
      callCount: callCount ?? this.callCount,
      whatsAppCount: whatsAppCount ?? this.whatsAppCount,
      beepCount: beepCount ?? this.beepCount,
    );
  }
}

/// Cubit for plate post like/save/share/call/whatsapp/beep using PlatePostsController API.
class PlateLikeCubit extends Cubit<Map<int, PlateLikeState>> {
  PlateLikeCubit([PlatePostsService? service])
      : _service = service ?? PlatePostsService(),
        super({});

  final PlatePostsService _service;

  /// Initialize state from a list of plate posts (e.g. after GetAllPosts).
  void ensureStateForPlatePosts(List<PlatePost> posts) {
    final platePosts = posts.where((p) => p.post?.id != null).toList();
    if (platePosts.isEmpty) return;
    final Map<int, PlateLikeState> next = Map.from(state);
    for (final p in platePosts) {
      final id = p.post!.id!;
      if (next.containsKey(id)) continue;
      next[id] = PlateLikeState(
        isLiked: p.isLikes ?? false,
        isSaved: p.isSave ?? false,
        likeCount: p.post!.likeCount ?? 0,
        saveCount: p.post!.saveCount ?? 0,
        shareCount: p.post!.countShare ?? 0,
        callCount: p.post!.countCall ?? 0,
        whatsAppCount: p.post!.countWhatsApp ?? 0,
        beepCount: p.post!.countBeep ?? 0,
      );
    }
    emit(next);
  }

  Future<void> toggleLike(int platPostId, String userId, bool currentLiked, PlateLikeState currentState) async {
    final newLiked = !currentLiked;
    final newCount = newLiked ? currentState.likeCount + 1 : currentState.likeCount - 1;
    emit({
      ...state,
      platPostId: currentState.copyWith(isLiked: newLiked, likeCount: newCount),
    });
    try {
      if (newLiked) {
        await _service.addLike(platPostId, userId);
      } else {
        await _service.deleteLike(platPostId, userId);
      }
    } catch (e) {
      emit({
        ...state,
        platPostId: currentState.copyWith(isLiked: !newLiked, likeCount: currentState.likeCount),
      });
      if (uId != null) Constants.showToast(msg: 'Failed to update like');
    }
  }

  Future<void> toggleSave(int platPostId, String userId, PlateLikeState currentState) async {
    final newSaved = !currentState.isSaved;
    final newCount = newSaved ? currentState.saveCount + 1 : currentState.saveCount - 1;
    emit({
      ...state,
      platPostId: currentState.copyWith(isSaved: newSaved, saveCount: newCount),
    });
    try {
      if (newSaved) {
        await _service.addSave(platPostId, userId);
      } else {
        await _service.deleteSave(platPostId, userId);
      }
    } catch (e) {
      emit({
        ...state,
        platPostId: currentState.copyWith(isSaved: !newSaved, saveCount: currentState.saveCount),
      });
      if (uId != null) Constants.showToast(msg: 'Failed to update save');
    }
  }

  Future<void> addCall(int platPostId, String userId) async {
    final currentState = state[platPostId];
    if (currentState == null) return;
    emit({
      ...state,
      platPostId: currentState.copyWith(callCount: currentState.callCount + 1),
    });
    try {
      await _service.addCall(platPostId, userId);
    } catch (e) {
      emit({
        ...state,
        platPostId: currentState.copyWith(callCount: currentState.callCount),
      });
      if (uId != null) Constants.showToast(msg: 'Failed to add call');
    }
  }

  Future<void> addShare(int platPostId, String userId) async {
    final currentState = state[platPostId];
    if (currentState == null) return;
    emit({
      ...state,
      platPostId: currentState.copyWith(shareCount: currentState.shareCount + 1),
    });
    try {
      await _service.addShare(platPostId, userId);
    } catch (e) {
      emit({
        ...state,
        platPostId: currentState.copyWith(shareCount: currentState.shareCount),
      });
      if (uId != null) Constants.showToast(msg: 'Failed to add share');
    }
  }

  Future<void> addWhatsApp(int platPostId, String userId) async {
    final currentState = state[platPostId];
    if (currentState == null) return;
    emit({
      ...state,
      platPostId: currentState.copyWith(whatsAppCount: currentState.whatsAppCount + 1),
    });
    try {
      await _service.addWhatsApp(platPostId, userId);
    } catch (e) {
      emit({
        ...state,
        platPostId: currentState.copyWith(whatsAppCount: currentState.whatsAppCount),
      });
      if (uId != null) Constants.showToast(msg: 'Failed to add WhatsApp');
    }
  }

  Future<void> addBeep({
    required int platPostId,
    required String userId,
    required String userMentionId,
    String? description,
  }) async {
    final currentState = state[platPostId];
    try {
      await _service.addMention(
        platPostId: platPostId,
        userOwnerMentionId: userId,
        userMentionId: userMentionId,
        description: description,
      );
      if (currentState != null) {
        emit({
          ...state,
          platPostId: currentState.copyWith(beepCount: currentState.beepCount + 1),
        });
      }
      Constants.showToast(msg: 'Beep sent successfully');
    } catch (e) {
      if (uId != null) Constants.showToast(msg: 'Failed to send beep');
    }
  }
}
