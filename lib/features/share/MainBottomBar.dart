import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/cache_helper.dart';
import '../../core/routing/routes.dart';
import '../../core/theming/colors.dart';
import '../../generated/assets.dart';
import '../home/cubit/app_cubit/app_cubit.dart';

class MainBottomBar extends StatelessWidget {
  final bool isInteractive;

  const MainBottomBar({Key? key, this.isInteractive = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppCubit cubit = AppCubit.get(context);

    return BottomNavigationBar(
      selectedLabelStyle: TextStyle(
        fontSize: 15.2.sp,
        fontWeight: FontWeight.bold,
      ),
      unselectedLabelStyle: TextStyle(
        fontSize: 15.2.sp,
        fontWeight: FontWeight.bold,
      ),
      selectedIconTheme: IconThemeData(color: ColorsManager.mainBlue(context)),
      unselectedIconTheme: const IconThemeData(color: Colors.black),
      selectedItemColor: ColorsManager.mainBlue(context),
      unselectedItemColor: Colors.black,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      currentIndex: cubit.currentIndex,
      onTap: (index) {
        if (!isInteractive) return;

        final String? uId = CacheHelper.getData(key: "uId");
        if (uId == null || uId.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please log in to continue'),
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.only(bottom: 0, left: 20, right: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        } else {
          cubit.changeIndex(index);

          String? targetRoute;

          switch (index) {
            case 0:
              targetRoute = Routes.sellScreen;
              break;
            case 1:
              targetRoute = Routes.profileScreen;
              break;
            case 2:
              targetRoute = Routes.damarotaScreen;
              break;
            case 3:
              targetRoute = Routes.notificationScreen;
              break;
            case 4:
              targetRoute = Routes.sellScreen; // تأكد من وجود هذا
              break;
            default:
              targetRoute = Routes.damarotaScreen;
          }

          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(targetRoute, (route) => false);
        }
      },
      items: [
        const BottomNavigationBarItem(
          icon: SizedBox.shrink(),
          label: 'MAWATR\n    Sell',
        ),
        BottomNavigationBarItem(
          icon: Padding(
            padding: EdgeInsets.only(top: 20.h),
            child: const Icon(Icons.group),
          ),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Image.asset(Assets.homeIcon, color: Colors.black),
          label: '',
        ),
        BottomNavigationBarItem(
          icon: Padding(
            padding: EdgeInsets.only(top: 20.h),
            child: const Icon(Icons.notifications),
          ),
          label: '',
        ),
        const BottomNavigationBarItem(
          icon: SizedBox.shrink(),
          label: 'MOTOR\n   Rent',
        ),
      ],
    );
  }
}
