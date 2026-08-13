import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/shared_constants.dart';
import '../../auth/login/model/UserModel.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import 'confirmation_waiting_state.dart';
import '../../../../core/cache_helper.dart';
import '../../../../core/networking/api_constants.dart';
import 'package:dio/dio.dart';

class ConfirmationWaitingCubit extends Cubit<ConfirmationWaitingState> {
  ConfirmationWaitingCubit() : super(ConfirmationInitial());

  Timer? _timer;

  Future<void> checkEmailConfirmed() async {
    emit(ConfirmationLoading());

    final email = await CacheHelper.getData(key: "email");
    final password = await CacheHelper.getData(key: "password");
    print("Email from cache: $email");
    print("Password from cache: $password");

    if (email == null || password == null) {
      emit(ConfirmationError("لا يوجد بريد إلكتروني أو كلمة مرور محفوظة"));
      return;
    }

    try {
      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };

      var data = FormData.fromMap({
        'Email': email.trim(),
        'Password': password.trim(),
      });

      var dio = Dio();
      var response = await dio.request(
        '${ApiConstants.apiBaseUrl}${ApiConstants.login}',
        options: Options(
          method: 'POST',
          headers: headers,
        ),
        data: data,
      );

      if (response.statusCode == 200) {
        print("API Response login=====>>>> ${response.data}");
        userModel = UserModel.fromJson(response.data);
        print('UserModel result: ${userModel!.result!}');
        print('EmailConfirmed: ${userModel!.result!.emailConfirmed}');
        print('Roles: ${userModel?.result?.roles}');
        print('Response data: ${response.data}');
        print('Result: ${response.data['result']}');
        if (userModel == null || userModel!.result == null) {
          emit(ConfirmationError("بيانات المستخدم غير متوفرة"));
          return;
        }

        final isConfirmed = userModel!.result!.emailConfirmed ?? false;

        if (isConfirmed) {
          CacheHelper.saveData(key: "uId", value: userModel!.result!.id);
          CacheHelper.saveData(
              key: "Roles", value: userModel!.result!.roles!.first);
          CacheHelper.saveData(
              key: "userName", value: userModel!.result!.username);
          CacheHelper.saveData(
              key: "userToken", value: userModel!.result!.token);
          CacheHelper.saveData(
              key: "emailConfirmed", value: userModel!.result!.emailConfirmed);
          CacheHelper.saveData(key: 'isAuth', value: true);
          CacheHelper.saveData(key: 'isSignIn', value: true);
          CacheHelper.saveData(key: 'email', value: userModel!.result!.email);

          userName = CacheHelper.getData(key: "userName");
          uId = CacheHelper.getData(key: "uId");
          roles = CacheHelper.getData(key: "Roles");
          userToken = CacheHelper.getData(key: "userToken");
          isAuth = CacheHelper.getData(key: "isAuth");
          isSignIn = CacheHelper.getData(key: "isSignIn");
          emailConfirmed = CacheHelper.getData(key: "emailConfirmed");
          useremail = CacheHelper.getData(key: "email");
          emit(ConfirmationEmailConfirmed());
          _timer?.cancel();
        } else {
          print('Email not confirmed');
          emit(ConfirmationEmailUnconfirmed());
        }
      } else {
        emit(ConfirmationError("فشل في التحقق من البريد الإلكتروني"));
      }
    } catch (e) {
      if (e is DioException) {
        if (e.response != null) {
          print("Status Code: ${e.response!.statusCode}");
          print("Response Data: ${e.response!.data}");

          if (e.response!.data.toString().contains('Email not confirmed yet')) {
            emit(ConfirmationError(
                "Your email has not been verified yet.\nPlease wait while it gets activated.\nIf it takes too long, contact us at: 00971526712812"));

            return;
          }

          if (e.response!.statusCode == 400) {
            final msg = e.response!.data['messages'];
            emit(ConfirmationError(msg));
            return;
          } else {
            emit(ConfirmationError(e.message ?? "حدث خطأ"));
            return;
          }
        } else {
          emit(ConfirmationError(e.message ?? "حدث خطأ"));
          return;
        }
      } else {
        emit(ConfirmationError("خطأ غير معروف"));
      }
    }
  }

  void startCheckingPeriodically() {
    _timer?.cancel(); // إلغاء المؤقت القديم إذا وُجد
    _timer = Timer.periodic(
        const Duration(seconds: 10), (_) => checkEmailConfirmed());
    checkEmailConfirmed(); // أول تحقق مباشر عند البدء
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
