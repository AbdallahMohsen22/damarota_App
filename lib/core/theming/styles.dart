import 'package:damarota_new/core/theming/colors.dart';
import 'package:damarota_new/core/theming/font_weight_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_theme.dart';

// ============================================================
// TextStyles — مبني على التيتانيوم + الأبيض/الرمادي/الأسود
//
// SCALE القياسي المعتمد:
//   Section Title  : 13.sp  w800
//   Card Title     : 12.sp  w700
//   Card Subtitle  : 10.sp  w400
//   Body           : 11.sp  w400
//   Caption/Label  : 9.sp   w400
//   Badge/Tiny     : 8.sp   w700
// ============================================================

class TextStyles {
  // ─── SECTION TITLES (عناوين الأقسام) ─────────────────────
  static TextStyle gfontsectionname(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w800,
    color: ColorsManager.primaryText(context),
    height: 1.3,
  );

  static TextStyle font8BlackRegular(BuildContext context) => TextStyle(
    fontSize: 8.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
  );

  // ─── CARD TITLES (اسم القسم داخل البطاقة) ────────────────
  static TextStyle bfontpostcardetails(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
    height: 1.3,
  );

  static TextStyle bfontpostcardetailsgold(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).primaryColor, // titanium
    height: 1.3,
  );

  static TextStyle bfontpostcardetailsgoldd(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    // color: ColorsManager.deepGold(context),
    foreground: ColorsManager.deepGoldPaint(context),

    height: 1.3,
  );

  // ─── FUEL / SPECS (مواصفات السيارة) ──────────────────────
  static TextStyle pfontsectionfuel(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
    height: 1.4,
  );

  static TextStyle pfontsectionfuelnotbold(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
    height: 1.4,
  );

  static TextStyle pfontsectionfuelreg(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
    height: 1.4,
  );

  static TextStyle pfontsectionfuelgold(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w600,
    color: Theme.of(context).primaryColor,
    height: 1.4,
  );

  // ─── PAYMENT / PRICE ──────────────────────────────────────
  static TextStyle blacfontsectionpayment(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
    height: 1.3,
  );

  // ─── CARD DETAILS (تفاصيل صغيرة) ─────────────────────────
  static TextStyle gfontcarddetails(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle gfontcarddetailsblack(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
  );

  static TextStyle gfontcarddetailsblue(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  // ─── NUMBERS ──────────────────────────────────────────────
  static TextStyle numbers(BuildContext context) => TextStyle(
    fontFamily: 'TradeGothic',
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.gray(context),
  );

  static TextStyle numbersText(BuildContext context) => TextStyle(
    fontFamily: 'numbers',
    fontSize: 9.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.gray(context),
  );

  // ─── SECONDARY SMALL TEXT ─────────────────────────────────
  static TextStyle osecondary8Text(BuildContext context) => TextStyle(
    fontSize: 8.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  static TextStyle osecondary9Text(BuildContext context) => TextStyle(
    fontSize: 9.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  // ─── FOLLOW BUTTON ────────────────────────────────────────
  static TextStyle fontFollowbutton(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    // color: ColorsManager.deepGold(context),
    foreground: ColorsManager.deepGoldPaint(context),
  );

  static TextStyle fontFollow1button(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    // color: ColorsManager.deepGold(context),
  );

  // ─── GOLD STYLES ──────────────────────────────────────────
  static TextStyle font15GoldRegular(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeightHelper.regular,
    // color: ColorsManager.deepGold(context),
    foreground: ColorsManager.deepGoldPaint(context),
  );

  // ─── WHITE STYLES ─────────────────────────────────────────
  static TextStyle font13WhiteBold(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle font14WhiteBold(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle font16WhiteSemiBold(BuildContext context) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static TextStyle font16WhiteMedium(BuildContext context) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    color: Colors.white,
  );

  static TextStyle font18WhiteBold(BuildContext context) => TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle font11WhiteBold(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );

  static TextStyle font7WhiteBold(BuildContext context) => TextStyle(
    fontSize: 7.sp,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle font12White(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // ─── SIZED BLACK/DARK STYLES ──────────────────────────────
  static TextStyle font10BlackBold(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font10exBold(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).brightness == Brightness.dark
        ? AppTheme.bgDark
        : Colors.white,
  );

  static TextStyle font11_5BlackBold(BuildContext context) => TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font12BlackBold(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font12WhiteBold(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font12DarkBlueBold(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font13BlackBold(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font13BlackRegular(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.secondaryText(context),
  );

  static TextStyle font13WhiteRegular(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font14BlackBold(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font15BlackBold(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font16BlackBold(BuildContext context) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font18BlackBold(BuildContext context) => TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font20BlackBold(BuildContext context) => TextStyle(
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font24BlackBold(BuildContext context) => TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font26BlackBold(BuildContext context) => TextStyle(
    fontSize: 26.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font10WhiteBold(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText(context),
  );

  // ─── BLUE STYLES ──────────────────────────────────────────
  static TextStyle font9MainBlueBold(BuildContext context) => TextStyle(
    fontSize: 9.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font13BlueSemiBold(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w600,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font13BlueRegular(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font14BlueSemiBold(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font15MainBlueBold(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font15MainBlueMedium(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w500,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font16MainBlueBold(BuildContext context) => TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font24BlueBold(BuildContext context) => TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font25BlueSemiBold(BuildContext context) => TextStyle(
    fontSize: 25.sp,
    fontWeight: FontWeight.w600,
    color: ColorsManager.mainBlue(context),
  );

  static TextStyle font32BlueBold(BuildContext context) => TextStyle(
    fontSize: 32.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.mainBlue(context),
  );

  // ─── DARK BLUE STYLES ─────────────────────────────────────
  static TextStyle font13DarkBlueMedium(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w500,
    color: ColorsManager.darkBlue(context),
    overflow: TextOverflow.ellipsis,
  );

  static TextStyle font13DarkBlueRegular(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.darkBlue(context),
  );

  static TextStyle font14DarkBlueMedium(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: ColorsManager.darkBlue(context),
    overflow: TextOverflow.clip,
  );

  static TextStyle font15DarkBlueMedium(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w500,
    color: ColorsManager.darkBlue(context),
  );

  // ─── GRAY STYLES ──────────────────────────────────────────
  static TextStyle font7_5GrayRegular(BuildContext context) => TextStyle(
    fontSize: 7.5.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  static TextStyle font8_5GrayRegular(BuildContext context) => TextStyle(
    fontSize: 8.5.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  static TextStyle font9GrayRegular(BuildContext context) => TextStyle(
    fontSize: 9.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
    fontFamily: 'Jannah',
  );

  static TextStyle font9_2BlackBold(BuildContext context) => TextStyle(
    fontSize: 9.5.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font9BlackBold(BuildContext context) => TextStyle(
    fontSize: 9.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.primaryText(context),
  );

  static TextStyle font9GreyBold(BuildContext context) => TextStyle(
    fontSize: 9.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.secondaryText(context),
  );

  static TextStyle font10GrayRegular(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
    fontFamily: 'Jannah',
  );

  static TextStyle font10GreyBold(BuildContext context) => TextStyle(
    fontSize: 10.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.secondaryText(context),
  );

  static TextStyle font12GrayRegular(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
    fontFamily: 'Jannah',
  );

  static TextStyle font12LightGrayRegular(BuildContext context) => TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.lightGray(context),
    overflow: TextOverflow.clip,
  );

  static TextStyle font13GrayRegular(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  static TextStyle font13GreyBold(BuildContext context) => TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.secondaryText(context),
  );

  static TextStyle font14GrayRegular(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.gray(context),
  );

  static TextStyle font14Graydigital(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.gray(context),
    fontFamily: 'Jannah',
  );

  static TextStyle font14GreyBold(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: Colors.grey[700],
  );

  static TextStyle font14LightGrayRegular(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.lightGray(context),
    overflow: TextOverflow.clip,
  );

  // ─── RED STYLES ───────────────────────────────────────────
  static TextStyle font14RedRegular(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: ColorsManager.errorRed(context),
  );

  static TextStyle font14RedBold(BuildContext context) => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.errorRed(context),
  );

  // ─── MISC ─────────────────────────────────────────────────
  static TextStyle loading(BuildContext context) => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w500,
    color: Colors.green,
  );
}
