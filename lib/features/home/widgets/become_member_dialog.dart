import 'dart:io';

import 'package:damarota_new/core/helpers/spacing.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/font_weight_helper.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../injection.dart';
import '../../auth/cubit/register_cubit.dart';
import '../../auth/login/login_screen.dart';
import '../../auth/register/cubit/otp_cubit.dart';
import '../../auth/register/cubit/register_cubit.dart';
import '../../auth/register/screens/follower_register_screen.dart';
import '../../auth/register/screens/phone_auth.dart';
import '../../auth/register/screens/subscriber_befor_register_screen.dart';

bool isSubscriber = true;
bool isFollower = true;
bool isPersonal = true;
bool isDealer = false;

// ✅ FIX: local themed replacement for DialogWidgetRegitems.
// DialogWidgetRegitems always uses a `foreground` Paint (gold gradient) for
// its title text, which in Flutter always wins over `color` even after
// .copyWith(color: ...). That's why titleColor never showed up. This widget
// is scoped to this file only — DialogWidgetRegitems itself is untouched,
// so nothing else in the app is affected.
class _MemberOptionItem extends StatelessWidget {
  final String title;
  final String? description;
  final VoidCallback? onPressed;
  final Widget? icon;
  final double size;
  final Color titleColor;
  final bool hideBorder;

  const _MemberOptionItem({
    required this.title,
    this.description,
    required this.onPressed,
    this.icon,
    this.size = 25,
    required this.titleColor,
    this.hideBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            bottom: hideBorder
                ? BorderSide.none
                : BorderSide(
                    color: ColorsManager.deepGold(
                      context,
                    ).withValues(alpha: 0.2),
                    width: 1,
                  ),
          ),
        ),
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1.0,
          child: Row(
            children: [
              SizedBox(child: icon, width: size, height: size),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeightHelper.regular,
                        color: onPressed == null
                            ? ColorsManager.deepGold(context)
                            : titleColor,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      description ?? '',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.font14GrayRegular(context).copyWith(
                        color: onPressed == null
                            ? ColorsManager.deepGold(context)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showBecomeAMemberDialog(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 5,
        // ✅ FIX: Theme-aware dialog background
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox(
          width: 200.w,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                verticalSpace(20),

                ///follower
                _MemberOptionItem(
                  title: S.of(context).becomeMemberFollower,
                  description: S.of(context).becomeMemberFollowerDesc,
                  hideBorder: Platform.isIOS,
                  icon: Image.asset(
                    'assets/images/follower.png',
                    width: 24,
                    height: 24,
                    color: ColorsManager.deepGold(context),
                  ),
                  titleColor: isDark ? Colors.white : Colors.black,
                  onPressed: () {
                    isFollower = true;
                    isSubscriber = false;
                    Navigator.pop(context);
                    // ✅ FIX: Use rootNavigator: true for nested dialogs to avoid context issues
                    showDialog(
                      context: context,
                      // ✅ FIX: rootNavigator ensures proper context inheritance
                      useRootNavigator: true,
                      builder: (BuildContext context) {
                        return Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                          // ✅ FIX: Theme-aware nested dialog background
                          backgroundColor: Theme.of(
                            context,
                          ).scaffoldBackgroundColor,
                          child: MultiBlocProvider(
                            providers: [
                              BlocProvider(
                                create: (context) => getIt<OtpCubit>(),
                              ),
                              BlocProvider(
                                create: (context) => RegisterCubits(),
                              ),
                            ],
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 8.0.h,
                                horizontal: 15.0.w,
                              ),
                              child: const SingleChildScrollView(
                                child: Column(
                                  children: [
                                    PhoneAuth(
                                      follower: true,
                                      subscriber: false,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                verticalSpace(25),

                ///subscriber (Android only)
                // if (Platform.isAndroid)
                _MemberOptionItem(
                  title: S.of(context).becomeMemberSubscriber,
                  titleColor: isDark ? Colors.white : Colors.black,
                  description: S.of(context).becomeMemberSubscriberDesc,
                  icon: Image.asset(
                    'assets/images/subscribe.png',
                    width: 24,
                    height: 24,
                    color: ColorsManager.deepGold(context),
                  ),
                  onPressed: () {
                    isFollower = false;
                    isSubscriber = true;
                    Navigator.pop(context);
                    // ✅ FIX: Use rootNavigator: true for nested dialogs
                    showDialog(
                      context: context,
                      useRootNavigator: true,
                      builder: (BuildContext context) {
                        return Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                          // ✅ FIX: Theme-aware nested dialog background
                          backgroundColor: Theme.of(
                            context,
                          ).scaffoldBackgroundColor,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                verticalSpace(12),

                                ///personal
                                _MemberOptionItem(
                                  title: S.of(context).becomeMemberPersonal,
                                  titleColor: isDark
                                      ? Colors.white
                                      : Colors.black,
                                  description: S
                                      .of(context)
                                      .becomeMemberPersonalDesc,
                                  icon: Image.asset(
                                    'assets/images/personal.png',
                                    width: 24,
                                    height: 24,
                                    color: ColorsManager.deepGold(context),
                                  ),
                                  onPressed: () {
                                    isPersonal = true;
                                    isDealer = false;
                                    Navigator.pop(context);
                                    // ✅ FIX: Use rootNavigator: true for nested dialogs
                                    showDialog(
                                      context: context,
                                      useRootNavigator: true,
                                      builder: (BuildContext context) {
                                        return Dialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          elevation: 5,
                                          // ✅ FIX: Theme-aware nested dialog background
                                          backgroundColor: Theme.of(
                                            context,
                                          ).scaffoldBackgroundColor,
                                          child: MultiBlocProvider(
                                            providers: [
                                              BlocProvider(
                                                create: (context) =>
                                                    getIt<OtpCubit>(),
                                              ),
                                              BlocProvider(
                                                create: (context) =>
                                                    RegisterCubits(),
                                              ),
                                            ],
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0.h,
                                                horizontal: 15.0.w,
                                              ),
                                              child:
                                                  const SingleChildScrollView(
                                                    child: Column(
                                                      children: [
                                                        PhoneAuth(
                                                          follower: false,
                                                          subscriber: true,
                                                          deler: false,
                                                          personal: true,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),

                                /// Dealer
                                _MemberOptionItem(
                                  title: S.of(context).becomeMemberCommercial,
                                  titleColor: isDark
                                      ? Colors.white
                                      : Colors.black,
                                  description: S
                                      .of(context)
                                      .becomeMemberCommercialDesc,
                                  icon: Image.asset(
                                    'assets/images/commerical.png',
                                    width: 24,
                                    height: 24,
                                    color: ColorsManager.deepGold(context),
                                  ),
                                  onPressed: () {
                                    isPersonal = false;
                                    isDealer = true;
                                    Navigator.pop(context);
                                    // ✅ FIX: Use rootNavigator: true for nested dialogs
                                    showDialog(
                                      context: context,
                                      useRootNavigator: true,
                                      builder: (BuildContext context) {
                                        return Dialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                          ),
                                          elevation: 5,
                                          // ✅ FIX: Theme-aware nested dialog background
                                          backgroundColor: Theme.of(
                                            context,
                                          ).scaffoldBackgroundColor,
                                          child: MultiBlocProvider(
                                            providers: [
                                              BlocProvider(
                                                create: (context) =>
                                                    getIt<OtpCubit>(),
                                              ),
                                              BlocProvider(
                                                create: (context) =>
                                                    RegisterCubits(),
                                              ),
                                            ],
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(
                                                vertical: 8.0.h,
                                                horizontal: 15.0.w,
                                              ),
                                              child:
                                                  const SingleChildScrollView(
                                                    child: Column(
                                                      children: [
                                                        PhoneAuth(
                                                          follower: false,
                                                          subscriber: true,
                                                          deler: true,
                                                          personal: false,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                                verticalSpace(12),
                              ],
                            ),
                          ),
                        );
                      },
                    );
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
