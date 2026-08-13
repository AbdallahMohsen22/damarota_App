import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/features/main_category/model/category_model.dart';
import 'package:damarota_new/features/sub_categories/model/sub_categories_model.dart';

class CategoryGate {
  final Dio _dio = Dio();

  /// جلب جميع المين كاتيجوري (Main Categories)
  Future<List<Category>> getMainCategories() async {
    try {
      final response = await _dio.get('${ApiConstants.apiBaseUrl}MainCategory');
      log('Raw Main Categories from API: ${response.data}');

      if (response.statusCode != 200) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'Status code: ${response.statusCode}',
        );
      }

      // return (response.data as List).map((json) => Category.fromJson(json)).toList();
      final List<Category> categories = (response.data as List)
          .map((json) => Category.fromJson(json))
          .where((category) => !category.isHide)
          .toList();

      // ✨ طباعة النتيجة بعد الفلترة
      log('Filtered Main Categories: $categories');

      return categories;
    } on DioException catch (e) {
      log('Dio Error: ${e.message}\nURL: ${e.requestOptions.uri}');
      rethrow; // أو return [];
    } catch (e) {
      log('Unexpected Error: $e');
      rethrow; // أو return [];
    }
  }

  /// جلب الساب كاتيجوري حسب آي دي المين كاتيجوري
  Future<List<Subcategory>> getSubCategories(int categoryId) async {
    try {
      final url =
          '${ApiConstants.apiBaseUrl}MainCategory/GetAllSubCategory?id=$categoryId';
      log('📂 [CategoryGate] Fetching subcategories for category ID: $categoryId');
      log('📂 [CategoryGate] URL: $url');

      final response = await _dio.get(url);

      log('✅ [CategoryGate] Response Status: ${response.statusCode}');

      // Print raw response data
      log('📦 [CategoryGate] ========== RAW RESPONSE DATA ==========');
      log('📦 [CategoryGate] Response Data Type: ${response.data.runtimeType}');
      log('📦 [CategoryGate] Response Data: ${response.data}');
      log('📦 [CategoryGate] ==========================================');

      // إضافة تحقق من استجابة الـ API
      if (response.statusCode == 200) {
        if (response.data != null && response.data.isNotEmpty) {
          // Parse all subcategories first (before filtering)
          final rawDataList = response.data as List;
          final List<Subcategory> allSubcategories =
              rawDataList.map((json) => Subcategory.fromJson(json)).toList();

          // Print all subcategories before filtering
          log('📋 [CategoryGate] ========== ALL SUBCATEGORIES (BEFORE FILTERING) ==========');
          for (int i = 0; i < allSubcategories.length; i++) {
            final sub = allSubcategories[i];
            final rawJson = rawDataList[i] as Map<String, dynamic>;
            log('📋 [CategoryGate] Subcategory #${i + 1}:');
            log('   - ID: ${sub.id}');
            log('   - Name: ${sub.name}');
            log('   - Image: ${sub.image}');
            log('   - Count: ${sub.count}');
            log('   - IsHide: ${sub.isHide}');
            if (rawJson.containsKey('mainCategoryId')) {
              log('   - MainCategoryId (from JSON): ${rawJson['mainCategoryId']}');
            }
            log('   - Raw JSON: $rawJson');
            log('   - Full Object: $sub');
            log('   ---');
          }
          log('📋 [CategoryGate] ========================================================');

          // Filter hidden subcategories
          final List<Subcategory> subcategories =
              allSubcategories.where((subcat) => !subcat.isHide).toList();

          // Print filtered subcategories
          log('✨ [CategoryGate] ========== FILTERED SUBCATEGORIES (AFTER FILTERING) ==========');
          log('✨ [CategoryGate] Total before filtering: ${allSubcategories.length}');
          log('✨ [CategoryGate] Total after filtering: ${subcategories.length}');
          log('✨ [CategoryGate] Hidden subcategories: ${allSubcategories.length - subcategories.length}');
          for (int i = 0; i < subcategories.length; i++) {
            final sub = subcategories[i];
            log('✨ [CategoryGate] Subcategory #${i + 1}:');
            log('   - ID: ${sub.id}');
            log('   - Name: ${sub.name}');
            log('   ---');
          }
          log('✨ [CategoryGate] =============================================================');

          // Print summary
          log('📊 [CategoryGate] ========== SUMMARY ==========');
          log('📊 [CategoryGate] Category ID: $categoryId');
          log('📊 [CategoryGate] Total Subcategories (all): ${allSubcategories.length}');
          log('📊 [CategoryGate] Total Subcategories (filtered): ${subcategories.length}');
          log('📊 [CategoryGate] All IDs: ${allSubcategories.map((s) => s.id).toList()}');
          log('📊 [CategoryGate] All Names: ${allSubcategories.map((s) => s.name).toList()}');
          log('📊 [CategoryGate] Filtered IDs: ${subcategories.map((s) => s.id).toList()}');
          log('📊 [CategoryGate] Filtered Names: ${subcategories.map((s) => s.name).toList()}');
          log('📊 [CategoryGate] =============================');

          return subcategories;
        } else {
          // استجابة فارغة
          log('⚠️ [CategoryGate] Warning: Sub Categories for Category ID $categoryId is empty.');
          log('⚠️ [CategoryGate] Response data is null or empty: ${response.data}');
          return [];
        }
      } else {
        // حالة فشل الاستجابة من السيرفر
        log('❌ [CategoryGate] Error: Failed to load Sub Categories for Category ID $categoryId');
        log('❌ [CategoryGate] Status Code: ${response.statusCode}');
        log('❌ [CategoryGate] Response Data: ${response.data}');
        return [];
      }
    } catch (e, stackTrace) {
      // التعامل مع الأخطاء
      log('❌ [CategoryGate] Error fetching Sub Categories for Category ID $categoryId');
      log('❌ [CategoryGate] Error: $e');
      log('❌ [CategoryGate] Error Type: ${e.runtimeType}');
      log('❌ [CategoryGate] Stack Trace: $stackTrace');
      return [];
    }
  }

  /// بناء الخريطة التي تربط كل Main Category بالـ Sub Categories الخاصة به
  Future<Map<String, List<String>>> getCityZoneMapping() async {
    final Map<String, List<String>> cityZoneMap = {};

    try {
      final mainCategories = await getMainCategories();

      // تحقق من أن المين كاتيجوري تم جلبها بنجاح
      if (mainCategories.isEmpty) {
        log('.....................Warning: No main categories available.');
        return cityZoneMap;
      }

      // تنفيذ طلبات جلب الساب كاتيجوري بشكل متوازي
      final futures = mainCategories.map((category) async {
        final subcategories = await getSubCategories(category.id);
        final zoneNames = subcategories.map((e) => e.name).toList();
        cityZoneMap[category.name] = zoneNames;
      });

      await Future.wait(futures);

      log('City Zone Map fetched successfully: $cityZoneMap'); // سجل هنا

      return cityZoneMap;
    } catch (e) {
      // التعامل مع الأخطاء
      log('........................Error building city-zone mapping: $e');
      return cityZoneMap;
    }
  }

  Future<Map<String, List<String>>> getCityZoneMappingForUpdate() async {
    final Map<String, List<String>> cityZoneMap = {};

    try {
      final mainCategories = await getMainCategories();

      if (mainCategories.isEmpty) {
        log('.....................Warning: No main categories available.');
        return cityZoneMap;
      }

      final futures = mainCategories.map((category) async {
        final subcategories = await getSubCategories(category.id);

        // استخرج الأسماء فقط بعد التنسيق
        final zoneNames = subcategories
            .where((subcat) => !subcat.isHide)
            .map((subcat) => subcat.name.trim())
            .toSet()
            .toList();

        // تنسيق المفتاح لإضافة "Motor Zone" إن لزم
        String cityName = category.name.trim();

        // مثال على تعديل الاسم حسب النوع
        if (cityName == 'Trade') {
          cityName = 'Trade / Motor Zone';
        } else if (cityName == 'Rental') {
          cityName = 'Rental / Motor Zone';
        } else if (cityName == 'Industrial') {
          cityName = 'Export Motor Zone';
        }

        cityZoneMap[cityName] = zoneNames;
      });

      await Future.wait(futures);

      log('City Zone Map for Update fetched successfully: $cityZoneMap');

      return cityZoneMap;
    } catch (e) {
      log('........................Error building city-zone mapping in update: $e');
      return cityZoneMap;
    }
  }

  Future<Map<String, List<String>>> getInitialCityZoneMapping() async {
    final Map<String, List<String>> mapping = {};
    try {
      final cities = await getMainCategories();
      for (var city in cities) {
        final zones = await getSubCategories(city.id);
        mapping[city.name] = zones.map((z) => z.name).toList();
      }
      return mapping;
    } catch (e) {
      log('Error in getInitialCityZoneMapping: $e');
      return {};
    }
  }
}
