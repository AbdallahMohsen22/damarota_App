import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class CountryState {
  final String name;
  final List<String> states;

  CountryState({required this.name, required this.states});

  factory CountryState.fromJson(Map<String, dynamic> json) {
    final String countryName = (json['name'] ?? '').toString().trim();
    if (countryName.isEmpty) {
      throw Exception('Invalid country name');
    }

    final List<dynamic> rawStates = json['states'] is List ? json['states'] : [];

    final Set<String> seen = <String>{};
    final List<String> uniqueStates = rawStates
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .where((s) => seen.add(s)) // ← يضيف فقط إذا لم يكن موجودًا
        .toList()
      ..sort();

    // 🔍 تحقق من التكرار
    if (rawStates.length != uniqueStates.length) {
      print('⚠️ تم إزالة تكرارات من الدولة: $countryName');
      final duplicates = rawStates
          .whereType<String>()
          .map((s) => s.trim())
          .fold<Map<String, int>>({}, (map, s) {
        map[s] = (map[s] ?? 0) + 1;
        return map;
      })
        ..removeWhere((key, value) => value <= 1);

      if (duplicates.isNotEmpty) {
        print('تكرارات في $countryName: $duplicates');
      }
    }

    return CountryState(name: countryName, states: uniqueStates);
  }
  }


class LocationService {
  /// تحميل قائمة الدول والدول مع إزالة التكرار والتنظيف
  static Future<List<CountryState>> loadCountries() async {
    try {
      // قراءة ملف JSON
      final String response =
      await rootBundle.loadString('assets/data/countries+states.json');

      final List<dynamic> data = json.decode(response);

      // تحويل البيانات وتصفية أي دولة غير صالحة
      final List<CountryState> countries = <CountryState>[];
      final Set<String> seenCountryNames = <String>{}; // لمنع تكرار الدول

      for (var item in data) {
        if (item is! Map<String, dynamic>) continue;

        try {
          final CountryState country = CountryState.fromJson(item);
          // تأكد أن اسم الدولة لم يُستخدم من قبل
          if (seenCountryNames.add(country.name)) {
            countries.add(country);
          } else {
            print('تم تخطي الدولة بسبب التكرار: ${country.name}');
          }
        } catch (e) {
          print('خطأ في معالجة الدولة: $item، السبب: $e');
          // يمكنك اختيار تخطي الخطأ أو رمي الاستثناء
        }
      }

      // ترتيب الدول أبجديًا (اختياري)
      countries.sort((a, b) => a.name.compareTo(b.name));

      return countries;
    } on FlutterError {
      throw Exception('فشل في قراءة الملف: تأكد من وجود الملف في المسار الصحيح');
    } on FormatException {
      throw Exception('فشل في تحليل JSON: الملف تالف أو غير صحيح');
    } catch (e) {
      throw Exception('خطأ غير متوقع أثناء تحميل الدول: $e');
    }
  }
}
