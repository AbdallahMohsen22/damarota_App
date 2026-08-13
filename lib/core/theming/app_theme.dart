import 'package:flutter/material.dart';

class AppTheme {
  // ── ألوان ثابتة يرجع إليها كل مكان ──────────────────────
  static const Color titanium = Color(0xFFA67F62); // PRIMARY — لا يتغير
  static const Color titaniumLight = Color(
    0xFFD2B095,
  ); // titanium فاتح (dark mode)
  static const Color titaniumPale = Color(0xFFF0EAD8); // خلفية أيقونات / بطاقات
  static const Color titaniumBorder = Color(0xFFD2B095); // حدود ذهبية خفيفة

  static const Color bgWhite = Color(0xFFFFFFFF);
  static const Color bgOffWhite = Color(0xFFFAF8F5);
  static const Color bgSurface = Color(0xFFF5F5F5);
  static const Color bgDivider = Color(0xFFE0E0E0);

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF5A5A5A);
  static const Color textHint = Color(0xFF9E9E9E);

  static const Color bgDark = Color(0xFF1A1A1A);
  static const Color bgDarkSurface = Color(0xFF242424);
  static const Color bgDarkCard = Color(0xFF2E2E2E);
  static const Color textDarkPrim = Color(0xFFF5F5F5);
  static const Color textDarkSec = Color(0xFFBDBDBD);

  // ── Light Theme ──────────────────────────────────────────
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgOffWhite,
    primaryColor: titanium,
    colorScheme: const ColorScheme.light(
      primary: titanium,
      onPrimary: Colors.white,
      secondary: Color(0xFF235E6F),
      onSecondary: Colors.white,
      surface: bgSurface,
      onSurface: textPrimary,
      error: Color(0xFFD32F2F),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bgWhite,
      foregroundColor: textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    ),
    cardTheme: const CardThemeData(
      color: bgWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: bgDivider, width: 0.8),
      ),
    ),
    iconTheme: const IconThemeData(color: textPrimary),
    dividerTheme: const DividerThemeData(color: bgDivider, thickness: 0.8),
    textTheme: const TextTheme(
      // عناوين رئيسية
      headlineLarge: TextStyle(
        color: textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.3,
      ),
      headlineMedium: TextStyle(
        color: textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        color: textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      // جسم النص
      bodyLarge: TextStyle(
        color: textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        color: textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        color: textHint,
        fontSize: 10,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      // labels
      labelLarge: TextStyle(
        color: textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        color: textHint,
        fontSize: 10,
        fontWeight: FontWeight.w400,
      ),
    ),
  );

  // ── Dark Theme ───────────────────────────────────────────
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    primaryColor: titaniumLight,
    colorScheme: const ColorScheme.dark(
      primary: titaniumLight,
      onPrimary: bgDark,
      secondary: Color(0xFF5DA8FF),
      onSecondary: Colors.black,
      surface: bgDarkSurface,
      onSurface: textDarkPrim,
      error: Color(0xFFEF5350),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: bgDark,
      foregroundColor: textDarkPrim,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: textDarkPrim,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    ),
    cardTheme: const CardThemeData(
      color: bgDarkCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: Color(0xFF3A3A3A), width: 0.8),
      ),
    ),
    iconTheme: const IconThemeData(color: textDarkPrim),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF3A3A3A),
      thickness: 0.8,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: textDarkPrim,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.3,
      ),
      headlineMedium: TextStyle(
        color: textDarkPrim,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        color: textDarkPrim,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        color: textDarkPrim,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        color: textDarkSec,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        color: Color(0xFF757575),
        fontSize: 10,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        color: textDarkPrim,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: textDarkSec,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        color: Color(0xFF757575),
        fontSize: 10,
        fontWeight: FontWeight.w400,
      ),
    ),
  );
}
