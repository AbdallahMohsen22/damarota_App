import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'compare_state.dart';

class CompareCubit extends Cubit<CompareState> {
  CompareCubit() : super(CompareInitial());

  final _dio = Dio();

  Map<String, String> get _headers => {
    ApiConstants.tokenTitle: ApiConstants.tokenBody,
  };

  Map<String, dynamic>? selectedCar1;
  Map<String, dynamic>? selectedCar2;

  Future<void> searchCars({
    required String businessGate,
    required String conditionMotor,
    String? searchKey,
    String? carMake,
    String? carModel,
    String? carTrim,
    double? modelYear,
    bool isRent = false,
  }) async {
    emit(CompareSearchLoading());
    try {
      final params = <String, dynamic>{
        'userId': uId ?? guestUserId,
        'businessGate': businessGate,
        'conditionMotor': conditionMotor,
        'pageSize': 20,
      };
      if (searchKey != null && searchKey.trim().isNotEmpty) {
        params['searchKey'] = searchKey.trim();
      }

      if (isRent) params['isRent'] = true;
      if (carMake != null && carMake.isNotEmpty) params['carMake'] = carMake;
      if (carModel != null && carModel.isNotEmpty)
        params['carModel'] = carModel;
      if (carTrim != null && carTrim.isNotEmpty) params['carTrim'] = carTrim;
      if (modelYear != null) params['modelYear'] = modelYear;

      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Search/SmartSearchInPosts',
        queryParameters: params,
        options: Options(headers: _headers),
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final results = (data['result'] as List? ?? []);
        emit(CompareSearchLoaded(results));
      } else {
        emit(CompareError('Search failed'));
      }
    } catch (e) {
      emit(CompareError('Error: $e'));
    }
  }

  void selectCar(Map<String, dynamic> car, int slot) {
    if (slot == 1) {
      selectedCar1 = car;
    } else {
      selectedCar2 = car;
    }
    emit(CompareCarSelected(car1: selectedCar1, car2: selectedCar2));
  }

  void clearSelection() {
    selectedCar1 = null;
    selectedCar2 = null;
    emit(CompareInitial());
  }

  Future<void> compare() async {
    if (selectedCar1 == null || selectedCar2 == null) {
      emit(CompareError('Please select two cars first'));
      return;
    }
    final id1 = selectedCar1!['post']['id'] as int;
    final id2 = selectedCar2!['post']['id'] as int;
    emit(CompareLoading());
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Search/compare',
        queryParameters: {
          'userId': uId ?? guestUserId,
          'carId1': id1,
          'carId2': id2,
        },
        options: Options(headers: _headers),
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        emit(
          CompareLoaded(
            car1: data['car1'] as Map<String, dynamic>,
            car2: data['car2'] as Map<String, dynamic>,
          ),
        );
      } else {
        emit(CompareError('Comparison failed'));
      }
    } catch (e) {
      emit(CompareError('Error: $e'));
    }
  }
}
