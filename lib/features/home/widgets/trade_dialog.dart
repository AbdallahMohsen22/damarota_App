import 'dart:io';

import 'package:damarota_new/core/helpers/global.dart';
import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:damarota_new/core/widgets/dialog_widget_item.dart';
import 'package:damarota_new/features/auth/register/cubit/register_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/widgets/dialog_widget_regitems.dart';
import '../../../injection.dart';
import '../../auth/cubit/register_cubit.dart';
import '../../auth/login/login_screen.dart';
import '../../auth/register/cubit/otp_cubit.dart';
import '../../auth/register/screens/follower_register_screen.dart';
import '../../auth/register/screens/phone_auth.dart';
import '../../auth/register/screens/subscriber_befor_register_screen.dart';
import '../screens/damarota_page_screens/trade_screens/plate_numbers/plate_numbers_screen.dart'
    show PlateNumbersScreen;

bool isSubscriber = true;
bool isFollower = true;

bool isPersonal = true;
bool isDealer = false;

void showTradeDialog(
  BuildContext context, {
  VoidCallback? onMotorTap,
  VoidCallback? onPlateNumbersTap,
}) {
  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 5,
        backgroundColor: Theme.of(dialogContext).scaffoldBackgroundColor,
        child: SizedBox(
          width: 200.w,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                verticalSpace(20),
                DialogWidgetRegitems(
                  title: 'Motor',
                  //    description: S.of(dialogContext).becomeMemberFollowerDesc,
                  hideBorder: Platform.isIOS,
                  titleColor: Colors.black,
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    if (onMotorTap != null) {
                      onMotorTap();
                    } else {
                      isFollower = true;
                      isSubscriber = false;
                    }
                  },
                ),
                verticalSpace(25),
                DialogWidgetRegitems(
                  title: 'Plate Numbers',
                  titleColor: Colors.black,
                  onPressed: () {
                    if (onPlateNumbersTap != null) {
                      onPlateNumbersTap();
                    } else {
                      navigateTo(context, PlateNumbersScreen());
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
