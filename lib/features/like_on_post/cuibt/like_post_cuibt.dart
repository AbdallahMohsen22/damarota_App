import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/networking/api_constants.dart';
import 'package:flutter/material.dart';
import '../../../core/shared_constants.dart';
import '../../post/model/post_model.dart';

class LikePostState {
  final bool isLiked;
  final bool isSaved;
  final int likeCount;
  final int saveCount;
  final int shareCount;
  final int callCount;
  final int whatsAppCount;
  final int viewCount;
  final int beepCount;

  LikePostState({
    required this.isLiked,
    required this.isSaved,
    required this.likeCount,
    required this.saveCount,
    required this.shareCount,
    required this.callCount,
    required this.whatsAppCount,
    required this.viewCount,
    required this.beepCount,
  });

  LikePostState copyWith({
    bool? isLiked,
    bool? isSaved,
    int? likeCount,
    int? saveCount,
    int? shareCount,
    int? callCount,
    int? whatsAppCount,
    int? viewCount,
    int? beepCount,
  }) {
    return LikePostState(
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      likeCount: likeCount ?? this.likeCount,
      saveCount: saveCount ?? this.saveCount,
      shareCount: shareCount ?? this.shareCount,
      callCount: callCount ?? this.callCount,
      whatsAppCount: whatsAppCount ?? this.whatsAppCount,
      viewCount: viewCount ?? this.viewCount,
      beepCount: beepCount ?? this.beepCount,
    );
  }
}

class LikeCubit extends Cubit<Map<int, LikePostState>> {
  final Dio _dio = Dio();
  bool _initialized = false;

  LikeCubit() : super({});

  /// يستخرج رسالة من أي شكل response (Map أو String أو null) بأمان
  /// من غير ما يعمل indexing مباشر على String فيرمي Exception.
  String _safeExtractMessage(
    dynamic data, {
    String key = 'Message',
    String fallback = '',
  }) {
    try {
      if (data == null) return fallback;
      if (data is Map) {
        final value = data[key] ?? data[key.toLowerCase()];
        return value?.toString() ?? fallback;
      }
      if (data is String && data.isNotEmpty) return data;
      return fallback;
    } catch (_) {
      return fallback;
    }
  }

  bool isInitializedFor(List<Post> posts) {
    return _initialized && posts.every((p) => state.containsKey(p.post?.id));
  }

  void updateLocalState({
    required int postId,
    bool? isLiked,
    bool? isSaved,
    int? likeCount,
    int? saveCount,
    int? callCount,
    int? shareCount,
    int? whatsAppCount,
    int? beepCount,
  }) {
    final currentState = state[postId];
    if (currentState == null) return;

    emit({
      ...state,
      postId: currentState.copyWith(
        isLiked: isLiked,
        isSaved: isSaved,
        likeCount: likeCount,
        saveCount: saveCount,
        callCount: callCount,
        shareCount: shareCount,
        whatsAppCount: whatsAppCount,
        beepCount: beepCount,
      ),
    });
  }

  Future<void> toggleLike(
    int postId,
    String userId,
    Post_info post,
    bool isLiked,
    bool isSaved,
  ) async {
    if (state[postId] == null) {
      print("❌ No LikeState found for post: $postId");
    } else {
      print("✅ LikeState found for post: $postId");
    }
    final currentState =
        state[postId] ??
        LikePostState(
          isLiked: isLiked,
          isSaved: isSaved,
          likeCount: post.likeCount ?? 0,
          saveCount: post.saveCount ?? 0,
          shareCount: post.countShare ?? 0,
          callCount: post.countCall ?? 0,
          whatsAppCount: post.countWhatsApp ?? 0,
          viewCount: post.countView ?? 0,
          beepCount: post.countBeep ?? 0,
        );
    final bool newIsLiked = !currentState.isLiked;
    final int newLikeCount = newIsLiked
        ? currentState.likeCount + 1
        : currentState.likeCount - 1;

    emit({
      ...state,
      postId: currentState.copyWith(
        isLiked: newIsLiked,
        likeCount: newLikeCount,
      ),
    });

    try {
      if (newIsLiked) {
        await _addLike(postId, userId);
      } else {
        await _removeLike(postId, userId);
      }
    } catch (e) {
      // التراجع عن التغيير إذا فشل الاتصال
      emit({
        ...state,
        postId: currentState.copyWith(
          isLiked: !newIsLiked,
          likeCount: currentState.likeCount,
        ),
      });
      print("❌ Error toggling like: $e");
    }
  }

  Future<void> _addLike(int postId, String userId) async {
    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Like/AddLikesOnPosts",
        data: formData,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      print("✅ Add Like Response: ${response.statusCode} - ${response.data}");
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      print("❌ Error adding like: $errorMessage");
      rethrow; // ضروري عشان toggleLike يعمل rollback للـ UI
    }
  }

  Future<void> _removeLike(int postId, String userId) async {
    try {
      final formData = FormData();
      print("🗑️ Delete Like Response: ${postId} - ${userId}");
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.delete(
        "${ApiConstants.apiBaseUrl}Like/DeleteLike",
        data: formData,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      print(
        "🗑️ Delete Like Response: ${response.statusCode} - ${response.data}",
      );
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      print("❌ Error removing like: $errorMessage");
      rethrow; // ضروري عشان toggleLike يعمل rollback للـ UI
    }
  }

  Future<void> toggleSave(
    int postId,
    String userId,
    LikePostState postState,
  ) async {
    if (state[postId] == null) {
      print("❌ No LikeState found for post: $postId");
    }
    final currentState = state[postId] ?? postState;

    final bool newIsSaved = !currentState.isSaved;
    final int newSaveCount = newIsSaved
        ? currentState.saveCount + 1
        : currentState.saveCount - 1;

    emit({
      ...state,
      postId: currentState.copyWith(
        isSaved: newIsSaved,
        saveCount: newSaveCount,
      ),
    });

    try {
      if (newIsSaved) {
        await _addSave(postId, userId);
      } else {
        await _removeSave(postId, userId);
      }
    } catch (e) {
      // التراجع عن التغيير إذا فشل الاتصال
      emit({
        ...state,
        postId: currentState.copyWith(
          isSaved: !newIsSaved,
          saveCount: currentState.saveCount,
        ),
      });
      print("❌ Error toggling save: $e");
    }
  }

  Future<void> _addSave(int postId, String userId) async {
    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}SavePosts/AddSaveOnPosts",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      print("📥 Add Save Response: ${response.statusCode} - ${response.data}");
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      print("❌ Error adding save: $errorMessage");
      rethrow;
    }
  }

  Future<void> _removeSave(int postId, String userId) async {
    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.delete(
        "${ApiConstants.apiBaseUrl}SavePosts/DeleteSave",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      print(
        "📤 Remove Save Response: ${response.statusCode} - ${response.data}",
      );
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      print("❌ Error removing save: $errorMessage");
      rethrow;
    }
  }

  Future<void> sendInteraction({
    required String endpoint,
    required String userId,
    required int postId,
    required Function(LikePostState) onInteractionUpdate,
  }) async {
    try {
      final formData = FormData.fromMap({'UserId': userId, 'PostId': postId});

      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}Posts/$endpoint',
        data: formData,
      );

      final currentState = state[postId];
      if (currentState != null) {
        final updatedState = onInteractionUpdate(currentState);
        emit({...state, postId: updatedState});
      }

      final message = _safeExtractMessage(
        response.data,
        key: 'message',
        fallback: 'تمت العملية بنجاح',
      );
      Constants.showToast(msg: message); // ← تأكد أن لديك دالة showToast
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              key: 'message',
              fallback: e.message ?? 'خطأ غير معروف',
            )
          : e.toString();
      // Constants.showToast(msg: "حدث خطأ أثناء العملية: $errorMessage");
      print("❌ Error in sendInteraction: $errorMessage");
    }
  }

  Future<void> addCall({
    required String userId,
    required int postId,
    LikePostState? fallbackState,
  }) async {
    final currentState = state[postId] ?? fallbackState;
    if (currentState != null) {
      emit({
        ...state,
        postId: currentState.copyWith(callCount: currentState.callCount + 1),
      });
    }

    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Posts/AddCallOnPosts",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      final message = _safeExtractMessage(
        response.data,
        fallback: 'Call Successfully..!',
      );
      Constants.showToast(msg: message);
      print("📞 Add Call Response: ${response.statusCode} - ${response.data}");
    } catch (e) {
      if (currentState != null) {
        emit({...state, postId: currentState});
      }

      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      // Constants.showToast(msg: "Failed to add call: $errorMessage");
      print("❌ Error adding call: $errorMessage");
    }
  }

  Future<void> addShare({required String userId, required int postId}) async {
    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Posts/AddShareOnPosts",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      final currentState = state[postId];
      if (currentState != null) {
        final updatedState = currentState.copyWith(
          shareCount: currentState.shareCount + 1,
        );
        emit({...state, postId: updatedState});
      }

      final message = _safeExtractMessage(
        response.data,
        fallback: 'Share Successfully..!',
      );
      Constants.showToast(msg: message);
      print("📤 Add Share Response: ${response.statusCode} - ${response.data}");
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      // Constants.showToast(msg: "Failed to add share: $errorMessage");
      print("❌ Error adding share: $errorMessage");
    }
  }

  Future<void> addWhatsApp({
    required String userId,
    required int postId,
    LikePostState? fallbackState,
  }) async {
    final currentState = state[postId] ?? fallbackState;
    if (currentState != null) {
      emit({
        ...state,
        postId: currentState.copyWith(
          whatsAppCount: currentState.whatsAppCount + 1,
        ),
      });
    }

    try {
      final formData = FormData();
      formData.fields.addAll([
        MapEntry('PostId', postId.toString()),
        MapEntry('UserId', userId),
      ]);

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Posts/AddWhatsAppOnPosts",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      final message = _safeExtractMessage(
        response.data,
        fallback: 'WhatsApp Successfully..!',
      );
      Constants.showToast(msg: message);
      print(
        "💬 Add WhatsApp Response: ${response.statusCode} - ${response.data}",
      );
    } catch (e) {
      if (currentState != null) {
        emit({...state, postId: currentState});
      }

      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      // Constants.showToast(msg: "Failed to add WhatsApp: $errorMessage");
      print("❌ Error adding WhatsApp: $errorMessage");
    }
  }

  Future<void> addBeep({
    required String userId,
    required int postId,
    required String userMentionId,
    String? description,
    LikePostState? fallbackState,
  }) async {
    print("🔔 بدء إرسال beep - Post ID: $postId");

    try {
      final formData = FormData.fromMap({
        'PostId': postId.toString(),
        'UserOwnerMentionId': userId,
        'UserMentionId': userMentionId,
        if (description != null) 'Description': description,
      });

      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Posts/AddMentionForUser",
        data: formData,
        options: Options(
          headers: {'accept': 'text/plain', 'Content-Type': 'application/json'},
        ),
      );

      final currentState = state[postId] ?? fallbackState;
      if (currentState != null) {
        final updatedState = currentState.copyWith(
          beepCount: currentState.beepCount + 1,
        );
        emit({...state, postId: updatedState});
      }

      Constants.showToast(msg: 'Beep has been sent successfully');
      print("✅ تم إرسال beep - Post ID: $postId - ${response.statusCode}");
    } catch (e) {
      final errorMessage = e is DioException
          ? _safeExtractMessage(
              e.response?.data,
              key: 'message',
              fallback: e.message ?? 'Unknown error',
            )
          : e.toString();
      print("❌ خطأ أثناء إرسال البيب: $errorMessage");
    }
  }

  static LikeCubit get(BuildContext context) =>
      BlocProvider.of<LikeCubit>(context);
}
