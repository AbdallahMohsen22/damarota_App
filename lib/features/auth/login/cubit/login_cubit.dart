import 'package:damarota_new/core/cache_helper.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../model/UserModel.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  static LoginCubit? get(context) => BlocProvider.of(context);

  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  UserModel? userModel;
  Result? result;

  void login() async {
    emit(LoginfollowerLoadingState());
    try {
      var headers = {
        ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };

      String emailText = emailController.text.trim();
      if (emailText.contains('@gmail.com')) {
        emailText = emailText.replaceAll('@gmail.com', '@damarota.com');
      }
      if (!(emailText.contains('@damarota.com'))) {
        emailText = '$emailText@damarota.com';
      }

      print("emailText: $emailText");
      print("password: ${passwordController.text.trim()}");

      // ✅ NEW: Get Firebase token
      String? deviceToken;
      try {
        deviceToken = await FirebaseMessaging.instance.getToken();
        print("📱 Firebase Token obtained: $deviceToken");
      } catch (e) {
        print("⚠️ Could not get Firebase token: $e");
        deviceToken = "unknown"; // Fallback value
      }

      // ✅ Add Firebase token to login request
      var data = FormData.fromMap({
        'Email': emailText,
        'Password': passwordController.text.trim(),
        'DeviceToken': deviceToken ?? 'unknown', // Send Firebase token
      });

      var dio = Dio();
      final loginUrl = '${ApiConstants.baseUrl}/${ApiConstants.login}';
      print("API Call=====>>>> URL: $loginUrl");
      print("Headers: $headers");
      print("Email: $emailText");
      print("📱 Device Token: $deviceToken");

      var response = await dio.request(
        loginUrl,
        options: Options(method: 'POST', headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        print("API Response login=====>>>> ${response.data}");
        userModel = UserModel.fromJson(response.data);
        print("uId===>>${userModel!.result!.id}");
        print("roles===>>${userModel!.result!.roles!.first}");

        // Check email confirmation
        if (userModel!.result!.emailConfirmed == false) {
          emit(LoginEmailNotConfirmedState());
          Constants.showToast(
            msg: "Please confirm your email before logging in",
            gravity: ToastGravity.BOTTOM,
            color: Colors.orange,
          );
          return;
        }

        if (userModel!.result!.roles!.first == 'Subscriber') {
          emit(LoginSubscriberSuccessState());
          Constants.showToast(
            msg: "Welcome Subscriber",
            gravity: ToastGravity.BOTTOM,
          );
        } else if (userModel!.result!.roles!.first == 'User') {
          emit(LoginfollowerSuccessState());
          Constants.showToast(
            msg: "Welcome Follower",
            gravity: ToastGravity.BOTTOM,
          );
        }

        // ✅ Save user data + device token
        CacheHelper.saveData(key: "uId", value: userModel!.result!.id);
        CacheHelper.saveData(
          key: "Roles",
          value: userModel!.result!.roles!.first,
        );
        CacheHelper.saveData(
          key: "userName",
          value: userModel!.result!.username,
        );
        CacheHelper.saveData(key: "userToken", value: userModel!.result!.token);
        CacheHelper.saveData(
          key: "emailConfirmed",
          value: userModel!.result!.emailConfirmed,
        );
        CacheHelper.saveData(key: 'isAuth', value: true);
        CacheHelper.saveData(key: 'isSignIn', value: true);
        CacheHelper.saveData(key: 'email', value: userModel!.result!.email);

        // ✅ Save device token locally
        if (deviceToken != null && deviceToken != 'unknown') {
          CacheHelper.saveData(key: "device_token", value: deviceToken);
          print("✅ Device token saved locally: $deviceToken");
        }

        // Update global variables
        userName = CacheHelper.getData(key: "userName");
        uId = CacheHelper.getData(key: "uId");
        roles = CacheHelper.getData(key: "Roles");
        userToken = CacheHelper.getData(key: "userToken");
        isAuth = CacheHelper.getData(key: "isAuth");
        isSignIn = CacheHelper.getData(key: "isSignIn");
        emailConfirmed = CacheHelper.getData(key: "emailConfirmed");
        useremail = CacheHelper.getData(key: "email");
      } else {
        emit(LoginfollowerFailedState(errorMessage: response.statusMessage!));
        print(response.statusCode);
        print(response.statusMessage);
      }
    } catch (e) {
      if (e is DioException) {
        print('Error: ${e.toString()}');
        print('DioException Type: ${e.type}');
        print('Status Code: ${e.response?.statusCode}');
        print('Response Data: ${e.response?.data}');
        print('Request URL: ${e.requestOptions.uri}');

        if (e.response != null) {
          final statusCode = e.response!.statusCode;

          // Check if email is not confirmed
          if (e.response!.data.toString().contains('Email not confirmed yet')) {
            CacheHelper.saveData(
              key: "email",
              value: emailController.text.trim(),
            );
            CacheHelper.saveData(
              key: "password",
              value: passwordController.text.trim(),
            );
            CacheHelper.saveData(key: "emailConfirmed", value: false);
            emit(LoginEmailNotConfirmedState());
            Constants.showToast(
              msg: "login successful. Redirecting to confirmation page...",
              gravity: ToastGravity.BOTTOM,
              color: Colors.orange,
            );
            return;
          }

          // Handle 404 - Not Found
          if (statusCode == 404) {
            final errorMessage =
                'Login endpoint not found. Please check the API URL.\nURL: ${e.requestOptions.uri}';
            print('❌ 404 Error: $errorMessage');
            emit(
              LoginfollowerFailedState(
                errorMessage:
                    'The login service is temporarily unavailable. Please try again later.',
              ),
            );
            Constants.showToast(
              msg: 'Login service unavailable. Please contact support.',
              gravity: ToastGravity.BOTTOM,
              color: Colors.red,
            );
            return;
          }

          // Handle 400 - Bad Request
          if (statusCode == 400) {
            final errorMsg =
                e.response!.data['messages'] ??
                e.response!.data['message'] ??
                'Invalid credentials';
            print('❌ 400 Error: $errorMsg');
            emit(LoginfollowerFailedState(errorMessage: errorMsg));
            Constants.showToast(
              msg: errorMsg,
              gravity: ToastGravity.BOTTOM,
              color: Colors.red,
            );
            return;
          }

          // Handle 401 - Unauthorized
          if (statusCode == 401) {
            final errorMsg =
                'Unauthorized access. Please check your credentials.';
            print('❌ 401 Error: $errorMsg');
            emit(LoginfollowerFailedState(errorMessage: errorMsg));
            Constants.showToast(
              msg: errorMsg,
              gravity: ToastGravity.BOTTOM,
              color: Colors.red,
            );
            return;
          }

          // Handle other status codes
          final errorMsg =
              e.response!.data['messages'] ??
              e.response!.data['message'] ??
              e.response!.statusMessage ??
              'An error occurred (Status: $statusCode)';
          print('❌ Error ($statusCode): $errorMsg');
          emit(LoginfollowerFailedState(errorMessage: errorMsg));
          Constants.showToast(
            msg: errorMsg,
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
        } else {
          // No response (network error, timeout, etc.)
          final errorMsg =
              e.message ??
              'Network error. Please check your internet connection.';
          print('❌ Network Error: $errorMsg');
          print('Error Type: ${e.type}');
          emit(LoginfollowerFailedState(errorMessage: errorMsg));
          Constants.showToast(
            msg: errorMsg,
            gravity: ToastGravity.BOTTOM,
            color: Colors.red,
          );
        }
      } else {
        // Non-DioException
        final errorMsg = 'Unexpected error: ${e.toString()}';
        print('❌ Unexpected Error: $errorMsg');
        emit(LoginfollowerFailedState(errorMessage: errorMsg));
        Constants.showToast(
          msg: 'An unexpected error occurred',
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
      }
    }
  }
}
