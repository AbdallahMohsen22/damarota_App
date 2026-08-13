import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dio/dio.dart';

import '../../../../core/networking/api_constants.dart';

part 'changepassword_state.dart';

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit() : super(ChangePasswordInitial());

  final Dio _dio = Dio();
  final String _baseUrl = '${ApiConstants.apiBaseUrl}Email/'; // تأكد أن "Email/" يحتوي على ChangePassword

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
    required String useremail,
  }) async {
    emit(ChangePasswordLoading());

    try {
      final response = await _dio.put(
        '${_baseUrl}ChangePassword',
        data: FormData.fromMap({
          'Email': useremail,
          'OldPassword': currentPassword,
          'NewPassword': newPassword,
          'ConfirmPassword': confirmPassword,
        }),
        options: Options(
          headers: {
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
          },
        ),
      );

      if (response.data['success'] == true) {
        emit(ChangePasswordSuccess(response.data['message']));
      } else {
        emit(ChangePasswordFailure(
          response.data['message'] ?? 'Unexpected error',
          code: response.data['code'],
        ));
      }
    } on DioException catch (e) {
      final responseData = e.response?.data;
      final errorMessage = responseData?['message'] ?? 'Failed to change password. Please try again.';
      final errorCode = responseData?['code'];

      emit(ChangePasswordFailure(errorMessage, code: errorCode));
    } catch (e) {
      emit(ChangePasswordFailure('Unexpected error. Please try again.'));
    }
  }


}
