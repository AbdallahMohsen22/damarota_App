// lib/features/home/screens/damarota_page_screens/profile_follower_screen/
//   get_profile_visitor/getprofile_visitor_cuibt.dart
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../core/app_cache_service.dart';
import '../../../core/networking/api_constants.dart';
import '../../../core/shared_constants.dart';
import '../../home/screens/damarota_page_screens/profile_follower_screen/get_profile_data/model/profile_model.dart';
import 'getprofile_visitor_state.dart';

class GetProfileVisitorCubit extends Cubit<GetProfileVisitorState> {
  GetProfileVisitorCubit() : super(GetProfileInitial());

  static GetProfileVisitorCubit get(context) => BlocProvider.of(context);

  UserProfile? _userProfile;
  UserProfile? get userProfile => _userProfile;

  Future<void> getProfile({
    required String profileUserId,
    required String visitorId,
  }) async {
    final cacheKey = AppCacheService.visitorProfileKey(profileUserId);

    // Step 1: load from cache instantly
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final profile = UserProfile.fromJson(cached as Map<String, dynamic>);
        _userProfile = profile;
        emit(GetProfileLoaded(profile));
        hadCache = true;
        print('✅ [VisitorProfile] Loaded from cache instantly');
      } catch (e) {
        print('⚠️ [VisitorProfile] Cache parse error: $e');
      }
    } else {
      emit(GetProfileLoading());
    }

    // Step 2: refresh from API
    try {
      var dio = Dio();
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.getProfile}/$profileUserId',
        queryParameters: {"VisitorId": visitorId},
      );

      if (response.statusCode == 200) {
        print('🟢 RAW VISITOR API RESPONSE: ${response.data}');
        await AppCacheService.saveJson(cacheKey, response.data);
        final userProfile = UserProfile.fromJson(response.data);
        _userProfile = userProfile;
        emit(GetProfileLoaded(_userProfile!));
        print('✅ [VisitorProfile] API refreshed');
      } else {
        if (!hadCache) {
          emit(
            GetProfileError(response.statusMessage ?? 'Failed to load profile'),
          );
        }
      }
    } catch (e) {
      print('⚠️ [VisitorProfile] API error: $e');
      if (!hadCache) {
        String friendlyMessage;
        if (e is DioException) {
          // لو السيرفر رجع رسالة واضحة استخدمها، غير كده رسالة عامة قصيرة
          final serverMsg = e.response?.data is Map
              ? e.response?.data['messages']?.toString()
              : null;
          friendlyMessage = (serverMsg != null && serverMsg.isNotEmpty)
              ? serverMsg
              : 'تعذر تحميل البروفايل، حاول مرة أخرى';
        } else {
          friendlyMessage = 'حدث خطأ غير متوقع';
        }

        emit(GetProfileError(friendlyMessage));
        Constants.showToast(
          msg: friendlyMessage,
          gravity: ToastGravity.BOTTOM,
          color: Colors.red,
        );
      }
    }
  }
}
