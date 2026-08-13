import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import '../model/post_thumbnail_model.dart';

// One state class is enough — just hold a nullable map
class PostThumbnailState {
  /// postId → list of thumbnail URLs
  final Map<int, List<String>> thumbnails;
  const PostThumbnailState(this.thumbnails);
}

class PostThumbnailCubit extends Cubit<PostThumbnailState> {
  PostThumbnailCubit(this._dio) : super(const PostThumbnailState({}));

  final Dio _dio;

  /// Already-fetched post ids — avoids duplicate calls
  final Set<int> _fetched = {};

  Future<void> fetchThumbnails(int postId) async {
    if (_fetched.contains(postId)) return;
    _fetched.add(postId);

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.getPostThumbnails}$postId',
      );
      if (response.statusCode == 200) {
        final model = PostThumbnailModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        final updated = Map<int, List<String>>.from(state.thumbnails)
          ..[postId] = model.thumbnails;
        emit(PostThumbnailState(updated));
      }
    } catch (_) {
      // silently ignore — full images will still load
    }
  }

  List<String>? thumbnailsFor(int postId) => state.thumbnails[postId];
}
