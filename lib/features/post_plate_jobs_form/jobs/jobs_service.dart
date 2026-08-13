import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/post_plate_jobs_form/jobs/job_post_create_dto.dart';
import 'package:dio/dio.dart';

/// Service for Jobs API.
class JobsService {
  JobsService([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;

  /// GET Jobs/GetAllPosts?UserId=xxx
  Future<Map<String, dynamic>> getAllJobs(String userId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.jobsGetAllPosts}',
      queryParameters: {'UserId': userId},
    );
    return res.data ?? {};
  }

  /// POST Jobs/AddPost — body: userId, jobTitle, description, salary
  Future<Map<String, dynamic>> addJob(JobPostCreateDTO dto) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '${ApiConstants.apiBaseUrl}${ApiConstants.jobsAddPost}',
      data: dto.toJson(),
      options: Options(
        contentType: Headers.jsonContentType,
        receiveDataWhenStatusError: true,
      ),
    );
    return res.data ?? {};
  }
}
