// lib/core/services/device_token_service.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:dio/dio.dart';

import '../networking/api_constants.dart';

class DeviceTokenService {
  final Dio dio;

  DeviceTokenService(this.dio);

  Future<void> registerDeviceToken({
    required String? userId, // nullable
    required bool isActive,
    String? platform,
    String? deviceInfo,
  }) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();

      if (token == null) {
        print("⚠️ No device token found.");
        return;
      }

      final body = {
        "token": token,
        "userId": userId,
        "isActive": isActive,
        "platform": platform ?? "android",
        "deviceInfo": deviceInfo ?? "FlutterApp"
      };

      final response = await dio.post(
        "${ApiConstants.apiBaseUrl}DeviceToken/registerdevice",
        data: body,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            // 'Authorization': 'Bearer yourToken' // إذا كنت تستخدم توكن
          },
        ),
      );

      if (response.statusCode == 200) {
        print("✅ Device token registered successfully.");
      } else {
        print("❌ Failed to register device token: ${response.statusCode}");
      }
    } catch (e) {
      print("❌ Exception while registering device token: $e");
    }
  }
}
