import 'package:damarota_new/features/auth/forgetpassword/cubit/resetpassword_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/networking/api_constants.dart';
import '../../../sub_categories/sub_category_screen.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit() : super(ResetPasswordInitial());

  var headers = {
    ApiConstants.tokenTitle: ApiConstants.tokenBody,
    'Content-Type': 'application/json',
  };
  var basurl = "${ApiConstants.apiBaseUrl}Email/";
  /// تحقق من وجود الحساب المرتبط بالرقم
  // Future<void> checkAccountByPhone(String phone) async {
  //   emit(ResetPasswordLoading());
  //
  //   try {
  //     final response = await dio.get(
  //       '${basurl}CheckPhoneExists',
  //       options: Options(headers: headers),
  //       queryParameters: {
  //         'phone': phone,
  //       },
  //     );
  //
  //     final exists = response.data['exists'] as bool;
  //
  //     if (exists) {
  //       emit(ResetPasswordCheckSuccess());
  //     } else {
  //       emit(ResetPasswordCheckFailure('No account found with this phone number.'));
  //     }
  //   } catch (e) {
  //     emit(ResetPasswordCheckFailure('Failed to connect. Please try again.'));
  //   }
  // }

  Future<void> checkAccountByPhone(String phone) async {
    emit(ResetPasswordLoading());

    try {
      final response = await dio.get(
        '${basurl}CheckPhoneExists',
        options: Options(headers: headers),
        queryParameters: {
          'phone': phone,
        },
      );

      final exists = response.data['exists'] as bool;

      if (exists) {
        final String? userName = response.data['userName'];
        emit(ResetPasswordCheckSuccess(userName: userName));
      } else {
        emit(ResetPasswordCheckFailure('No account found with this phone number.'));
      }
    } catch (e) {
      emit(ResetPasswordCheckFailure('Failed to connect. Please try again.'));
    }
  }


  /// إرسال كلمة المرور الجديدة
  Future<void> submitNewPassword({
    required String phone,
    required String newPassword,
    String? confirmPassword,  // يمكن استدعاء الدالة مع هذا المعامل اختياريًا
  }) async {
    emit(ResetPasswordLoading());

    try {
      final response = await dio.put(
        '${basurl}ResetPassword',
        options: Options(headers: headers),
        data: FormData.fromMap({
          'phone': phone,
          'newPassword': newPassword,
          'confirmPassword': confirmPassword ?? newPassword, // إرسال التأكيد، إذا لم يمرر استخدم نفس كلمة المرور
        }),
      );

      final success = response.data['success'] as bool;

      if (success) {
        emit(ResetPasswordUpdateSuccess());
      } else {
        emit(ResetPasswordUpdateFailure(response.data['message'] ?? 'Something went wrong.'));
      }
    } catch (e) {
      emit(ResetPasswordUpdateFailure('Failed to reset password. Please try again.'));
    }
  }

}
