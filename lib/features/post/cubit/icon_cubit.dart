// import 'dart:developer';
//
// import 'package:bloc/bloc.dart';
// import 'package:damarota_new/core/networking/api_constants.dart';
// import 'package:dio/dio.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:meta/meta.dart';
//
// import '../../../core/shared_constants.dart';
// // import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
//
// part 'icon_state.dart';
//
// class IconCubit extends Cubit<IconState> {
//   IconCubit() : super(IconInitial());
//   static IconCubit get(context) => BlocProvider.of(context);
//
//   Dio dio = Dio();
//
//   /// Like On Post
//   Future likePost({required int postId}) async {
//
//     log(".......userlike............${uId}");
//     emit(LikeLoading());
//     FormData formData = FormData.fromMap({
//       'PostId': postId,
//       'UserId': uId,
//     });
//     await dio
//         .post(
//       '${ApiConstants.apiBaseUrl}${ApiConstants.likePosts}',
//       data: formData,
//     )
//         .then((value) {
//       if (value.statusCode == 200) {
//         logger.t('${value.data['message']}');
//
//         emit(LikeSuccess(msg: value.data['message']));
//         logger.t('Success');
//       } else {
//         emit(LikeFailed());
//       }
//     }).catchError((e, stackTracer) {
//       if (e is DioException) {
//         logger.e('Dio Exception ==> $e');
//         emit(LikeFailed());
//       } else {
//         logger.e('Error ==> $e');
//         logger.e('Stack Tracer ==> $stackTracer');
//         emit(LikeFailed());
//       }
//     });
//   }
//
//   /// UnLike On Post
//
//   Future unLikePost({required int postId}) async {
//     emit(LikeLoading());
//     FormData formData = FormData.fromMap({
//       'PostId': postId,
//       'UserId': uId,
//     });
//     await dio
//         .delete(
//       '${ApiConstants.apiBaseUrl}${ApiConstants.unLikePosts}',
//       data: formData,
//     )
//         .then((value) {
//       if (value.statusCode == 200) {
//         logger.t('${value.data['message']}');
//
//         emit(LikeSuccess(msg: value.data['message']));
//         logger.t('Success');
//       } else {
//         emit(LikeFailed());
//       }
//     }).catchError((e, stackTracer) {
//       if (e is DioException) {
//         logger.e('Dio Exception ==> $e');
//         emit(LikeFailed());
//       } else {
//         logger.e('Error ==> $e');
//         logger.e('Stack Tracer ==> $stackTracer');
//         emit(LikeFailed());
//       }
//     });
//   }
//
//   /// Save Post
//
//   Future savePost({required int postId}) async {
//     emit(SaveLoading());
//     FormData formData = FormData.fromMap({
//       'PostId': postId,
//       'UserId': uId,
//     });
//     await dio
//         .post(
//       '${ApiConstants.apiBaseUrl}${ApiConstants.savePost}',
//       data: formData,
//     )
//         .then((value) {
//       if (value.statusCode == 200) {
//         logger.t('${value.data['message']}');
//
//         emit(SaveSuccess(msg: value.data['message']));
//         logger.t('Success');
//       } else {
//         emit(SaveFailed());
//       }
//     }).catchError((e, stackTracer) {
//       if (e is DioException) {
//         logger.e('Dio Exception ==> $e');
//         emit(SaveFailed());
//       } else {
//         logger.e('Error ==> $e');
//         logger.e('Stack Tracer ==> $stackTracer');
//         emit(SaveFailed());
//       }
//     });
//   }
//
//   /// UnSave Post
//
//   Future unSavePost({required int postId}) async {
//     emit(SaveLoading());
//     FormData formData = FormData.fromMap({
//       'PostId': postId,
//       'UserId': uId,
//     });
//     await dio
//         .delete(
//       '${ApiConstants.apiBaseUrl}${ApiConstants.unSavePost}',
//       data: formData,
//     )
//         .then((value) {
//       if (value.statusCode == 200) {
//         logger.t('${value.data['message']}');
//
//         emit(SaveSuccess(msg: value.data['message']));
//         logger.t('Success');
//       } else {
//         emit(SaveFailed());
//       }
//     }).catchError((e, stackTracer) {
//       if (e is DioException) {
//         logger.e('Dio Exception ==> $e');
//         emit(SaveFailed());
//       } else {
//         logger.e('Error ==> $e');
//         logger.e('Stack Tracer ==> $stackTracer');
//         emit(SaveFailed());
//       }
//     });
//   }
//
//   // Future<void> shareDynamicLink(int postId) async {
//   //   final dynamicLinkParams = DynamicLinkParameters(
//   //     link: Uri.parse('https://example.com/posts/$postId'),
//   //     uriPrefix: 'https://yourapp.page.link',
//   //     androidParameters: AndroidParameters(
//   //       packageName: 'com.example.yourapp',
//   //     ),
//   //     iosParameters: IOSParameters(
//   //       bundleId: 'com.example.yourapp',
//   //     ),
//   //   );
//   //
//   //   final shortLink = await FirebaseDynamicLinks.instance.buildShortLink(dynamicLinkParams);
//   //
//   //   Share.share(
//   //     'Check out this amazing post: ${shortLink.shortUrl}',
//   //     subject: 'Amazing Post',
//   //   );
//   // }
// }
