import 'package:dio/dio.dart';
import 'package:damarota_new/core/networking/api_constants.dart';

class GuestAuthService {
  final Dio _dio = Dio();

  /// Login as guest with phone number
  /// Returns: {token, role, message}
  Future<Map<String, dynamic>> guestLogin({required String phoneNumber}) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}GuestAuth/login',
        data: {
          'phoneNumber': phoneNumber,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to login as guest: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception(
        'Guest login error: ${e.response?.data?['message'] ?? e.message}',
      );
    }
  }

  /// Track guest user interaction (call, whatsapp, share)
  /// type can be: "call", "whatsapp", "share"
  Future<Map<String, dynamic>> trackGuestInteraction({
    required int postId,
    required String type,
  }) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}GuestAuth/track',
        queryParameters: {
          'postId': postId,
          'type': type,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to track guest interaction: ${response.statusMessage}',
        );
      }
    } on DioException catch (e) {
      throw Exception(
        'Track interaction error: ${e.response?.data?['message'] ?? e.message}',
      );
    }
  }
}
