import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../networking/api_constants.dart';

abstract class AddReportOnPostStates {}

class AddReportOnPostInitial extends AddReportOnPostStates {}

class AddReportOnPostLoading extends AddReportOnPostStates {}

class AddReportOnPostSuccess extends AddReportOnPostStates {}

class AddReportOnPostError extends AddReportOnPostStates {
  final String error;

  AddReportOnPostError(this.error);
}

class AddReportOnPostCubit extends Cubit<AddReportOnPostStates> {
  AddReportOnPostCubit() : super(AddReportOnPostInitial());

  static AddReportOnPostCubit get(context) => BlocProvider.of(context);

  void addReportOnPost({
    required String title,
    required int postId,
    required String userId,
  }) async {
    emit(AddReportOnPostLoading());

    final dio = Dio();
    var data = FormData.fromMap({
      'Title': title,
      'UserId': userId,
    });

    try {
      final response = await dio.request(
        '${ApiConstants.apiBaseUrl}Posts/AddReportOnPost',
        data: data,
        options: Options(
          method: 'POST',
          headers: {
            ApiConstants.contentTypeTitle: ApiConstants.contentTypeBody,
            ApiConstants.tokenTitle: ApiConstants.tokenBody,
          },
        ),
      );

      if (response.statusCode == 200 || response.data['success'] == true) {
        print("API Response ===>> ${response.data}");
        emit(AddReportOnPostSuccess());
      } else {
        print("API Response Failed ===>> ${response.data}");
        emit(AddReportOnPostError(
          'Failed to add report: ${response.statusMessage ?? 'Unknown error'}',
        ));
      }
    } on DioException catch (e) {
      print("Dio Error ===>> ${e.response?.data ?? e.message}");
      emit(AddReportOnPostError('Error occurred: ${e.response?.data ?? e.message}'));
    } catch (e) {
      emit(AddReportOnPostError('Unexpected error: $e'));
    }
  }

}
