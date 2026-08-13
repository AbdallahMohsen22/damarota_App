import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:damarota_new/core/shared_constants.dart';
import 'search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(SearchInitial());

  final _dio = Dio();

  Map<String, String> get _headers => {
    ApiConstants.tokenTitle: ApiConstants.tokenBody,
  };

  List<dynamic> _lastResults = [];
  List<dynamic> get lastResults => _lastResults;

  Future<void> search({
    String? searchKey,
    required String businessGate,
    required String conditionMotor,
    String? carMake,
    String? carModel,
    String? carTrim,
    double? modelYear,
    bool isRent = false,
  }) async {
    emit(SearchLoading());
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
        _lastResults = results;
        emit(SearchLoaded(results));
      } else {
        emit(SearchError('Search failed'));
      }
    } catch (e) {
      emit(SearchError('Error: $e'));
    }
  }

  void clear() {
    _lastResults = [];
    emit(SearchInitial());
  }
}
