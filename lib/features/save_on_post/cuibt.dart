import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../../core/networking/api_constants.dart';

class SavePostCubit extends Cubit<bool> {
  SavePostCubit() : super(false); // Initial state: not saved

  final Dio _dio = Dio();

  Future<void> toggleSavePost({
    required int postId,
    required String userId})
  async {
    emit(!state); // Optimistic UI update
    try {
      if (state) {
        // Save the post
        final response = await _dio.post(
          '${ApiConstants.apiBaseUrl}SavePosts/AddSaveOnPosts',
          data: {
            'PostId': postId,
            'UserId': userId,
          },
        );

        if (response.data['message'] == "Post Is Not Found..!") {
          emit(!state); // Revert state if save fails
        }
      } else {
        // Delete the saved post
        await _dio.post(
          '${ApiConstants.apiBaseUrl}SavePosts/DeleteSave',
          data: {
            'PostId': postId,
            'UserId': userId,
          },
        );
      }
    } catch (e) {
      emit(!state); // Revert state on error
    }
  }
}
