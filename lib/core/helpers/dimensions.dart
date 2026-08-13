import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Dimensions {
  static double fontSizeOverSmall = Get.context!.width >= 1300 ? 10 : 8;
  static double fontSizeExtraSmall = Get.context!.width >= 1300 ? 12 : 10;
  static double fontSizeSmall = Get.context!.width >= 1300 ? 14 : 12;
  static double fontSizeDefault = Get.context!.width >= 1300 ? 16 : 14;
  static double fontSizeLarge = Get.context!.width >= 1300 ? 18 : 16;
  static double fontSizeExtraLarge = Get.context!.width >= 1300 ? 20 : 18;
  static double fontSizeOverLarge = Get.context!.width >= 1300 ? 26 : 24;

  static const double paddingSizeExtraSmall = 5.0;
  static const double paddingSizeSmall = 10.0;
  static const double paddingSizeDefault = 15.0;
  static const double paddingSizeLarge = 20.0;
  static const double paddingSizeExtraLarge = 25.0;
  static const double paddingSizeExtremeLarge = 30.0;
  static const double paddingSizeExtraOverLarge = 35.0;

  static const double radiusSmall = 5.0;
  static const double radiusDefault = 10.0;
  static const double radiusLarge = 15.0;
  static const double radiusExtraLarge = 20.0;

  static const double webMaxWidth = 1170;
  static const int messageInputLength = 250;

  /// Check if the device is a tablet
  /// Returns true if the shortest side of the screen is >= 600 pixels
  static bool isTablet(BuildContext? context) {
    if (context == null) {
      // Fallback: try to get context from Get
      try {
        context = Get.context;
      } catch (e) {
        return false;
      }
    }
    
    if (context == null) return false;
    
    final mediaQuery = MediaQuery.of(context);
    final shortestSide = mediaQuery.size.shortestSide;
    
    // Typically, tablets have a shortest side of 600 pixels or more
    return shortestSide >= 600;
  }

  /// Check if the device is a tablet (alternative method using screen width)
  /// Returns true if the screen width is >= 600 pixels
  static bool isTabletByWidth(BuildContext? context) {
    if (context == null) {
      try {
        context = Get.context;
      } catch (e) {
        return false;
      }
    }
    
    if (context == null) return false;
    
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    
    return screenWidth >= 600;
  }

  /// Get device type as string
  static String getDeviceType(BuildContext? context) {
    return isTablet(context) ? 'tablet' : 'phone';
  }
}
