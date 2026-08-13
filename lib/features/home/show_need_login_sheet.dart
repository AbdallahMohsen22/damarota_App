import 'package:damarota_new/core/routing/routes.dart';
import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/styles.dart';
import 'package:damarota_new/core/widgets/app_text_booton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/helpers/extensitions.dart';
import 'package:damarota_new/generated/l10n.dart';
import '../../core/shared_constants.dart';
import 'guest_login_sheet.dart';
import 'widgets/become_member_dialog.dart';
import '../auth/login/login_screen.dart';

void showNeedLoginSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => DraggableScrollableSheet(
      initialChildSize: 0.60,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25.r)),
        ),
        child: NeedLoginSheet(scrollController: scrollController),
      ),
    ),
  );
}

class NeedLoginSheet extends StatelessWidget {
  final ScrollController scrollController;

  const NeedLoginSheet({super.key, required this.scrollController});

  static const _gradientColors = [
    Color(0xFFD2B095),
    Color(0xFFB49076),
    Color(0xFFA67F62),
  ];

  void _openLogin(BuildContext context) {
    Navigator.pop(context);
    showDialog(
      context: context,
      barrierColor: context.isTablet
          ? Theme.of(context).scaffoldBackgroundColor
          : null,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 5,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: SizedBox(
          width: 300.w,
          child: const SingleChildScrollView(
            child: Column(children: [LoginScreen()]),
          ),
        ),
      ),
    );
  }

  void _openBecomeAMember(BuildContext context) {
    Navigator.pop(context);
    showBecomeAMemberDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: _gradientColors),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          Container(
            height: 64.h,
            width: 64.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: _gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA67F62).withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person_add_rounded,
              color: Colors.black,
              size: 30,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            S.of(context).registrationRequired,
            style: GoogleFonts.cairo(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            S.of(context).loginRequiredMessage,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 13.sp,
              color: ColorsManager.secondaryText(context),
            ),
          ),
          SizedBox(height: 28.h),
          if (guestUserId == null) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  showGuestLoginDialog(context);
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 13.h),
                  side: BorderSide(
                    color: ColorsManager.deepGold(context).withOpacity(0.6),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  S.of(context).browseAsGuest,
                  style: GoogleFonts.cairo(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
          ],
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: _gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA67F62).withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => _openLogin(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                S.of(context).loginAMember,
                style: GoogleFonts.cairo(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: _gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFA67F62).withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => _openBecomeAMember(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                S.of(context).becomeAMember,
                style: GoogleFonts.cairo(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}
