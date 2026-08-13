// import 'package:bloc/bloc.dart';
// import 'package:damarota_new/core/networking/api_constants.dart';
// import 'package:damarota_new/features/my_beep/cuibt/mention_state.dart';
// import 'package:dio/dio.dart';

// import '../../../core/shared_constants.dart';
// import '../../post/model/post_model.dart';
// import '../model/mention_model.dart';

// class MentionRequest {
//   final String description;
//   final String userOwnerMentionId;
//   final String userMentionId;
//   final int postId;

//   MentionRequest({
//     required this.description,
//     required this.userOwnerMentionId,
//     required this.userMentionId,
//     required this.postId,
//   });

//   // Convert MentionRequest to a map for the request body
//   Map<String, dynamic> toJson() {
//     return {'Description': description, 'PostId': postId};
//   }
// }

// class MentionCubit extends Cubit<MentionState> {
//   MentionCubit() : super(MentionInitial());

//   final Dio _dio = Dio();

//   void _emitSafely(MentionState state) {
//     if (!isClosed) emit(state);
//   }

//   int get unreadMentionsCount {
//     if (state is MentionSuccess) {
//       return (state as MentionSuccess).mentions!
//           .where((mention) => mention.isViewed != true)
//           .length;
//     }
//     return 0;
//   }

//   Future<void> deleteMention(Mention mention) async {
//     try {
//       final response = await _dio.delete(
//         '${ApiConstants.apiBaseUrl}Profile/DeleteMention',
//         queryParameters: {
//           'type': mention.type, // "post" أو "story"
//           'id': mention.id,
//         },
//       );

//       if (response.statusCode == 200 || response.statusCode == 204) {
//         if (state is MentionSuccess) {
//           final currentMentions = List<Mention>.from(
//             (state as MentionSuccess).mentions!,
//           );
//           final updatedMentions = currentMentions
//               .where((m) => m.id != mention.id)
//               .toList();

//           _emitSafely(MentionSuccess(mentions: updatedMentions));
//         }
//       } else {
//         _emitSafely(MentionError('فشل حذف التنبيه.'));
//       }
//     } catch (e) {
//       print("❌ Error deleting mention: $e");
//       _emitSafely(MentionError('حدث خطأ أثناء حذف التنبيه.'));
//     }
//   }

//   Future<void> sendMention(MentionRequest mentionRequest) async {
//     _emitSafely(MentionLoading());

//     try {
//       final response = await _dio.post(
//         "${ApiConstants.apiBaseUrl}Posts/AddMentionForUser",
//         data: FormData.fromMap(mentionRequest.toJson()),
//       );

//       // Handle success
//       if (response.statusCode == 200) {
//         _emitSafely(MentionSuccess(message: "Mention sent successfully!"));
//       } else {}
//     } catch (e) {
//       _emitSafely(MentionError(e.toString()));
//     }
//   }

//   Future<void> getMentions(String userId) async {
//     logger.i("getMentions==>>>$userId");
//     _emitSafely(MentionLoading());
//     try {
//       final response = await _dio.get(
//         '${ApiConstants.apiBaseUrl}Profile/GetAllMyMention?userId=$userId',
//       );

//       final allBeeps = (response.data['mentions'] as List)
//           .map((json) => Mention.fromJson(json))
//           .toList();
//       _emitSafely(
//         MentionSuccess(mentions: allBeeps),
//       ); // ← استخدم نفس الحالة القديمة إذا لم تغيرها
//     } catch (error) {
//       print("❌ Mention Error: $error");
//       _emitSafely(MentionError('Failed to fetch mentions.'));
//     }
//   }

//   void updateMentionAsViewedLocally(Mention mention) {
//     if (state is MentionSuccess) {
//       final currentMentions = List<Mention>.from(
//         (state as MentionSuccess).mentions!,
//       );

//       final index = currentMentions.indexWhere(
//         (m) => m.id == mention.id && m.type == mention.type,
//       );

//       if (index != -1) {
//         currentMentions[index] = currentMentions[index].copyWith(
//           isViewed: true,
//         );
//         _emitSafely(MentionSuccess(mentions: currentMentions));
//       }
//     }
//   }

//   Future<Post?> fetchPostDetails(int postId, {String? userId}) async {
//     try {
//       final response = await _dio.get(
//         '${ApiConstants.apiBaseUrl}Posts/GetPostById',
//         queryParameters: {
//           'postId': postId,
//           if (userId != null) 'userId': userId,
//         },
//       );

//       if (response.statusCode == 200 && response.data != null) {
//         // response.data هي json على شكل Map<String, dynamic>
//         return Post.fromJson(response.data);
//       }
//     } catch (e) {
//       print("Error fetching post details: $e");
//     }
//     return null;
//   }

//   Future<Map<String, dynamic>?> fetchStoryOrReelDetails(
//     int mentionId, {
//     required String userId,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '${ApiConstants.apiBaseUrl}ReelsAndStories/GetStoryOrReelById',
//         queryParameters: {'id': mentionId, 'userId': userId},
//       );

//       if (response.statusCode == 200 && response.data != null) {
//         return response
//             .data; // ← يحتوي على type, data, mainCategoryId, subCategoryId, businessGate, conditionMotor
//       }
//     } catch (e) {
//       print("Error fetching story/reel details: $e");
//     }
//     return null;
//   }
// }

import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/my_beep/cuibt/mention_state.dart';
import 'package:dio/dio.dart';

import '../../../core/shared_constants.dart';
import '../../post/model/post_model.dart';
import '../model/mention_model.dart';

class MentionRequest {
  final String description;
  final String userOwnerMentionId;
  final String userMentionId;
  final int postId;

  MentionRequest({
    required this.description,
    required this.userOwnerMentionId,
    required this.userMentionId,
    required this.postId,
  });

  // Convert MentionRequest to a map for the request body
  Map<String, dynamic> toJson() {
    return {'Description': description, 'PostId': postId};
  }
}

class MentionCubit extends Cubit<MentionState> {
  MentionCubit() : super(MentionInitial());

  final Dio _dio = Dio();

  void _emitSafely(MentionState state) {
    if (!isClosed) emit(state);
  }

  // TODO: `isViewed` no longer exists on the Mention model (the
  // GetAllMyMention response doesn't return it), so unread-count
  // tracking has no data source right now. Returning 0 until backend
  // confirms whether a read/unread flag will be added back.
  int get unreadMentionsCount {
    return 0;
  }

  Future<void> deleteMention(Mention mention) async {
    try {
      final response = await _dio.delete(
        '${ApiConstants.apiBaseUrl}Profile/DeleteMention',
        queryParameters: {
          // TODO: previously also sent 'type': mention.type to
          // distinguish a post-beep from a story-beep. `type` no
          // longer exists on the model/response — confirm with
          // backend whether DeleteMention still needs it, and if so,
          // where that value should come from now.
          'id': mention.id,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (state is MentionSuccess) {
          final currentMentions = List<Mention>.from(
            (state as MentionSuccess).mentions!,
          );
          final updatedMentions = currentMentions
              .where((m) => m.id != mention.id)
              .toList();

          _emitSafely(MentionSuccess(mentions: updatedMentions));
        }
      } else {
        _emitSafely(MentionError('فشل حذف التنبيه.'));
      }
    } catch (e) {
      print("❌ Error deleting mention: $e");
      _emitSafely(MentionError('حدث خطأ أثناء حذف التنبيه.'));
    }
  }

  Future<void> sendMention(MentionRequest mentionRequest) async {
    _emitSafely(MentionLoading());

    try {
      final response = await _dio.post(
        "${ApiConstants.apiBaseUrl}Posts/AddMentionForUser",
        data: FormData.fromMap(mentionRequest.toJson()),
      );

      // Handle success
      if (response.statusCode == 200) {
        _emitSafely(MentionSuccess(message: "Mention sent successfully!"));
      } else {}
    } catch (e) {
      _emitSafely(MentionError(e.toString()));
    }
  }

  Future<void> getMentions(String userId) async {
    logger.i("getMentions==>>>$userId");
    _emitSafely(MentionLoading());
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/GetAllMyMention?userId=$userId',
      );

      final allBeeps = (response.data['mentions'] as List)
          .map((json) => Mention.fromJson(json))
          .toList();

      _emitSafely(MentionSuccess(mentions: allBeeps));
    } catch (error) {
      print("❌ Mention Error: $error");
      _emitSafely(MentionError('Failed to fetch mentions.'));
    }
  }

  // TODO: `isViewed` no longer exists on the Mention model, so there's
  // nothing to flip locally anymore. Left as a no-op stub so call sites
  // don't break; remove entirely once you confirm read-tracking is
  // gone for good, or re-implement once backend adds the field back.
  void updateMentionAsViewedLocally(Mention mention) {}

  Future<Post?> fetchPostDetails(int postId, {String? userId}) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Posts/GetPostById',
        queryParameters: {
          'postId': postId,
          if (userId != null) 'userId': userId,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        // response.data هي json على شكل Map<String, dynamic>
        return Post.fromJson(response.data);
      }
    } catch (e) {
      print("Error fetching post details: $e");
    }
    return null;
  }

  Future<Map<String, dynamic>?> fetchStoryOrReelDetails(
    int mentionId, {
    required String userId,
  }) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}ReelsAndStories/GetStoryOrReelById',
        queryParameters: {'id': mentionId, 'userId': userId},
      );

      if (response.statusCode == 200 && response.data != null) {
        return response
            .data; // ← يحتوي على type, data, mainCategoryId, subCategoryId, businessGate, conditionMotor
      }
    } catch (e) {
      print("Error fetching story/reel details: $e");
    }
    return null;
  }
}
