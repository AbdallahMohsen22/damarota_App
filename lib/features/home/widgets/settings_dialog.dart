import 'dart:ui';
import 'package:damarota_new/core/shared_constants.dart';
import 'package:damarota_new/features/home/widgets/contact_dialog.dart';
import 'package:damarota_new/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/helpers/spacing.dart' show horizontalSpace, verticalSpace;
import '../../../core/theming/colors.dart';
import '../../../core/locale/cubit/locale_cubit.dart';
import '../../../core/theming/cubit/theme_cubit.dart';
import '../../../core/theming/gradientscolor.dart';
import '../../../core/theming/styles.dart';
import '../../../core/widgets/subscription_tier_tile.dart';
import '../../../damarota_app.dart';
import '../../auth/account/cubit/account_manage_cubit.dart';
import '../../auth/changepassword/changepassworddialog.dart';
import '../../auth/changepassword/cubit/changepassword_cubit.dart';
import '../screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_cuibt.dart';
import '../screens/damarota_page_screens/profile_follower_screen/get_profile_data/get_profile_state.dart';

void settingsDialog() {
  final context = navigatorKey.currentContext!;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => const _SettingsSheetContent(),
  );
}

class _SettingsSheetContent extends StatelessWidget {
  const _SettingsSheetContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12, blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 36,
              height: 4,
              margin: EdgeInsets.only(top: 8.h, bottom: 8.h),
              decoration: BoxDecoration(
                color: ColorsManager.sofltGoldGrey2(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Text(
              S.of(context).settings,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontFamily: 'Jannah',
                letterSpacing: -.3,
              ),
            ),

            verticalSpace(8),
            _GoldDivider(),
            verticalSpace(10),

            // Scrollable body
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Language row
                    Row(
                      children: [
                        Expanded(
                            child: _buildLangButton(context, 'English', true)),
                        SizedBox(width: 8.w),
                        Expanded(
                            child: _buildLangButton(context, 'العربية', false)),
                      ],
                    ),

                    verticalSpace(8),

                    // Country
                    _SettingsTile(
                      icon: Icons.flag_outlined,
                      label: S.of(context).country,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            S.of(context).uae,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: ColorsManager.secondaryText(context),
                            ),
                          ),
                          SizedBox(width: 5.w),
                          Image.asset(
                            'assets/images/emirates_icon.png',
                            height: 16.h,
                            width: 24.w,
                          ),
                          SizedBox(width: 4.w),
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 12.sp,
                              color: ColorsManager.secondaryText(context)),
                        ],
                      ),
                      onTap: () {},
                    ),

                    verticalSpace(4),

                    // Dark mode
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, themeMode) {
                        final isDark = themeMode == ThemeMode.dark;
                        return _SettingsTile(
                          icon: Icons.dark_mode_outlined,
                          label: S.of(context).darkMode,
                          trailing: _GoldSwitch(
                            value: isDark,
                            onChanged: (value) {
                              navigatorKey.currentContext!
                                  .read<ThemeCubit>()
                                  .toggleTheme(value);
                              Navigator.of(context).pop();
                              Future.delayed(const Duration(milliseconds: 50),
                                  settingsDialog);
                            },
                          ),
                          onTap: () {
                            navigatorKey.currentContext!
                                .read<ThemeCubit>()
                                .toggleTheme(!isDark);
                            Navigator.of(context).pop();
                            Future.delayed(const Duration(milliseconds: 50),
                                settingsDialog);
                          },
                        );
                      },
                    ),

                    // Account section
                    if (uId != null) ...[
                      verticalSpace(8),
                      _GoldDivider(),
                      verticalSpace(8),

                      Text(
                        S.of(context).account,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: .08.sp,
                          color: ColorsManager.secondaryText(context),
                        ),
                      ),

                      verticalSpace(4),
                      // ✅ جديد: Subscription Plan
                      BlocBuilder<GetProfileCubit, GetProfileState>(
                        builder: (context, state) {
                          final tier = state is GetProfileLoaded
                              ? state.profile.subscriptionTier
                              : null;
                          return SubscriptionTierTile(
                            tier: tier,
                            onTap: () =>
                                _showSubscriptionInfoDialog(context, tier),
                          );
                        },
                      ),

                      verticalSpace(4),

                      _SettingsTile(
                        icon: Icons.lock_outline_rounded,
                        label: S.of(context).changePassword,
                        trailing: Icon(Icons.arrow_forward_ios_rounded,
                            size: 12.sp,
                            color: ColorsManager.secondaryText(context)),
                        onTap: () {
                          Navigator.pop(context);
                          showChangePasswordDialog(context);
                        },
                      ),

                      verticalSpace(4),

                      _SettingsTile(
                        icon: Icons.logout_rounded,
                        label: S.of(context).logOut,
                        trailing: Icon(Icons.arrow_forward_ios_rounded,
                            size: 12.sp,
                            color: ColorsManager.secondaryText(context)),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(S.of(context).confirmation),
                              content:
                                  Text(S.of(context).areYouSureYouWantToLogout),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(S.of(context).cancel),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Constants.signOut(context);
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  },
                                  child: Text(S.of(context).confirm),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      verticalSpace(4),

                      // Delete account — subtle red row, no heavy container
                      InkWell(
                        onTap: () => _showDeleteAccountDialog(context),
                        borderRadius: BorderRadius.circular(10.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.w, vertical: 10.h),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.18),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28.w,
                                height: 28.w,
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(7.r),
                                ),
                                child: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 15.sp,
                                  color: Colors.red.withOpacity(0.85),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: Text(
                                  S.of(context).deleteAccount,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.red.withOpacity(0.85),
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 11.sp,
                                color: Colors.red.withOpacity(0.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    SizedBox(
                        height: MediaQuery.of(context).padding.bottom + 16.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSubscriptionInfoDialog(BuildContext context, String? tier) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          S.of(context).subscriptionPlan,
          style: TextStyles.font16BlackBold(context),
          textAlign: TextAlign.center,
        ),
        content: Text(
          S.of(context).contactSupportToChangePlan,
          style: TextStyles.font14GrayRegular(context),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              S.of(context).cancel,
              style: TextStyle(
                foreground: ColorsManager.deepGoldPaint(context),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              contactDialog(
                  context); // الديالوج الموجود عندك بالفعل في damarota_screen.dart
            },
            child: Text(
              S.of(context).contactSupport,
              style: TextStyle(
                foreground: ColorsManager.deepGoldPaint(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isObscurePassword = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(S.of(context).deleteAccount),
          content: SizedBox(
            height: 110.h,
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: passwordController,
                    obscureText: isObscurePassword,
                    decoration: InputDecoration(
                      labelText: S.of(context).confirmPassword,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                            () => isObscurePassword = !isObscurePassword),
                        icon: Icon(isObscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility),
                      ),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? S.of(context).pleaseEnterYourPassword
                        : null,
                  ),
                  verticalSpace(15),
                  Center(
                    child: Text(
                        S.of(context).areYouSureYouWantToDeleteYourAccount),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(S.of(context).cancel),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context);
                  context.read<AccountCubit>().deleteAccount(uId!, context);
                }
              },
              child: Text(S.of(context).delete),
            ),
          ],
        ),
      ),
    );
  }
}

// Language button
Widget _buildLangButton(BuildContext context, String title, bool isEnglish) {
  return Container(
    decoration: BoxDecoration(
      gradient: GradientsManager.mainGoldGradient(context),
      borderRadius: BorderRadius.circular(9.r),
    ),
    child: ElevatedButton(
      onPressed: () =>
          context.read<LocaleCubit>().setLocale(isEnglish ? 'en' : 'ar'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9.r)),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          color: Colors.black,
          fontFamily: 'Jannah',
        ),
      ),
    ),
  );
}

// Settings tile — compact version
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: ColorsManager.softGold(context).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: ColorsManager.softGold(context).withOpacity(0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFD2B095),
                    Color(0xFFB49076),
                    Color(0xFFA67F62),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(7.r),
              ),
              child: Icon(icon, size: 15.sp, color: Colors.black),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _GoldSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _GoldSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFFA67F62),
      activeTrackColor: const Color(0xFFD2B095).withOpacity(0.5),
    );
  }
}

class _GoldDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFD2B095),
            Color(0xFFB49076),
            Color(0xFFA67F62),
          ],
        ),
      ),
    );
  }
}

void showChangePasswordDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => ChangePasswordCubit(),
      child: const ChangePasswordDialog(),
    ),
  );
}
