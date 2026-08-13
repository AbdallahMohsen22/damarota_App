import 'dart:convert';
import 'dart:developer';

import 'package:damarota_new/core/cache_helper.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../../core/app_cache_service.dart';
import '../../../../../../core/networking/api_constants.dart';
import '../../../../../../core/shared_constants.dart';
import '../../../../../auth/login/model/UserModel.dart';
import 'get_profile_state.dart';
import 'model/profile_model.dart';

// Cubit

class GetProfileCubit extends Cubit<GetProfileState> {
  GetProfileCubit() : super(GetProfileInitial());

  static GetProfileCubit? get(context) => BlocProvider.of(context);
  final motorGateini = [];
  UserProfile? _userProfile;
  UserProfile? get userProfile => _userProfile;

  void _emitSafely(GetProfileState state) {
    if (!isClosed) emit(state);
  }

  void updateSavedCountLocally({required bool increment}) {
    if (_userProfile != null) {
      final currentCount = _userProfile!.countPostSave ?? 0;

      _userProfile = _userProfile!.copyWithCounts(
        countPostSave: increment
            ? currentCount + 1
            : (currentCount > 0 ? currentCount - 1 : 0),
      );

      print("Updated countPostSave locally: ${_userProfile!.countPostSave}");

      _emitSafely(GetProfileLoaded(_userProfile!));
    }
  }

  void updatePostAndSoldCounts({int? countPosts, int? countSold}) {
    if (_userProfile != null) {
      _userProfile = _userProfile!.copyWithCounts(
        countPosts: countPosts ?? _userProfile!.countPosts,
        countPostSold: countSold ?? _userProfile!.countPostSold,
      );
      print("updatePostAndSoldCounts ......... $countPosts");
      print("updatePostAndSoldCounts ......... $countSold");

      _emitSafely(GetProfileLoaded(_userProfile!));
    }
  }

  void updateFollowCounts({int? followerCount, int? followingCount}) {
    if (_userProfile != null) {
      _userProfile = _userProfile!.copyWithCounts(
        followerCount: followerCount ?? _userProfile!.followerCount,
        followedCount: followingCount ?? _userProfile!.followedCount,
      );
      _emitSafely(GetProfileLoaded(_userProfile!));
    }
  }

  void updateTodayCount({int? countToday}) {
    if (_userProfile != null) {
      _userProfile = _userProfile!.copyWithCounts(
        countPostToday: countToday ?? _userProfile!.countPostToday,
      );

      print(
        "🔔 [GetProfileCubit] Emitting new state with countPostToday: ${_userProfile?.countPostToday}",
      );
      _emitSafely(GetProfileLoaded(_userProfile!));
    }
  }

  Future<void> getProfile(String userId) async {
    const cacheKey = 'user_profile';

    // ── Step 1: Load from cache instantly ──────────────────────
    final cached = await AppCacheService.getJson(cacheKey);

    if (cached != null) {
      try {
        final profile = UserProfile.fromJson(cached as Map<String, dynamic>);
        _userProfile = profile;
        _emitSafely(GetProfileLoaded(profile));
        print('✅ [Profile] Loaded from cache instantly');
      } catch (e) {
        print('⚠️ [Profile] Cache parse error: $e');
        _emitSafely(GetProfileLoading());
      }
    } else {
      _emitSafely(GetProfileLoading());
    }

    // ── Step 2: Refresh from API in background ──────────────────
    try {
      final dio = Dio();
      final response = await dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.getProfile}/$userId',
        queryParameters: {"VisitorId": uId},
      );

      if (response.statusCode == 200) {
        // ✅ Save using AppCacheService
        await AppCacheService.saveJson(cacheKey, response.data);

        final userProfile = UserProfile.fromJson(response.data);
        _userProfile = userProfile;
        _saveGlobalData(userProfile);
        _emitSafely(GetProfileLoaded(_userProfile!));
        print('✅ [Profile] API refreshed');
      }
    } catch (e) {
      print('⚠️ [Profile] API error: $e');
      if (_userProfile == null) {
        _emitSafely(GetProfileError(e.toString()));
      }
    }
  }

  void _saveGlobalData(UserProfile userProfile) {
    GlobalCacheHelper.SaveData(key: 'imageLogo', value: userProfile.imageLogo);
    GlobalCacheHelper.SaveData(
      key: 'gmailAccount',
      value: userProfile.gmailAccount,
    );
    GlobalCacheHelper.SaveData(
      key: 'profileType',
      value: userProfile.usersType,
    );
    profileType = GlobalCacheHelper.getData('profileType');
    if (userProfile.emailConfirmed != null) {
      GlobalCacheHelper.SaveData(
        key: 'emailConfirmed',
        value: userProfile.emailConfirmed,
      );
      emailConfirmed = GlobalCacheHelper.getData('emailConfirmed');
    }
    GlobalCacheHelper.SaveData(
      key: 'motorGate',
      value: userProfile.motorGate?.join(',') ?? '',
    );
    GlobalCacheHelper.SaveData(
      key: 'profileBusinessCity',
      value: userProfile.businessCity,
    );
    profileBusinessCity = GlobalCacheHelper.getData('profileBusinessCity');
    GlobalCacheHelper.SaveData(
      key: 'profileBusinessZone',
      value: userProfile.businessZone,
    );
    profileBusinessZone = GlobalCacheHelper.getData('profileBusinessZone');
    GlobalCacheHelper.SaveData(
      key: 'profileBusinessGate',
      value: userProfile.businessGate,
    );
    profileBusinessGate = GlobalCacheHelper.getData('profileBusinessGate');
    GlobalCacheHelper.SaveData(
      key: 'profileBusinessActivity1',
      value: userProfile.businessActivity,
    );
    profileBusinessActivity1 = GlobalCacheHelper.getData(
      'profileBusinessActivity1',
    );
    GlobalCacheHelper.SaveData(
      key: 'profileBusinessActivity2',
      value: userProfile.otherBusinessActivity,
    );
    profileBusinessActivity2 = GlobalCacheHelper.getData(
      'profileBusinessActivity2',
    );
    GlobalCacheHelper.SaveData(
      key: 'whatsApp',
      value: userProfile.whatsAppNumber,
    );
    GlobalCacheHelper.SaveData(key: 'phone', value: userProfile.phoneNumber);
    phone = userProfile.phoneNumber;
    whatsApp = userProfile.whatsAppNumber;
    IsVerified = userProfile.isVerified;
  }

  static Future<void> clearCache() async {
    await AppCacheService.clear('user_profile');
  }
}

UserModel? userModel;
