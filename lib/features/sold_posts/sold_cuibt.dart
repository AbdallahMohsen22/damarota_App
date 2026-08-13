import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/shared_constants.dart';
import '../post/model/post_model.dart';

// 🧠 الحالات
abstract class AddPostOnSoldStates {}

class AddPostOnSoldInitial extends AddPostOnSoldStates {}

class AddPostOnSoldLoading extends AddPostOnSoldStates {}

class AddPostOnSoldSuccess extends AddPostOnSoldStates {}

class RemovePostFromSoldLoading extends AddPostOnSoldStates {}

class RemovePostFromSoldSuccess extends AddPostOnSoldStates {
  final List<Post> updatedSoldPosts;
  RemovePostFromSoldSuccess(this.updatedSoldPosts);
}

class AddPostOnSoldError extends AddPostOnSoldStates {
  final String error;
  AddPostOnSoldError(this.error);
}

class FetchSoldPostsLoading extends AddPostOnSoldStates {}

class FetchSoldPostsSuccess extends AddPostOnSoldStates {
  final List<Post> soldPosts;
  FetchSoldPostsSuccess(this.soldPosts);
}

class FetchSoldPostsError extends AddPostOnSoldStates {
  final String message;
  FetchSoldPostsError(this.message);
}

class AddPostOnSoldCubit extends Cubit<AddPostOnSoldStates> {
  AddPostOnSoldCubit() : super(AddPostOnSoldInitial());

  final Dio _dio = Dio();
  List<Post> soldPosts = [];

  Future<bool> addPostToSold(int postId) async {
    emit(AddPostOnSoldLoading());

    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}Posts/AddPostOnSold/$postId',
        queryParameters: {"userId": uId},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        emit(AddPostOnSoldSuccess());
        return true;
      } else {
        emit(AddPostOnSoldError('failedToMoveToSold'));
        return false;
      }
    } catch (e) {
      emit(AddPostOnSoldError('errUnexpectedOccurred'));
      return false;
    }
  }

  Future<void> removePostFromSold(int postId) async {
    emit(RemovePostFromSoldLoading());

    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}Posts/ReturnPostFromSold/$postId',
        queryParameters: {"userId": uId},
        options: Options(headers: {'Content-Type': 'application/json'}),
      );

      if (response.statusCode == 200) {
        removePostLocalById(postId);
      } else {
        emit(AddPostOnSoldError('failedToRestoreFromSold'));
      }
    } catch (e) {
      emit(AddPostOnSoldError('errUnexpectedOccurred'));
    }
  }

  Future<void> fetchSoldPosts(String userId) async {
    emit(FetchSoldPostsLoading());

    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Profile/Profile/GetAllMyPostsSold',
        queryParameters: {"UserId": userId},
        options: Options(
          headers: {ApiConstants.tokenTitle: ApiConstants.tokenBody},
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data['posts'];
        List<Map<String, dynamic>> mapList = List<Map<String, dynamic>>.from(
          data,
        );
        soldPosts = mapList.map((json) => Post.fromJson(json)).toList();
        emit(FetchSoldPostsSuccess(soldPosts));
      } else {
        emit(FetchSoldPostsError('failedToLoadSoldPosts'));
      }
    } catch (e) {
      emit(FetchSoldPostsError('errNetworkError'));
    }
  }

  void removePostLocalById(int postId) {
    soldPosts.removeWhere((post) => post.post?.id == postId);
    emit(RemovePostFromSoldSuccess(List<Post>.from(soldPosts)));
  }
}
