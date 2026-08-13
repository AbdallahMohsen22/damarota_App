// import 'package:bloc/bloc.dart';
// import 'package:damarota_new/core/networking/api_constants.dart';
// import 'package:dio/dio.dart';
//
// import 'mention_state.dart';
//
// class MentionRequest {
//   final String description;
//   final String userOwnerMentionId;
//   final String userMentionId;
//   final int postId;
//
//   MentionRequest({
//     required this.description,
//     required this.userOwnerMentionId,
//     required this.userMentionId,
//     required this.postId,
//   });
//
//   // Convert MentionRequest to a map for the request body
//   Map<String, dynamic> toJson() {
//     return {
//       'Description': description,
//       'UserOwnerMentionId': userOwnerMentionId,
//       'UserMentionId': userMentionId,
//       'PostId': postId,
//     };
//   }
// }
//
//
// class MentionCubit extends Cubit<MentionState> {
//   MentionCubit() : super(MentionInitial());
//
//   final Dio _dio = Dio();
//
//   Future<void> sendMention(MentionRequest mentionRequest) async {
//     emit(MentionLoading());
//
//     try {
//       final response = await _dio.post(
//         "${ApiConstants.apiBaseUrl}Posts/AddMentionForUser",
//         data: FormData.fromMap(mentionRequest.toJson()),
//       );
//
//       // Handle success
//       if (response.statusCode == 200) {
//         emit(MentionSuccess("Mention sent successfully!"));
//       } else {
//         emit(MentionError("Failed to send mention."));
//       }
//     } catch (e) {
//       emit(MentionError(e.toString()));
//     }
//   }
// }
