import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'username_model.dart';

abstract class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchSuccess extends SearchState {
  final List<UserModel> users;
  SearchSuccess(this.users);
}

class SearchError extends SearchState {
  final String error;
  SearchError(this.error);
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(SearchInitial());

  final Dio _dio = Dio();

  void searchUsers(String userName) async {
    emit(SearchLoading());

    try {
      final response = await _dio.get(
        "${ApiConstants.apiBaseUrl}Search/SearchInAllUser?userName=$userName",
      );

      // Parse the JSON response
      final List<UserModel> users = (response.data['result'] as List)
          .map((userJson) => UserModel.fromJson(userJson))
          .toList();

      emit(SearchSuccess(users));
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }
}
