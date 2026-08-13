import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/damarota_logo.dart';
import 'package:damarota_new/core/widgets/sliver_grid_with_height.dart';
import 'package:damarota_new/features/home/cubit/app_cubit/app_cubit.dart';
import 'package:damarota_new/features/home/widgets/main_grid_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/shared_constants.dart';

class TradeCityScreen extends StatelessWidget {
  const TradeCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AppCubit cubit = AppCubit.get(context);
    return Scaffold(
      appBar: AppBar(
        title: const DamarotaAppBarLogo(),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Trade',
              style: TextStyles.font18BlackBold(context).copyWith(
                fontSize: 17.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: cubit.scrollController,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.0.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
                      crossAxisCount: 1,
                      crossAxisSpacing: 10.w,
                      mainAxisSpacing: 4.h,
                      height: 32.h),
              itemBuilder: (_, index) {
                return MainGridItems(
                  index: index,
                  title: cubit.tradeNamesList[index],
                  icons: cubit.tradeCityIcons[index],
                  screens: Routes.motorZoneScreen,
                  count: '',
                  onTap: () 
                  {
                 },
                );
              },
              itemCount: cubit.tradeNamesList.length,
            ),
          ),
        ),
      ),
    );
  }
}
