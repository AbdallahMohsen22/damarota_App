import 'package:dio/dio.dart';

import '../networking/api_constants.dart';

class MainCategorynameService {
  final Dio _dio;

  MainCategorynameService(this._dio);

  Future<Map<String, int>?> getCategoryIdsByNames({
    required String mainCategoryName,
    String? subCategoryName,
  }) async {
    try {
      print(
          "Fetching category IDs for main: $mainCategoryName, sub: $subCategoryName");

      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}MainCategory/GetSubAndMainCategoryIdByNames',
        queryParameters: {
          'mainCategoryName': mainCategoryName,
          if (subCategoryName != null) 'subCategoryName': subCategoryName,
        },
        options: Options(headers: {
          'Accept': '*/*',
        }),
      );

      print('....................response ${response.data}');

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final data = Map<String, int>.from(response.data);

        print("Fetched IDs: $data");
        return data;
      } else {
        print("Unexpected response format: ${response.data}");
        return null;
      }
    } catch (e) {
      print("Error fetching category IDs: $e");
      return null;
    }
  }
}
