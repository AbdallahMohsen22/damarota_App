import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/networking/dio_factory.dart';
import 'package:damarota_new/updat_controller/app_version.dart';
import 'package:damarota_new/updat_controller/force_update_screen.dart';
import 'package:damarota_new/updat_controller/updat_model.dart';

final Dio _dio = Dio();

/// Service to check app version and show update dialog if needed
class AppVersionService {
  /// Compare two semantic version strings (e.g., "1.0.0", "1.0.1")
  /// Returns true if version1 > version2
  static bool isVersionGreater(String version1, String version2) {
    try {
      final v1Parts =
          version1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final v2Parts =
          version2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      // Ensure both lists have the same length by padding with zeros
      while (v1Parts.length < v2Parts.length) v1Parts.add(0);
      while (v2Parts.length < v1Parts.length) v2Parts.add(0);

      // Compare each part
      for (int i = 0; i < v1Parts.length; i++) {
        if (v1Parts[i] > v2Parts[i]) return true;
        if (v1Parts[i] < v2Parts[i]) return false;
      }
      return false; // Versions are equal
    } catch (e) {
      print('❌ [AppVersionService] Error comparing versions: $e');
      return false;
    }
  }

  /// Check app version from API and show update dialog if needed
  /// This function can be called from anywhere in the app
  static Future<void> checkAppVersion(BuildContext context) async {
    try {
      print('🔄 [AppVersionService] Checking app version...');

      // Get app version from APIذ
      final response = await _dio.get(
        'https://drive.google.com/uc?export=download&id=1ukWGNtdyF-syjfyUkhwq1sKnsv3BxOpj', // ApiConstance.appVersionEndPoint,
      );

      if (response == null) {
        print('❌ [AppVersionService] No response from server');
        return;
      }

      if (response.statusCode != 200) {
        print(
          '❌ [AppVersionService] Failed to fetch app version: ${response.statusCode}',
        );
        return;
      }

      print('✅ [AppVersionService] App version fetched successfully');
      print('   - Response data: ${response.data}');
      print('   - Response data type: ${response.data.runtimeType}');

      // Parse response data - handle both String and Map
      Map<String, dynamic> responseMap;
      if (response.data is String) {
        // If response is a JSON string, decode it
        responseMap =
            jsonDecode(response.data as String) as Map<String, dynamic>;
      } else if (response.data is Map) {
        // If response is already a Map, cast it
        responseMap = response.data as Map<String, dynamic>;
      } else {
        print(
          '❌ [AppVersionService] Invalid response format: ${response.data.runtimeType}',
        );
        return;
      }

      final updateData = AppUpdateController.fromJson(responseMap);

      // Get current app version
      final currentVersion = AppVersion.version;
      final serverVersion = updateData.version;

      print('📱 [AppVersionService] Version comparison:');
      print('   - Current version: $currentVersion');
      print('   - Server version: $serverVersion');
      // Check if update is required
      // If server version is greater than current version, navigate to update screen
      if (isVersionGreater(serverVersion, currentVersion)) {
        print(
          '⚠️ [AppVersionService] Update required! Navigating to update screen...',
        );

        // Navigate to force update screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ForceUpdateScreen(
              googlePlayLink: updateData.googlPlayLink,
              appleStoreLink: updateData.appleStoreLink,
            ),
          ),
          (route) => false, // Remove all previous routes
        );
      } else {
        print('✅ [AppVersionService] App is up to date');
      }
    } catch (e) {
      print('❌ [AppVersionService] Error checking app version: $e');
      // Don't show error to user, just log it
    }
  }
}
