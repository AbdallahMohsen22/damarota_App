import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/post_plate_jobs_form/plate/plate_post_create_dto.dart';
import 'package:dio/dio.dart';

/// Service for PlatePostsController API.
class PlatePostsService {
  PlatePostsService([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;


  Future<Map<String, dynamic>> addPlatePost(PlatePostCreateDTO dto) async {

    final res = await _dio.post<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddPost}',
      data: dto.toJsonPascalCase(),
      options: Options(
        contentType: Headers.jsonContentType,
        receiveDataWhenStatusError: true,
      ),
    );
    print("addPlatePost res: ${res.data}");
    return res.data ?? {};
  }

  /// UpdatePost [FromBody] PlatePostCreateDTO, id in path, userId query
  Future<void> updatePlatePost(
    int postId,
    String userId,
    PlatePostCreateDTO dto,
  ) async {
    await _dio.put<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsUpdatePost}/$postId',
      queryParameters: {'userId': userId},
      data: dto.toJsonPascalCase(),
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  /// GetOnePost id, UserId query
  Future<Map<String, dynamic>> getOnePlatePost(
      int postId, String userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsGetOnePost}',
      queryParameters: {'id': postId, 'UserId': userId},
    );
    return res.data ?? {};
  }

  /// GetOnePostForUser – for the post owner
  Future<Map<String, dynamic>> getOnePlatePostForUser(
    int postId,
    String userId,
  ) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsGetOnePostForUser}',
      queryParameters: {'id': postId, 'UserId': userId},
    );
    return res.data ?? {};
  }

  /// GetAllPosts UserId query
  Future<Map<String, dynamic>> getAllPlatePosts(String userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsGetAllPosts}',
      queryParameters: {'UserId': userId},
    );
    return res.data ?? {};
  }

  /// DeletePost id, userId query
  Future<void> deletePlatePost(int postId, String userId) async {
    await _dio.delete<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsDeletePost}',
      queryParameters: {'id': postId, 'userId': userId},
    );
  }

  /// AddPostOnSold id, userId
  Future<void> markSold(int postId, String userId) async {
    await _dio.put<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsSoldPost}/$postId',
      queryParameters: {'userId': userId},
    );
  }

  /// ReturnPostFromSold
  Future<void> returnFromSold(int postId, String userId) async {
    await _dio.put<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsReturnFromSold}/$postId',
      queryParameters: {'userId': userId},
    );
  }

  /// AddLike [FromForm] PlatPostId, UserId
  Future<void> addLike(int platPostId, String userId) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddLike}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// DeleteLike
  Future<void> deleteLike(int platPostId, String userId) async {
    await _dio.delete<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsDeleteLike}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// AddSave
  Future<void> addSave(int platPostId, String userId) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddSave}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// DeleteSave
  Future<void> deleteSave(int platPostId, String userId) async {
    await _dio.delete<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsDeleteSave}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// AddCall, AddShare, AddWhatsApp
  Future<void> addCall(int platPostId, String userId) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddCall}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  Future<void> addShare(int platPostId, String userId) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddShare}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  Future<void> addWhatsApp(int platPostId, String userId) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddWhatsApp}',
      data: {'PlatPostId': platPostId, 'UserId': userId},
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// AddMention [FromForm] PlatPostId, UserOwnerMentionId, UserMentionId, Description
  Future<void> addMention({
    required int platPostId,
    required String userOwnerMentionId,
    required String userMentionId,
    String? description,
  }) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddMention}',
      data: {
        'PlatPostId': platPostId,
        'UserOwnerMentionId': userOwnerMentionId,
        'UserMentionId': userMentionId,
        if (description != null && description.isNotEmpty) 'Description': description,
      },
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }

  /// AddReport [FromForm] PlatPostId, UserId, Title
  Future<void> addReport(int platPostId, String userId, String title) async {
    await _dio.post<dynamic>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.platePostsAddReport}',
      data: {
        'PlatPostId': platPostId,
        'UserId': userId,
        'Title': title,
      },
      options: Options(contentType: 'application/x-www-form-urlencoded'),
    );
  }
}
