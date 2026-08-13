import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../core/networking/api_constants.dart';
import '../../../../core/shared_constants.dart';
import 'account_manage_state.dart';

class AccountCubit extends Cubit<AccountState> {
  AccountCubit() : super(AccountInitial());

  static AccountCubit get(context) => BlocProvider.of(context);

  Future<void> deleteAccount(String userId, BuildContext context) async {
    emit(AccountDeletingState());
    try {
      // بناء الرابط الكامل لحذف المستخدم
      final deleteUrl = '${ApiConstants.apiBaseUrl}Admin/delete-user/$userId';

      var headers = {
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Content-Type': 'application/json',
      };

      log('Delete Account URL: $deleteUrl');
      log('User ID: $userId');

      var dio = Dio();
      var response = await dio.delete(
        deleteUrl,
        options: Options(headers: headers),
      );

      log('Delete Account Response Status: ${response.statusCode}');
      log('Delete Account Response Data: ${response.data}');

      if (response.statusCode == 200) {
        emit(AccountDeletedState());
        Constants.showToast(
            msg: "تم حذف الحساب بنجاح",
            gravity: ToastGravity.BOTTOM,
            color: Colors.green);

        /// تسجيل الخروج بعد حذف الحساب بنجاح
        Constants.signOut(context, isDeleted: true);
      } else {
        final errorMessage = response.data?['message'] ??
            response.statusMessage ??
            "فشل حذف الحساب";
        log('Delete Account Failed: $errorMessage');
        emit(AccountDeleteFailedState(errorMessage));

        Constants.showToast(
            msg: errorMessage, gravity: ToastGravity.BOTTOM, color: Colors.red);
      }
    } catch (e) {
      log('Delete Account Error: ${e.toString()}');

      String errorMessage = "حدث خطأ أثناء حذف الحساب";
      if (e is DioException) {
        if (e.response != null) {
          errorMessage = e.response?.data?['message'] ??
              e.response?.statusMessage ??
              "فشل حذف الحساب";
          log('DioException Response: ${e.response?.data}');
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          errorMessage = "انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى";
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = "لا يوجد اتصال بالإنترنت";
        }
      }

      emit(AccountDeleteFailedState(errorMessage));

      Constants.showToast(
          msg: errorMessage, gravity: ToastGravity.BOTTOM, color: Colors.red);
    }
  }
}
