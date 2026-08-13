import 'dart:developer';

import 'package:dio/dio.dart';

import '../../core/networking/api_constants.dart';
import 'carMake_model.dart';

class CarMakeService {
  final Dio dio;
  List<CarMake> carMakeList = [];

  CarMakeService(this.dio);

  Future<List<CarMake>> getCarMakes() async {
    try {
      final response =
          await dio.get("${ApiConstants.apiBaseUrl}CarMakes/GetAllCarMakes");
      log("......apiiii.........${ApiConstants.apiBaseUrl}CarMakes/GetAllCarMakes");

      if (response.statusCode == 200) {
        final data = response.data as List<dynamic>;
        carMakeList = data
            .map((e) => CarMake.fromJson(e as Map<String, dynamic>))
            .toList();
        //final carMakes = data.map((e) => CarMake.fromJson(e as Map<String, dynamic>)).toList();
        print("getCarMakes.......${data}");
        return carMakeList;
      } else {
        print("getCarMakes.......${response.statusCode}");
        throw Exception(
            'Failed to fetch car makes. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("getCarMakes.......${e}");
      throw Exception('Error fetching car makes: $e');
    }
  }

  CarMake? getCarMakeByName(String name) {
    try {
      return carMakeList.firstWhere(
        (make) => make.name?.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}
