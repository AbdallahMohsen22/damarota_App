import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cache_helper.dart';
// class ThemeCubit extends Cubit<ThemeMode> {
//   ThemeCubit() : super(ThemeMode.light);
//
//   void toggleTheme(bool isDark) {
//     emit(isDark ? ThemeMode.dark : ThemeMode.light);
//   }
// }

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _prefKey = 'theme_mode';

  ThemeCubit() : super(ThemeMode.light) {
    _loadTheme();
  }

  void _loadTheme() async {
    // نحاول قراءة القيمة من التخزين
    final saved = CacheHelper.getData(key: _prefKey);
    if (saved != null) {
      // القيمة محفوظة كـ int index لـ ThemeMode
      emit(ThemeMode.values[saved]);
    } else {
      emit(ThemeMode.light);
    }
  }

  void toggleTheme(bool isDark) async {
    final newTheme = isDark ? ThemeMode.dark : ThemeMode.light;
    emit(newTheme);
    await CacheHelper.saveData(key: _prefKey, value: newTheme.index);
  }
}
