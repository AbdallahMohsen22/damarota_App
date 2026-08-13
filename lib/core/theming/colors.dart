import 'package:flutter/material.dart';
import 'app_theme.dart';

// ============================================================
// ColorsManager — كل لون بيرجع على AppTheme Constants
// التيتانيوم #A6823A ثابت — باقي الألوان من الصورتين
// ============================================================

class ColorsManager {
  static LinearGradient mainGoldGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? const LinearGradient(
            colors: [
              Color(0xFFD2B095), // فاتح
              Color(0xFFB49076), // وسط
              Color(0xFFA67F62), // غامق
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [
              Color(0xFFD2B095), // فاتح
              Color(0xFFB49076), // وسط
              Color(0xFFA67F62), // غامق
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
  }

  // ── TITANIUM (Primary) — لا يتغير ────────────────────────
  static Color deepGold(BuildContext context) => const Color(0xFFB9957A);
  static Paint deepGoldPaint(
    BuildContext context, {
    double width = 120,
    double height = 20,
  }) {
    return Paint()
      ..shader = mainGoldGradient(
        context,
      ).createShader(Rect.fromLTWH(0, 0, width, height));
  }

  static TextStyle deepGoldTextStyle(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      foreground: Paint()
        ..shader = mainGoldGradient(context).createShader(
          const Rect.fromLTWH(0, 0, 200, 20), // bounding box تقريبي
        ),
    );
  }

  // خلفية أيقونات الأقسام (كريمي من الصورة)
  static Color categoryIconBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF2E2A20)
      : AppTheme.titaniumPale; // #F0EAD8

  // لون الأيقونة نفسها داخل القسم
  static Color categoryIconColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.titaniumLight
      : AppTheme.titanium;

  // اسم القسم
  static Color categoryTitleColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.textDarkPrim
      : AppTheme.textPrimary;

  // خلفية بطاقة القسم
  static Color categoryCardBg(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgDarkCard
      : AppTheme.bgWhite;

  // حدود بطاقة القسم
  static Color categoryCardBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF3A3A3A)
      : AppTheme.bgDivider;

  // ── BACKGROUNDS ──────────────────────────────────────────
  static Color scaffold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgDark
      : AppTheme.bgOffWhite;

  static Color surface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgDarkSurface
      : AppTheme.bgSurface;

  static Color moreLightGray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgDark
      : AppTheme.bgOffWhite;

  static Color softGold(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF2C2418)
      : AppTheme.titaniumPale;

  static Color sofltGoldGrey(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgSurface
      : AppTheme.bgSurface;

  static Color sofltGoldGrey2(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.bgSurface
      : AppTheme.textHint;

  // ── TEXT ─────────────────────────────────────────────────
  static Color primaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.textDarkPrim
      : AppTheme.textPrimary;

  static Color secondaryText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.textDarkSec
      : AppTheme.textSecondary;

  static Color darkBlue(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF9E9E9E)
      : AppTheme.textPrimary;

  // ── ICONS ─────────────────────────────────────────────────
  static Color icongrey(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.grey.shade500
      : Colors.grey.shade600;

  static Color mainBlue(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF5DA8FF)
      : const Color(0xFF0D465C);

  // ── GRAYS ─────────────────────────────────────────────────
  static Color gray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.grey[400]!
      : AppTheme.textSecondary;

  static Color lightGray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.grey[600]!
      : const Color(0xFFC2C2C2);

  static Color lighterGray(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.grey[700]!
      : AppTheme.bgDivider;

  static Color white(BuildContext context) => Colors.white;

  static Color black(BuildContext context) => Colors.black;

  // ── SELECTED / BADGE ──────────────────────────────────────
  static Color selected(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? AppTheme.titaniumLight
      : AppTheme.titanium;

  // ── ERROR ─────────────────────────────────────────────────
  static Color errorRed(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFFEF5350)
      : const Color(0xFFD32F2F);
}
