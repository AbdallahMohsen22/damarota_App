import 'package:dio/dio.dart';
import '../../core/networking/api_constants.dart';
import 'carTrim_model.dart';

class CarTrimService {
  final Dio dio;
  List<CarTrim> carTrimList = [];
  CarTrimService(this.dio);

  Future<List<CarTrim>> getCarTrims(int carModelId) async {
    String contentTypeBody = 'application/json';

    var headers = {
      ApiConstants.contentTypeTitle: contentTypeBody,
      ApiConstants.tokenTitle: ApiConstants.tokenBody
    };
    try {

      final String url = '${ApiConstants.apiBaseUrl}CarTrims/GetAllTrimByModel?modelId=$carModelId';
      final response = await dio.get(url,options: Options(headers: headers), );

      if (response.statusCode == 200 && response.data != null) {
        // ⚠️ لا يوجد 'result' — البيانات عبارة عن قائمة مباشرةً
        final List<dynamic> dataList = response.data;
        carTrimList = dataList
            .map((json) => CarTrim.fromJson(json as Map<String, dynamic>))
            .toList();
        return carTrimList;
      } else {
        return [];
      }
    } catch (e) {
      print("Error fetching car trims: $e");
      rethrow;
    }
  }



  CarTrim? getCarTrimByName(String? name) {
    if (name == null || name.trim().isEmpty) return null;

    final String lowerCaseName = name.toLowerCase();

    try {

      return carTrimList.firstWhere(
            (trim) => trim.name?.toLowerCase() == lowerCaseName,
      );
    } catch (e) {
      // لم يتم العثور على أي عنصر
      return null;
    }
  }
}
