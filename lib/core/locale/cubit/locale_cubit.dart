import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cache_helper.dart';
import '../../shared_constants.dart';

/// Cubit that holds app locale. Language is read/saved via CacheHelper
/// so it can be changed from anywhere and persists.
class LocaleCubit extends Cubit<Locale> {
  static const String _localeKey = 'locale';

  LocaleCubit()
      : super(Locale(
            (CacheHelper.getData(key: _localeKey) ?? 'en').toString(), '')) {
    _syncLang();
  }

  void _syncLang() {
    lang = state.languageCode;
  }

  /// Toggles between Arabic and English, saves to cache, and emits new state.
  void changeLocale() {
    final next = state.languageCode == 'ar'
        ? const Locale('en', '')
        : const Locale('ar', '');
    emit(next);
    lang = next.languageCode;
    CacheHelper.saveData(key: _localeKey, value: next.languageCode);
  }

  /// Sets locale to a specific language code (e.g. 'ar', 'en').
  void setLocale(String languageCode) {
    final next = Locale(languageCode, '');
    emit(next);
    lang = next.languageCode;
    CacheHelper.saveData(key: _localeKey, value: next.languageCode);
  }
}
