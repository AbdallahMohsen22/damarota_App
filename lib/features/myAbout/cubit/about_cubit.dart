import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/networking/api_constants.dart';
import 'about_state.dart';

class AboutCubit extends Cubit<AboutState> {
  AboutCubit() : super(AboutInitial());

  final _dio = Dio();

  Map<String, String> get _headers => {
        ApiConstants.tokenTitle: ApiConstants.tokenBody,
        'Content-Type': 'application/json',
      };

  Future<void> updateAbout({
    required String userId,
    required String newAbout,
    required Map<String, String> currentSocialLinks,
  }) async {
    emit(AboutLoading());
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}Profile/social-links',
        queryParameters: {'UserId': userId},
        options: Options(headers: _headers),
        data: {
          'socialLinks': currentSocialLinks,
          'about': newAbout,
        },
      );
      if (response.statusCode == 200) {
        emit(AboutUpdateSuccess(newAbout));
      } else {
        emit(AboutError("فشل في تحديث النبذة"));
      }
    } catch (e) {
      emit(AboutError("حدث خطأ أثناء التحديث"));
    }
  }

  Future<void> updateSocialLinks({
    required String userId,
    required Map<String, String> socialLinks,
    required String currentAbout,
  }) async {
    emit(AboutLoading());
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}Profile/social-links',
        queryParameters: {'UserId': userId},
        options: Options(headers: _headers),
        data: {
          'socialLinks': socialLinks,
          'about': currentAbout,
        },
      );
      if (response.statusCode == 200) {
        emit(SocialLinksUpdateSuccess());
      } else {
        emit(AboutError("فشل في تحديث روابط التواصل"));
      }
    } catch (e) {
      emit(AboutError("حدث خطأ أثناء تحديث الروابط"));
    }
  }
}
