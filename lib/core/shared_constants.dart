import 'dart:developer';

import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../damarota_app.dart';
import '../features/get_all_subscribers/cuibt/all_subscriber_cuibt.dart';
import '../features/home/cubit/UserEvaluation_cubit/Userevaluation_cubit.dart';
import '../features/home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../features/home/screens/damarota_page_screens/trade_screens/trade_zone_screens/motor_zone/cubit/motor_zone_cubit.dart';
import '../features/statistics/cuibt/statistics_cuibt.dart';
import 'app_cache_service.dart';
import 'cache_helper.dart';
import 'theming/app_theme.dart';
import 'theming/colors.dart';

// const String guestUserId = '09a063a2-af19-4929-b781-c8b123bb81fa';

String? uId;
String? roles;
String? userName;

String? guestUserId;

/// True for exactly one app launch: set when a guest session is restored
/// from disk at startup, so the UI can show a "browsing as guest" toast once.
bool justRestoredGuestSession = false;

/// Current app language code ('ar' or 'en'). Updated by [LocaleCubit].
String? lang;
String? firstName;
String? useremail;
// new
bool? isAuth;
bool? emailConfirmed;
//end new
bool? IsVerified;
bool? isSignIn;
bool? isAdmin;
String? userToken;
String? whatsApp;
String? phone;
String? gmail;
String? profileType;
String? profileBusinessCity;
String? profileBusinessGate;
String? profileBusinessZone;
String? profileBusinessActivity1;
String? profileBusinessActivity2;
String? subType = businessCity = GlobalCacheHelper.getData('subType');
String? businessCity = GlobalCacheHelper.getData('businessCity');
String? businessZone = GlobalCacheHelper.getData('businessZone');
String? businessGate = GlobalCacheHelper.getData('businessGate');
String? businessActivity = GlobalCacheHelper.getData('businessActivity');
String? otherBusinessActivity = GlobalCacheHelper.getData(
  'otherBusinessActivity',
);
List<String> motorWorld =
    GlobalCacheHelper.getData('motorWorld') ?? ['Heigh Performance'];
String? city = GlobalCacheHelper.getData('city');
var logger = Logger();

const List<String> subscriberUsersTypes = [
  "Company",
  "Showroom",
  "Dealer", // Freelancer
  "Trader",
  "Broker",
  "Owner",
  "Auction",
];

void goToUserProfile(
  BuildContext context, {
  required String profileUserId,
  required String? usersType,
}) {
  if (uId == null || uId == profileUserId) return;

  final normalizedType = (usersType ?? '').toLowerCase();
  final isFollowerType =
      normalizedType == 'user' || normalizedType == 'follower';

  Navigator.pushNamed(
    context,
    isFollowerType ? Routes.visitedFollowerScreen : Routes.visitedProfileScreen,
    arguments: {'visitorId': uId!, 'profileUserId': profileUserId},
  );
}

String displaySubscriberType(String? value) {
  if (value == null) return '';
  final trimmed = value.trim();
  if (trimmed == 'Dealer') return 'Freelancer';
  return trimmed;
}

Future<void> launchCustomUrl(BuildContext context, String? url) async {
  if (url == null || url.isEmpty) return;

  try {
    final uri = Uri.parse(url);

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched) {
      customSnackBar(context, "Cannot launch $url");
    }
  } catch (e) {
    customSnackBar(context, "Cannot launch $url");
    log("launchCustomUrl error: $e");
  }
}

// Function to check if current user is a guest
bool get isGuestUser =>
    guestUserId != null && guestUserId!.isNotEmpty && uId == null;

// Function to get current user ID (either registered user or guest)
String? getCurrentUserId() {
  return uId ?? guestUserId;
}

// Function to clear guest session
Future<void> clearGuestSession() async {
  guestUserId = null;
  await CacheHelper.removeData(key: 'guestUserId');
  await CacheHelper.removeData(key: 'guestToken');
}

// Function to check if user is authenticated (registered) or guest
bool get isUserAuthenticated => uId != null && uId!.isNotEmpty;

// Function to get effective user ID for API calls
String? getEffectiveUserId() {
  if (uId != null && uId!.isNotEmpty) {
    return uId;
  }
  if (guestUserId != null && guestUserId!.isNotEmpty) {
    return guestUserId;
  }
  return null;
}

// Future<void> _launchUrl() async {
//   if (!await launchUrl(_url)) {
//     throw Exception('Could not launch $_url');
//   }
// }
void customSnackBar(context, String url) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text("Cannot launch $url")));
}

class Constants {
  static final List<String> littersList = [
    // "None",
    "0.5 L",
    "0.6 L",
    "0.7 L",
    " 0.8 L",
    "0.9 L",
    "1.0 L",
    "1.1 L",
    "1.2 L",
    "1.3 L",
    "1.4 L",
    "1.5 L",
    "1.6 L",
    "1.7 L",
    "1.8 L",
    "1.9 L",
    "2.0 L",
    "2.1 L",
    "2.2 L",
    "2.3 L",
    "2.4 L",
    "2.5 L",
    "2.6 L",
    "2.7 L",
    "2.8 L",
    "2.9 L",
    "3.0 L",
    "3.1 L",
    "3.2 L",
    "3.3 L",
    "3.4 L",
    "3.5 L",
    "3.6 L",
    "3.7 L",
    "3.8 L",
    "3.9 L",
    "4.0 L",
    "4.1 L",
    "4.2 L",
    "4.3 L",
    "4.4 L",
    "4.5 L",
    "4.6 L",
    "4.7 L",
    "4.8 L",
    "4.9 L",
    "5.0 L",
    "5.1 L",
    "5.2 L",
    "5.3 L",
    "5.4 L",
    "5.5 L",
    "5.6 L",
    "5.7 L",
    "5.8 L",
    "5.9 L",
    "6.0 L",
    "6.1 L",
    "6.2 L",
    "6.3 L",
    "6.4 L",
    "6.5 L",
    "6.6 L",
    "6.7 L",
    "6.8 L",
    "6.9 L",
    "7.0 L",
    "7.1 L",
    "7.2 L",
    "7.3 L",
    "7.4 L",
    "7.5 L",
    "7.6 L",
    "7.7 L",
    "7.8 L",
    "7.9 L",
    "8.0 L",
    "8.1 L",
    "8.2 L",
    "8.3 L",
    "8.4 L",
    "8.5 L",
    "8.6 L",
    "8.7 L",
    "8.8 L",
    "8.9 L",
    "9.0 L",
    "9.1 L",
    "9.2 L",
    "9.3 L",
    "9.4 L",
    "9.5 L",
    "9.6 L",
    "9.7 L",
    "9.8 L",
    "9.9 L",
    "10.0 L",
    "10.1 L",
    "10.2 L",
    "10.3 L",
    "10.4 L",
    "10.5 L",
    "10.6 L",
    "10.7 L",
    "10.8 L",
    "10.9 L",
    "11.0 L",
    "11.1 L",
    "11.2 L",
    "11.3 L",
    "11.4 L",
    "11.5 L",
    "11.6 L",
    "11.7 L",
    "11.8 L",
    "11.9 L",
    "12.0 L",
    "12.1 L",
    "12.2 L",
    "12.3 L",
    "12.4 L",
    "12.5 L",
    "12.6 L",
    "12.7 L",
    "12.8 L",
    "12.9 L",
    "13.0 L",
    "13.1 L",
    "13.2 L",
    "13.3 L",
    "13.4 L",
    "13.5 L",
    "13.6 L",
    "13.7 L",
    "13.8 L",
    "13.9 L",
    "14.0 L",
  ];

  static void showConfirmDialog({
    required BuildContext context,
    required String title,
    required String content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: Text(S.of(context).cancel),
          ),
          TextButton(onPressed: onConfirm, child: Text(S.of(context).confirm)),
        ],
      ),
    );
  }

  static void showErrorDialog({
    required BuildContext context,
    required String msg,
  }) {
    showDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(
          msg,
          style: TextStyle(
            color: ColorsManager.primaryText(context),
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              //primary: Colors.black,
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: const Text("Ok"),
          ),
        ],
      ),
    );
  }

  static OverlayEntry? _currentToast;

  // static void showToast({
  //   required String msg,
  //   Color? color,
  //   ToastGravity? gravity,
  //   Duration? duration,
  // }) {

  //   Fluttertoast.showToast(
  //     textColor: Colors.black,
  //     toastLength: Toast.LENGTH_LONG,

  //     backgroundColor: color ?? const Color(0xFFB9957A),
  //     gravity: gravity ?? ToastGravity.BOTTOM,
  //     timeInSecForIosWeb: duration?.inSeconds ?? 2,
  //     msg: msg,
  //   );
  // }

  static void showToast({
    required String msg,
    Color? color,
    ToastGravity? gravity,
    Duration? duration,
    BuildContext? context,
  }) {
    // لو مفيش context، هنسيب الافتراضي أبيض لأنه بيبان صح على الخلفيات
    // الغامقة (الجولد/البني) اللي بتستخدمها الدالة أصلاً في أغلب الأحيان.
    final isDark = context != null
        ? Theme.of(context).brightness == Brightness.dark
        : true;

    Fluttertoast.showToast(
      textColor: isDark ? Colors.white : Colors.black,
      toastLength: Toast.LENGTH_LONG,
      backgroundColor: color ?? const Color(0xFFB9957A),
      gravity: gravity ?? ToastGravity.BOTTOM,
      timeInSecForIosWeb: duration?.inSeconds ?? 2,
      msg: msg,
    );
  }

  // static void showToast({
  //   required String msg,
  //   Color?
  //       color, // لو تم تمريره، يُتجاهل لأن التصميم الافتراضي يستخدم الـ 3 ألوان
  //   ToastGravity? gravity,
  //   Duration? duration,
  //   BuildContext? context,
  // }) {
  //   // 1. محاولة جلب الـ Overlay مباشرة من الـ context لو متاح، أو من الـ navigatorKey كبديل آمن
  //   final OverlayState? overlay = context != null
  //       ? Overlay.of(context, rootOverlay: true)
  //       : navigatorKey.currentState?.overlay;

  //   // لو الـ overlay مش موجود لأي سبب، اخرج فوراً عشان الكراش ميتكررش
  //   if (overlay == null) return;

  //   // 2. إزالة الـ Toast الحالي لو موجود بأمان
  //   try {
  //     _currentToast?.remove();
  //   } catch (_) {}
  //   _currentToast = null;

  //   final isBottom = (gravity ?? ToastGravity.BOTTOM) != ToastGravity.TOP;

  //   final entry = OverlayEntry(
  //     builder: (context) {
  //       return Positioned(
  //         bottom: isBottom ? 60 : null,
  //         top: isBottom ? null : 60,
  //         left: 24,
  //         right: 24,
  //         child: Material(
  //           color: Colors.transparent,
  //           child: Container(
  //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  //             decoration: BoxDecoration(
  //               gradient: const LinearGradient(
  //                 colors: [
  //                   Color(0xFFD2B095),
  //                   Color(0xFFB49076),
  //                   Color(0xFFA67F62),
  //                 ],
  //                 begin: Alignment.topLeft,
  //                 end: Alignment.bottomRight,
  //               ),
  //               borderRadius: BorderRadius.circular(10),
  //               boxShadow: [
  //                 BoxShadow(
  //                   color: const Color(0xFFA67F62).withOpacity(0.4),
  //                   blurRadius: 8,
  //                   offset: const Offset(0, 3),
  //                 ),
  //               ],
  //             ),
  //             child: Text(
  //               msg,
  //               textAlign: TextAlign.center,
  //               style: const TextStyle(
  //                 color: Colors.black,
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );

  //   // 3. إدخال الـ Toast الجديد
  //   overlay.insert(entry);
  //   _currentToast = entry;

  //   // 4. إخفاء الـ Toast بعد انتهاء المدة بأمان
  //   Future.delayed(duration ?? const Duration(seconds: 2), () {
  //     if (_currentToast == entry) {
  //       try {
  //         entry.remove();
  //       } catch (_) {}
  //       _currentToast = null;
  //     }
  //   });
  // }
  /*
  static void signOut(context) {
    CacheHelper.removeData(key: 'uId').then((value) {
      if (value == true) {}
    });
  }

  */

  static void signOut(BuildContext context, {bool isDeleted = false}) async {
    try {
      await CacheHelper.clearAllData();
      await GlobalCacheHelper.clearAllData();
      await clearGuestSession();

      // ── User-specific caches ─────────────────────────────────
      await GetProfileCubit.clearCache(); // user_profile
      await UserEvaluationCubit.clearCache(); // user_evaluation

      if (uId != null) {
        await StatisticsCubit.clearCache(uId!); // statistics_$userId
        await SubscriberFollowerCubit.clearCache(uId!); // followers/subscribers

        // Posts (last-10 caches)
        await AppCacheService.clear(AppCacheService.postsKey(uId!));
        await AppCacheService.clear(AppCacheService.soldPostsKey(uId!));
        await AppCacheService.clear('saved_posts_${uId!}');
        await AppCacheService.clear('liked_posts_${uId!}');

        // Reels & Stories (user's own)
        await AppCacheService.clear(AppCacheService.reelsKey(uId!));
        await AppCacheService.clear(AppCacheService.storiesKey(uId!));

        // Reports, statistics, about
        await AppCacheService.clear(AppCacheService.reportsKey(uId!));
        await AppCacheService.clear(AppCacheService.userStatisticsKey(uId!));
        await AppCacheService.clear(AppCacheService.aboutKey(uId!));

        // today motors, following/followers
        await AppCacheService.clear(AppCacheService.todayMotorsKey(uId!));
        await AppCacheService.clear('my_following_${uId!}');
        await AppCacheService.clear('my_followers_${uId!}');

        // SellCubit disk cache (all keys for this user's subcategories)
        await _clearPrefixedCache('app_cache_sell_cubit_');

        // TodayMotor disk cache
        await _clearPrefixedCache('app_cache_today_motor_');
      }

      // ── Shared / non-user-specific caches ───────────────────
      await AppCacheService.clear('user_profile');
      await AppCacheService.clear(AppCacheService.categoriesKey);

      // ── Motor zone posts (all keys) ──────────────────────────
      await MotorZoneCubit.clearAllCache();

      // ── AllReels / AllStories disk cache (all keys) ──────────
      await _clearPrefixedCache('app_cache_all_reels_');
      await _clearPrefixedCache('app_cache_all_stories_');

      // ── Visitor profile cache ────────────────────────────────
      await _clearPrefixedCache('app_cache_visitor_profile_');

      // ── Reset global variables ───────────────────────────────
      uId = null;
      roles = null;
      userToken = null;
      isSignIn = false;
      isAuth = false;
      emailConfirmed = false;
      phone = null;
      subType = null;
      businessCity = null;
      businessZone = null;
      businessGate = null;
      businessActivity = null;
      otherBusinessActivity = null;
      motorWorld = [];
      city = null;
      whatsApp = null;

      Constants.showToast(
        msg: isDeleted
            ? "Account deleted successfully"
            : "Logged out successfully",
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        Routes.homeScreen,
        (route) => false,
      );
    } catch (e) {
      if (!isDeleted) {
        Constants.showToast(msg: "Failed to logout", color: Colors.red);
        print("Logout error: $e");
      }
    }
  }

  /// Clears all SharedPreferences keys starting with [prefix].
  static Future<void> _clearPrefixedCache(String prefix) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((k) => k.startsWith(prefix)).toList();
      for (final k in keys) {
        await prefs.remove(k);
      }
      print('✅ Cleared ${keys.length} entries with prefix "$prefix"');
    } catch (e) {
      print('⚠️ _clearPrefixedCache error: $e');
    }
  }
}

class ValidationUtils {
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}
