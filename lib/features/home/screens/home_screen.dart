// import 'dart:io';
// import 'dart:math' as math;

// import 'package:damarota_new/core/shared_constants.dart';
// import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
// import 'package:damarota_new/features/home/cubit/app_cubit/app_states.dart';
// import 'package:damarota_new/features/home/show_need_login_sheet.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:in_app_update/in_app_update.dart';
// import 'package:scroll_to_hide/scroll_to_hide.dart';

// import '../../../core/theming/colors.dart';
// import '../../../generated/l10n.dart';
// import '../../my_beep/cuibt/mention_cuibt.dart';
// import '../../my_beep/cuibt/mention_state.dart';
// import 'main_screens_of_nav_bar/tab_bar_for_notifications_and_statistics.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({this.index, super.key});

//   final int? index;

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final ScrollController scrollController = ScrollController();

//   int _unreadNotificationCount = 0;

//   @override
//   void initState() {
//     super.initState();
//     _checkForUpdate();
//   }

//   Future<void> _checkForUpdate() async {
//     if (!Platform.isAndroid) return;
//     try {
//       final updateInfo = await InAppUpdate.checkForUpdate();
//       if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
//         await InAppUpdate.performImmediateUpdate();
//       }
//     } catch (_) {
//       // Silently ignore — update check is best-effort
//     }
//   }

//   @override
//   void dispose() {
//     scrollController.dispose();
//     super.dispose();
//   }

//   Widget getScreenForIndex(int index) {
//     if (index == 3) {
//       return TabBarForNotificationsAndStatistics();
//     }
//     return AppCubit.get(context).screens[index];
//   }

//   @override
//   Widget build(BuildContext context) {
//     var mediaQuery = MediaQuery.of(context);
//     bool isPortrait = true; // mediaQuery.orientation == Orientation.portrait;
//     bool isLandscape = false;
//     bool isTablet = mediaQuery.size.shortestSide > 600;

//     final double circleSize = isTablet
//         ? (isPortrait ? 130 : 160)
//         : (isPortrait ? 88 : 120);

//     final double circleBottomOffset = isTablet
//         ? 6.h
//         : 2.h; // مسافة الدائرة عن أسفل الـ Stack
//     final double navBarHeight = isTablet
//         ? (isPortrait ? 60.h : 120.h)
//         : (isPortrait ? 50.h : 170.h);

//     return BlocConsumer<AppCubit, AppStates>(
//       listener: (context, states) {
//         if (states is NotificationCountUpdatedState) {
//           setState(() {
//             _unreadNotificationCount = AppCubit.get(
//               context,
//             ).unreadNotificationCount;
//           });
//         }
//         if (states is ChangeBottomBarVisibilityState) {
//           setState(() {});
//         }
//       },
//       builder: (context, states) {
//         AppCubit cubit = AppCubit.get(context);
//         final isDark = Theme.of(context).brightness == Brightness.dark;
//         final currentIndex = cubit.currentIndex;

//         double circleSize = isTablet
//             ? (isPortrait ? 130 : 160) // تابليت عمودي / أفقي
//             : (isPortrait ? 88 : 120); // الهواتف الحالية

//         return Scaffold(
//           backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//           body: IndexedStack(
//             index: currentIndex,
//             children: [
//               cubit.screens[0],
//               cubit.screens[1],
//               cubit.screens[2],
//               TabBarForNotificationsAndStatistics(),
//               cubit.screens[4],
//             ],
//           ),
//           bottomNavigationBar: AnimatedOpacity(
//             opacity: cubit.isBottomBarVisible ? 1.0 : 0.0,
//             duration: const Duration(milliseconds: 300),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 300),
//               height: cubit.isBottomBarVisible ? null : 0,
//               child: Stack(
//                 alignment: Alignment.bottomCenter,
//                 clipBehavior: Clip.none,
//                 children: [
//                   ScrollToHide(
//                     scrollController: cubit.activeScrollController,
//                     height: isTablet
//                         ? (isPortrait ? 60.h : 120.h)
//                         : (isPortrait ? 50.h : 170.h),
//                     hideDirection: Axis.vertical,
//                     child: BottomNavigationBar(
//                       backgroundColor: Theme.of(
//                         context,
//                       ).scaffoldBackgroundColor,
//                       selectedLabelStyle: TextStyle(
//                         fontSize: 10.2.sp,
//                         fontWeight: FontWeight.bold,
//                         color: Theme.of(context).primaryColor,
//                       ),
//                       unselectedLabelStyle: TextStyle(
//                         fontSize: 10.2.sp,
//                         fontWeight: FontWeight.bold,
//                         color: isDark ? Colors.white : Colors.black,
//                       ),
//                       selectedItemColor: Theme.of(context).primaryColor,
//                       unselectedItemColor: isDark ? Colors.white : Colors.black,
//                       elevation: 0,
//                       type: BottomNavigationBarType.fixed,
//                       currentIndex: currentIndex,
//                       // onTap: (index) {
//                       //   if (uId == null &&
//                       //       (index == 0 ||
//                       //           index == 1 ||
//                       //           index == 2 ||
//                       //           index == 3 ||
//                       //           index == 4)) {
//                       //     showNeedLoginSheet(context);
//                       //   } else {
//                       //     if (index == currentIndex &&
//                       //         (index == 0 || index == 4)) {
//                       //       final sc = cubit.activeScrollController;
//                       //       if (sc.hasClients) {
//                       //         sc.animateTo(
//                       //           0,
//                       //           duration: const Duration(milliseconds: 300),
//                       //           curve: Curves.easeOut,
//                       //         );
//                       //       }
//                       //     } else {
//                       //       cubit.changeIndex(index);
//                       //     }
//                       //   }
//                       // },
//                       onTap: (index) {
//                         final isGuest = uId == null && guestUserId != null;
//                         final isNotLoggedInAtAll =
//                             uId == null && guestUserId == null;

//                         // Not logged in at all -> always require login/guest sheet
//                         if (isNotLoggedInAtAll) {
//                           showNeedLoginSheet(context);
//                           return;
//                         }

//                         // Guests can open Sell (0) and Rent (4), same as MotorZone (2),
//                         // but still need full login for Profile (1) and Notifications (3)
//                         if (isGuest && (index == 1 || index == 3)) {
//                           showNeedLoginSheet(context);
//                           return;
//                         }

//                         if (index == currentIndex &&
//                             (index == 0 || index == 4)) {
//                           final sc = cubit.activeScrollController;
//                           if (sc.hasClients) {
//                             sc.animateTo(
//                               0,
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeOut,
//                             );
//                           }
//                         } else {
//                           cubit.changeIndex(index);
//                         }
//                       },
//                       items: [
//                         BottomNavigationBarItem(
//                           icon: Transform.translate(
//                             offset: const Offset(0, 2),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   S.of(context).mawatr,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.bold,
//                                     color: currentIndex == 0
//                                         ? Theme.of(context).primaryColor
//                                         : (isDark
//                                               ? Colors.white
//                                               : Colors.black),
//                                   ),
//                                 ),
//                                 Text(
//                                   S.of(context).sell,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.bold,
//                                     color: currentIndex == 0
//                                         ? Theme.of(context).primaryColor
//                                         : (isDark
//                                               ? Colors.white
//                                               : Colors.black),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           label: '',
//                         ),
//                         BottomNavigationBarItem(
//                           icon: Transform.translate(
//                             offset: const Offset(0, 2),
//                             child: Image.asset(
//                               'assets/images/user.png',
//                               height: 28.sp,
//                               width: 28.sp,
//                               color: currentIndex == 1
//                                   ? Theme.of(context).primaryColor
//                                   : (isDark ? Colors.white : Colors.black),
//                             ),
//                           ),
//                           label: '',
//                         ),
//                         const BottomNavigationBarItem(
//                           icon: SizedBox.shrink(),
//                           label: '',
//                         ),
//                         BottomNavigationBarItem(
//                           icon: Transform.translate(
//                             offset: const Offset(0, 0),
//                             child: BlocBuilder<MentionCubit, MentionState>(
//                               builder: (context, state) {
//                                 final mentionCount = context
//                                     .read<MentionCubit>()
//                                     .unreadMentionsCount;
//                                 final totalCount =
//                                     mentionCount + _unreadNotificationCount;

//                                 return Stack(
//                                   clipBehavior: Clip.none,
//                                   children: [
//                                     Image.asset(
//                                       'assets/images/notifications.png',
//                                       height: 28.sp,
//                                       width: 28.sp,
//                                       color: currentIndex == 3
//                                           ? Theme.of(context).primaryColor
//                                           : (isDark
//                                                 ? Colors.white
//                                                 : Colors.black),
//                                     ),
//                                     if (totalCount > 0 && uId != null)
//                                       Positioned(
//                                         top: -5.h,
//                                         right: -4.w,
//                                         child: Container(
//                                           padding: const EdgeInsets.all(3),
//                                           decoration: BoxDecoration(
//                                             color: Color(0xFFD2B095),
//                                             shape: BoxShape.circle,
//                                           ),
//                                           constraints: const BoxConstraints(
//                                             minWidth: 15,
//                                             minHeight: 15,
//                                           ),
//                                           child: Text(
//                                             totalCount > 99
//                                                 ? '99+'
//                                                 : '$totalCount',
//                                             style: TextStyle(
//                                               // ✅ FIX: Theme-aware badge text color
//                                               color: Colors.black,
//                                               fontSize: 10,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ),
//                                   ],
//                                 );
//                               },
//                             ),
//                           ),
//                           label: '',
//                         ),
//                         BottomNavigationBarItem(
//                           icon: Transform.translate(
//                             offset: const Offset(0, 0),
//                             child: Column(
//                               children: [
//                                 Text(
//                                   S.of(context).motor,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.bold,
//                                     color: currentIndex == 4
//                                         ? Theme.of(context).primaryColor
//                                         : (isDark
//                                               ? Colors.white
//                                               : Colors.black),
//                                   ),
//                                 ),
//                                 Text(
//                                   S.of(context).rent,
//                                   style: TextStyle(
//                                     fontSize: 12.sp,
//                                     fontWeight: FontWeight.bold,
//                                     color: currentIndex == 4
//                                         ? Theme.of(context).primaryColor
//                                         : (isDark
//                                               ? Colors.white
//                                               : Colors.black),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           label: '',
//                         ),
//                       ],
//                     ),
//                   ),

//                   // Positioned(
//                   //   bottom: 0,
//                   //   left: 0,
//                   //   right: 0,
//                   //   child: IgnorePointer(
//                   //     child: CustomPaint(
//                   //       size: Size(
//                   //         mediaQuery.size.width,
//                   //         navBarHeight + circleSize,
//                   //       ),
//                   //       painter: NavBarArcBorderPainter(
//                   //         centerX: mediaQuery.size.width / 2,
//                   //         navBarHeight: navBarHeight,
//                   //         circleSize: circleSize,
//                   //         circleBottomOffset: circleBottomOffset,
//                   //         color: const Color(0xFF757575),
//                   //         strokeWidth: 1.3,
//                   //       ),
//                   //     ),
//                   //   ),
//                   // ),
//                   Positioned(
//                     bottom: 2.h,
//                     child: GestureDetector(
//                       onTap: () {
//                         cubit.changeIndex(2);
//                       },
//                       child: Container(
//                         height: 60.h,
//                         width: 60.w,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           boxShadow: [
//                             BoxShadow(
//                               // ✅ FIX: Theme-aware shadow color
//                               color: isDark
//                                   ? Colors.white.withValues(alpha: 0.1)
//                                   : Colors.black.withValues(alpha: 0.3),
//                               blurRadius: 5,
//                               offset: const Offset(0, 3),
//                             ),
//                           ],
//                         ),
//                         child: ClipOval(
//                           child: SizedBox(
//                             width: 60.w,
//                             height: 60.h,
//                             child: Image.asset(
//                               'assets/images/tbmb_home.png',
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class NavBarArcBorderPainter extends CustomPainter {
//   final double centerX;
//   final double navBarHeight;
//   final double circleSize;
//   final double circleBottomOffset;
//   final Color color;
//   final double strokeWidth;

//   NavBarArcBorderPainter({
//     required this.centerX,
//     required this.navBarHeight,
//     required this.circleSize,
//     required this.circleBottomOffset,
//     this.color = const Color(0xFF757575),
//     this.strokeWidth = 1.3,
//   });

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = strokeWidth
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;

//     // 📐 [الخط المستقيم] - تم رفعه لأعلى بدقة ليكون فوق البار تماماً
//     final double baselineY = size.height - navBarHeight + 4.0;

//     // 🎯 [الدائرة] - تم تقليل قطرها 4 بكسل لتطابق حافة الستيرنيج بالظبط بدون فراغات
//     // final double radius = (circleSize / 2) - 12.5;
//     final double radius = (circleSize.r / 2) * 0.45;

//     // final double circleCenterY =
//     //     size.height - circleBottomOffset - (circleSize / 2);
//     final double circleCenterY =
//         size.height - circleBottomOffset - (circleSize.r / 2);

//     final double h = baselineY - circleCenterY;

//     // حماية هندسية
//     if (h.abs() >= radius) {
//       canvas.drawLine(
//         Offset(0, baselineY),
//         Offset(size.width, baselineY),
//         paint,
//       );
//       return;
//     }

//     final double dx = math.sqrt((radius * radius) - (h * h));
//     final double leftIntersectionX = centerX - dx;
//     final double rightIntersectionX = centerX + dx;

//     final path = Path()
//       ..moveTo(0, baselineY)
//       ..lineTo(leftIntersectionX, baselineY)
//       ..arcToPoint(
//         Offset(rightIntersectionX, baselineY),
//         radius: Radius.circular(radius),
//         clockwise: true,
//       )
//       ..lineTo(size.width, baselineY);

//     canvas.drawPath(path, paint);
//   }

//   @override
//   bool shouldRepaint(covariant NavBarArcBorderPainter oldDelegate) {
//     return oldDelegate.centerX != centerX ||
//         oldDelegate.navBarHeight != navBarHeight ||
//         oldDelegate.circleSize != circleSize ||
//         oldDelegate.circleBottomOffset != circleBottomOffset ||
//         oldDelegate.color != color ||
//         oldDelegate.strokeWidth != strokeWidth;
//   }
// }

import 'dart:io';
import 'dart:math' as math;

import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_states.dart';
import 'package:damarota_new/features/home/show_need_login_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:scroll_to_hide/scroll_to_hide.dart';

import '../../../core/theming/colors.dart';
import '../../../generated/l10n.dart';
import '../../my_beep/cuibt/mention_cuibt.dart';
import '../../my_beep/cuibt/mention_state.dart';
import 'main_screens_of_nav_bar/tab_bar_for_notifications_and_statistics.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({this.index, super.key});

  final int? index;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController scrollController = ScrollController();

  int _unreadNotificationCount = 0;

  // نفس حجم صورة الدائرة الفعلي في الـ ClipOval تحت (60.h / 60.w)
  // ونفس الـ bottom بتاعها في الـ Positioned (2.h)
  static const double _circleImageSize = 60;
  static const double _circleImageBottom = 2;

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
  }

  Future<void> _checkForUpdate() async {
    if (!Platform.isAndroid) return;
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (_) {
      // Silently ignore — update check is best-effort
    }
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  Widget getScreenForIndex(int index) {
    if (index == 3) {
      return TabBarForNotificationsAndStatistics();
    }
    return AppCubit.get(context).screens[index];
  }

  @override
  Widget build(BuildContext context) {
    var mediaQuery = MediaQuery.of(context);
    bool isPortrait = true; // mediaQuery.orientation == Orientation.portrait;
    bool isLandscape = false;
    bool isTablet = mediaQuery.size.shortestSide > 600;

    final double navBarHeight = isTablet
        ? (isPortrait ? 60.h : 120.h)
        : (isPortrait ? 50.h : 170.h);

    // حجم الدائرة الفعلي بعد الـ .r عشان القوس يتحسب بنفس القياس الحقيقي على الشاشة
    final double circleImageSizeScaled = _circleImageSize.r;
    final double circleImageBottomScaled = _circleImageBottom.h;

    return BlocConsumer<AppCubit, AppStates>(
      listener: (context, states) {
        if (states is NotificationCountUpdatedState) {
          setState(() {
            _unreadNotificationCount = AppCubit.get(
              context,
            ).unreadNotificationCount;
          });
        }
        if (states is ChangeBottomBarVisibilityState) {
          setState(() {});
        }
      },
      builder: (context, states) {
        AppCubit cubit = AppCubit.get(context);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final currentIndex = cubit.currentIndex;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: IndexedStack(
            index: currentIndex,
            children: [
              cubit.screens[0],
              cubit.screens[1],
              cubit.screens[2],
              TabBarForNotificationsAndStatistics(),
              cubit.screens[4],
            ],
          ),
          bottomNavigationBar: AnimatedOpacity(
            opacity: cubit.isBottomBarVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: cubit.isBottomBarVisible ? null : 0,
              child: Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                children: [
                  ScrollToHide(
                    scrollController: cubit.activeScrollController,
                    height: navBarHeight,
                    hideDirection: Axis.vertical,
                    child: BottomNavigationBar(
                      backgroundColor: Theme.of(
                        context,
                      ).scaffoldBackgroundColor,
                      selectedLabelStyle: TextStyle(
                        fontSize: 10.2.sp,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                      unselectedLabelStyle: TextStyle(
                        fontSize: 10.2.sp,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      selectedItemColor: Theme.of(context).primaryColor,
                      unselectedItemColor: isDark ? Colors.white : Colors.black,
                      elevation: 0,
                      type: BottomNavigationBarType.fixed,
                      currentIndex: currentIndex,
                      onTap: (index) {
                        final isGuest = uId == null && guestUserId != null;
                        final isNotLoggedInAtAll =
                            uId == null && guestUserId == null;

                        // مش عامل لوجين خالص -> لازم يظهر شيت اللوجين
                        if (isNotLoggedInAtAll) {
                          showNeedLoginSheet(context);
                          return;
                        }

                        // الجيست يقدر يفتح Sell (0) و Rent (4) زي MotorZone (2)
                        // لكن لازم لوجين كامل عشان Profile (1) و Notifications (3)
                        if (isGuest && (index == 1 || index == 3)) {
                          showNeedLoginSheet(context);
                          return;
                        }

                        if (index == currentIndex &&
                            (index == 0 || index == 4)) {
                          final sc = cubit.activeScrollController;
                          if (sc.hasClients) {
                            sc.animateTo(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        } else {
                          cubit.changeIndex(index);
                        }
                      },
                      items: [
                        BottomNavigationBarItem(
                          icon: Transform.translate(
                            offset: const Offset(0, 2),
                            child: Column(
                              children: [
                                Text(
                                  S.of(context).mawatr,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: currentIndex == 0
                                        ? Theme.of(context).primaryColor
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black),
                                  ),
                                ),
                                Text(
                                  S.of(context).sell,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: currentIndex == 0
                                        ? Theme.of(context).primaryColor
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          label: '',
                        ),
                        BottomNavigationBarItem(
                          icon: Transform.translate(
                            offset: const Offset(0, 2),
                            child: Image.asset(
                              'assets/images/user.png',
                              height: 28.sp,
                              width: 28.sp,
                              color: currentIndex == 1
                                  ? Theme.of(context).primaryColor
                                  : (isDark ? Colors.white : Colors.black),
                            ),
                          ),
                          label: '',
                        ),
                        const BottomNavigationBarItem(
                          icon: SizedBox.shrink(),
                          label: '',
                        ),
                        BottomNavigationBarItem(
                          icon: Transform.translate(
                            offset: const Offset(0, 0),
                            child: BlocBuilder<MentionCubit, MentionState>(
                              builder: (context, state) {
                                final mentionCount = context
                                    .read<MentionCubit>()
                                    .unreadMentionsCount;
                                final totalCount =
                                    mentionCount + _unreadNotificationCount;

                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Image.asset(
                                      'assets/images/notifications.png',
                                      height: 28.sp,
                                      width: 28.sp,
                                      color: currentIndex == 3
                                          ? Theme.of(context).primaryColor
                                          : (isDark
                                                ? Colors.white
                                                : Colors.black),
                                    ),
                                    if (totalCount > 0 && uId != null)
                                      Positioned(
                                        top: -5.h,
                                        right: -4.w,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: Color(0xFFD2B095),
                                            shape: BoxShape.circle,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 15,
                                            minHeight: 15,
                                          ),
                                          child: Text(
                                            totalCount > 99
                                                ? '99+'
                                                : '$totalCount',
                                            style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                          label: '',
                        ),
                        BottomNavigationBarItem(
                          icon: Transform.translate(
                            offset: const Offset(0, 0),
                            child: Column(
                              children: [
                                Text(
                                  S.of(context).motor,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: currentIndex == 4
                                        ? Theme.of(context).primaryColor
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black),
                                  ),
                                ),
                                Text(
                                  S.of(context).rent,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                    color: currentIndex == 4
                                        ? Theme.of(context).primaryColor
                                        : (isDark
                                              ? Colors.white
                                              : Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          label: '',
                        ),
                      ],
                    ),
                  ),

                  // الخط المستقيم فوق النav bar، وبيعمل قوس (curve) بيلف على
                  // حافة الصورة الدايرية من فوق بالظبط، وبيتحط تحت الصورة في
                  // الـ Stack عشان الصورة تبان كاملة فوقه.
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: CustomPaint(
                        size: Size(
                          mediaQuery.size.width,
                          navBarHeight + circleImageSizeScaled,
                        ),
                        painter: NavBarArcBorderPainter(
                          centerX: mediaQuery.size.width / 2,
                          navBarHeight: navBarHeight,
                          circleSize: circleImageSizeScaled,
                          circleBottomOffset: circleImageBottomScaled,
                          color: const Color(0xFF757575),
                          strokeWidth: 1.3,
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: _circleImageBottom.h,
                    child: GestureDetector(
                      onTap: () {
                        cubit.changeIndex(2);
                      },
                      child: Container(
                        height: circleImageSizeScaled,
                        width: circleImageSizeScaled,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.black.withValues(alpha: 0.3),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: SizedBox(
                            width: circleImageSizeScaled,
                            height: circleImageSizeScaled,
                            child: Image.asset(
                              'assets/images/tbmb_home.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// بيرسم خط مستقيم فوق حافة الـ bottom nav bar، وبدل ما يعدي فوق الصورة
/// الدايرية بتاعة "tbmb_home.png"، بيعمل قوس (arc) بيلف بالظبط على حافة
/// الدائرة من أعلى، بحيث الخط يبان وكأنه "لامس" حافة الصورة من فوق مباشرة.
class NavBarArcBorderPainter extends CustomPainter {
  /// نص عرض الشاشة (منتصف الدائرة أفقيًا)
  final double centerX;

  /// ارتفاع الـ nav bar نفسه (من غير الدائرة)
  final double navBarHeight;

  /// القطر الفعلي لصورة الدائرة (نفس المقاس المستخدم في الـ Container/ClipOval)
  final double circleSize;

  /// المسافة بين أسفل الـ Stack وأسفل الدائرة (bottom offset بتاع الصورة)
  final double circleBottomOffset;

  final Color color;
  final double strokeWidth;

  NavBarArcBorderPainter({
    required this.centerX,
    required this.navBarHeight,
    required this.circleSize,
    required this.circleBottomOffset,
    this.color = const Color(0xFF757575),
    this.strokeWidth = 1.3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // خط الأساس (baseline) = حافة أعلى الـ nav bar بالظبط
    final double baselineY = size.height - navBarHeight;

    // نص قطر الدائرة الحقيقي (نفس مقاس الصورة فعليًا، من غير أي تصغير إضافي)
    final double radius = circleSize / 2;

    // مركز الدائرة رأسيًا، بنفس الـ bottom offset اللي الصورة نفسها متحطة بيه
    final double circleCenterY = size.height - circleBottomOffset - radius;

    final double h = baselineY - circleCenterY;

    // حماية هندسية: لو الخط مش هيقطع الدائرة أصلاً، ارسم خط عادي على طول
    if (h.abs() >= radius) {
      canvas.drawLine(
        Offset(0, baselineY),
        Offset(size.width, baselineY),
        paint,
      );
      return;
    }

    // نقطتين تقاطع الخط المستقيم مع محيط الدائرة (يسار ويمين المركز)
    final double dx = math.sqrt((radius * radius) - (h * h));
    final double leftIntersectionX = centerX - dx;
    final double rightIntersectionX = centerX + dx;

    final path = Path()
      ..moveTo(0, baselineY)
      ..lineTo(leftIntersectionX, baselineY)
      // القوس ده هو اللي بيخلي الخط "يركب" على حافة الدائرة من فوق بدل ما
      // يعديها كخط مستقيم عادي
      ..arcToPoint(
        Offset(rightIntersectionX, baselineY),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(size.width, baselineY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant NavBarArcBorderPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.navBarHeight != navBarHeight ||
        oldDelegate.circleSize != circleSize ||
        oldDelegate.circleBottomOffset != circleBottomOffset ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
