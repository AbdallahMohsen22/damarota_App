import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'alert_search_state.dart';

class AlertSearchCubit extends Cubit<AlertSearchState> {
  AlertSearchCubit() : super(AlertSearchInitial());

  final _dio = Dio();

  Map<String, String> get _headers => {
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
      };

  Future<void> createAlert({
    required String carMake,
    required String carModel,
    required int modelYear,
    required double maxPrice,
  }) async {
    emit(AlertSearchLoading());
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}Search/CreateAlertSearch',
        queryParameters: {
          'UserId': uId,
          'CarMake': carMake,
          'CarModel': carModel,
          'ModelYear': modelYear,
          'MaxPrice': maxPrice,
        },
        options: Options(headers: _headers),
      );
      if (response.statusCode == 200) {
        emit(AlertSearchCreated());
      } else {
        emit(AlertSearchError('Failed to create alert'));
      }
    } catch (e) {
      emit(AlertSearchError('Error: $e'));
    }
  }

  Future<void> fetchAlerts() async {
    if (uId == null) return;
    emit(AlertSearchLoading());
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}Search/AlertSearch/$uId',
        options: Options(headers: _headers),
      );
      if (response.statusCode == 200) {
        final list = (response.data as List? ?? [])
            .map((e) => e as Map<String, dynamic>)
            .toList();
        emit(AlertSearchLoaded(list));
      } else {
        emit(AlertSearchError('Failed to load alerts'));
      }
    } catch (e) {
      emit(AlertSearchError('Error: $e'));
    }
  }

  Future<void> deleteAlert(String alertId) async {
    if (uId == null) return;
    try {
      final response = await _dio.delete(
        '${ApiConstants.apiBaseUrl}Search/$alertId/user/$uId',
        options: Options(headers: _headers),
      );
      if (response.statusCode == 200) {
        await fetchAlerts(); // refresh list
      } else {
        emit(AlertSearchError('Failed to delete alert'));
      }
    } catch (e) {
      emit(AlertSearchError('Error: $e'));
    }
  }
}
