import 'package:dio/dio.dart';

import '../../core/networking/api_constants.dart';
import 'carModel.dart';

class CarModelService {
  final Dio _dio = Dio();
  List<CarModel> carModelList = [];


  Future<List<CarModel>> getCarModelsByMakeId(int carMakeId) async {
    String contentTypeBody = 'application/json';

    var headers = {
      ApiConstants.contentTypeTitle: contentTypeBody,
      ApiConstants.tokenTitle: ApiConstants.tokenBody
    };
    final String url = '${ApiConstants.apiBaseUrl}CarMakes/GetAllModel?id=$carMakeId';

    try {
      final response = await _dio.get(
          url,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;

        // ⚠️ هنا التغيير: لا يوجد 'result'، البيانات مباشرةً List
        if (responseData is List) {

          carModelList = responseData
              .map((json) => CarModel.fromJson(json))
              .toList();


          return carModelList;
        } else {
          return [];
        }
      } else {
        throw DioException(
          requestOptions: RequestOptions(path: url),
          error: 'Failed to fetch car models: ${response.statusMessage}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching car models: $e');
    }
  }

  CarModel? getCarModelByName(String? name) {
    if (name == null || name.trim().isEmpty) return null;

    final String normalizedInput = name.trim().toLowerCase();

    for (var model in carModelList) {
      if (model.name?.trim().toLowerCase() == normalizedInput) {
        print('-........................ ${model.name}');

        return model;
      }
    }

    return null;
  }



}
