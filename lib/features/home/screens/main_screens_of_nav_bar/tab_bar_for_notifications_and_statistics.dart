import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:scroll_to_hide/scroll_to_hide.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theming/styles.dart';
import '../../../../damarota_app.dart';
import '../../../../generated/assets.dart';
import '../../../my_beep/cuibt/mention_cuibt.dart';
import '../../../my_beep/cuibt/mention_state.dart';
import '../../widgets/statistics_screen.dart';
import '../../widgets/user_notification.dart';

class TabBarForNotificationsAndStatistics extends StatefulWidget {
  const TabBarForNotificationsAndStatistics({super.key});

  @override
  State<TabBarForNotificationsAndStatistics> createState() =>
      TabBarForNotificationsAndStatisticsState();
}

class TabBarForNotificationsAndStatisticsState
    extends State<TabBarForNotificationsAndStatistics> {
  int _currentTabIndex = 0;

  //
  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true, // Important for bottom nav
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ), // Added the missing closing parenthesis here
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(S.of(context).sortList,
                    style: TextStyles.font18BlackBold(context)),
              ),
              ListTile(
                title: Text(S.of(context).unRead,
                    style: TextStyles.font13BlackBold(context)),
                onTap: () {
                  Navigator.pop(context);
                  // Find the UserNotificationState and trigger unread toggle
                  context
                      .findAncestorStateOfType<UserNotificationState>()
                      ?.toggleUnreadOnly();
                },
              ),
              ListTile(
                title: Text(S.of(context).selectAll,
                    style: TextStyles.font13BlackBold(context)),
                trailing:
                    Icon(Icons.check, color: ColorsManager.deepGold(context)),
                onTap: () {
                  Navigator.pop(context);
                  // Implement select all functionality
                },
              ),
              ListTile(
                title: Text(S.of(context).readAll,
                    style: TextStyles.font13BlackBold(context)),
                trailing:
                    Icon(Icons.check, color: ColorsManager.deepGold(context)),
                onTap: () {
                  Navigator.pop(context);
                  // Find the UserNotificationState and trigger mark all as read
                  context
                      .findAncestorStateOfType<UserNotificationState>()
                      ?.markAllAsRead();
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);

    return DefaultTabController(
      length: 2,
      // Add listener to track tab changes
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          tabController.addListener(() {
            setState(() {
              _currentTabIndex = tabController.index;
            });
          });

          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0.w),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: [
                        InkWell(
                          child: Image.asset(
                            Assets.imagesSort,
                            height: 30.h,
                            width: 30.w,
                            color: Colors.transparent,
                          ),
                          onTap: _showSortOptions,
                        ),
                        const Spacer(),
                        const DamarotaAppBarfullLogo(
                          withouttext: true,
                        ),
                        const Spacer(),
                        InkWell(
                          child: Image.asset('assets/images/voice_t.png',
                              height: 30.h,
                              width: 30.w,
                              color: Colors.transparent),
                          onTap: () {},
                        ),
                      ],
                    ),
                    verticalSpace(5),
                    // Tab Bar
                    ScrollToHide(
                      scrollController: cubit.scrollController,
                      height: 40.h,
                      hideDirection: Axis.vertical,
                      child: TabBar(
                        onTap: (index) {
                          setState(() {
                            _currentTabIndex = index;
                          });
                        },
                        labelColor: ColorsManager.deepGold(context),
                        isScrollable: false,
                        indicatorSize: TabBarIndicatorSize.tab,
                        dividerColor: Colors.transparent,
                        indicatorColor: Colors.transparent,
                        unselectedLabelColor:
                            Theme.of(context).textTheme.bodyLarge!.color,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: "Jannah",
                          fontSize: 15.0.sp,
                        ),
                        unselectedLabelStyle: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.0.sp,
                          fontFamily: "Jannah",
                        ),
                        tabs: [
                          Tab(
                            text: S.of(context).notifications,
                          ),
                          Tab(text: S.of(context).statistics),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        // ✅ FIX: Theme-aware background
                        color: Theme.of(context).scaffoldBackgroundColor,
                        child: const TabBarView(
                          children: [
                            const UserNotification(),
                            const StatisticsScreen(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
