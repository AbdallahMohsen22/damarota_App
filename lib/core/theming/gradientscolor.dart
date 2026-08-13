import 'package:flutter/material.dart';

class GradientsManager {
  // ── 3 درجات مستخرجة من لوجو العميل مباشرة ──────────────────
  // Light: #D5B397 | Mid: #A8876F | Dark: #795A45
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

  static LinearGradient softGoldGradient(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? const LinearGradient(
            colors: [
              Color(0xFFD2B095), // فاتح
              Color(0xFFB49076), // وسط
              Color(0xFFA67F62), // غامق
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          )
        : const LinearGradient(
            colors: [
              Color(0xFFD2B095), // فاتح
              Color(0xFFB49076), // وسط
              Color(0xFFA67F62), // غامق
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          );
  }
}
