import 'package:dio/dio.dart';

import '../../features/myfollowing/model/FollowedUser.dart';
import '../networking/api_constants.dart';

class FollowService {
  final Dio dio;

  FollowService(this.dio);

  Future<List<FollowedUser>> getMyFollowingWithBeepStatus(
    String userId,
    int storyId,
  ) async {
    try {
      final response = await dio.get(
        "${ApiConstants.apiBaseUrl}Profile/GetFollowingWithBeepedStatusForStory?userId=$userId&storyId=$storyId",
      );

      final List data = response.data['result'];
      return data.map((e) => FollowedUser.fromJson(e)).toList();
    } catch (e) {
      print("❌ Error fetching following list with beep status: $e");
      return [];
    }
  }

  Future<List<FollowedUser>> getMyFollowingWithBeepStatusForPost(
    String userId,
    int postId,
  ) async {
    try {
      final response = await dio.get(
        "${ApiConstants.apiBaseUrl}Profile/GetFollowingWithBeepedStatusForPost?userId=$userId&postId=$postId",
      );

      final List data = response.data['result'];
      return data.map((e) => FollowedUser.fromJson(e)).toList();
    } catch (e) {
      print("❌ Error fetching following list with beep status for post: $e");
      return [];
    }
  }
}
