import 'package:bloc/bloc.dart';
import 'package:damarota_new/core/networking/api_constants.dart';
import 'package:dio/dio.dart';

import '../../../core/app_cache_service.dart';
import '../../myfollowing/model/my_connection_user.dart';
import 'all_subscriber_state.dart';
import '../model/community_model.dart';

class SubscriberFollowerCubit extends Cubit<SubscriberState> {
  List<Subscriber> _subscribers = [];
  List<Follower> _followers = [];
  List<MyConnectionUser> _myFollowing = [];
  List<MyConnectionUser> get myFollowing => _myFollowing;

  int _totalSubscribers = 0;
  int _totalFollowers = 0;
  int get totalSubscribers => _totalSubscribers;
  int get totalFollowers => _totalFollowers;

  bool isFollowersLoading = false;
  bool isSubscribersLoading = false;

  SubscriberFollowerCubit() : super(SubscriberInitial());

  final Dio _dio = Dio();
  List<Subscriber> get subscribers => _subscribers;
  List<Follower> get followers => _followers;

  // ── Cache keys ──────────────────────────────────────────────
  static String _followersKey(String userId) => 'followers_$userId';
  static String _subscribersKey(String userId) => 'subscribers_$userId';
  static String _myFollowingKey(String userId) => 'my_following_$userId';
  static String _myFollowersKey(String userId) => 'my_followers_$userId';

  void _handleError(dynamic e) {
    if (e is DioException) {
      if (e.response?.statusCode == 400) {
        emit(SubscriberError("Please log in to continue"));
      } else {
        emit(SubscriberError("An error occurred: ${e.message}"));
      }
    } else {
      emit(SubscriberError("An error occurred: $e"));
    }
  }

  // ── getAllFollowers — Stale-While-Revalidate (Community screen) ─
  Future<void> getAllFollowers(
    String userId, {
    int pageSize = 20,
    bool append = false,
  }) async {
    final cacheKey = _followersKey(userId);
    isFollowersLoading = true;

    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        _followers = list
            .map((e) => Follower.fromJson(e as Map<String, dynamic>))
            .toList();
        _totalFollowers = _followers.length;
        emit(FollowerLoaded(_followers));
        hadCache = true;
        print('✅ [Followers] Loaded ${_followers.length} from cache instantly');
      } catch (e) {
        print('⚠️ [Followers] Cache parse error: $e');
      }
    } else {
      emit(FollowerLoading());
    }

    try {
      List<Follower> allFollowers = [];
      String? lastId;
      bool hasMore = true;
      int pageCount = 0;

      while (hasMore && pageCount < 100) {
        final queryParameters = <String, dynamic>{
          'UserId': userId,
          'pageSize': pageSize,
        };
        if (lastId != null) {
          queryParameters['lastId'] = lastId;
        }

        final response = await _dio.get(
          "${ApiConstants.apiBaseUrl}Search/GetAllFollower",
          queryParameters: queryParameters,
        );

        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['result'] ?? [];
          final pagination =
              response.data['pagination'] as Map<String, dynamic>?;

          final parsed = data.map((e) => Follower.fromJson(e)).toList();
          allFollowers.addAll(parsed);

          hasMore = pagination?['hasMore'] ?? false;
          lastId = pagination?['lastId']?.toString();
          pageCount++;

          print(
            '✅ [Followers] Fetched ${parsed.length} (total: ${allFollowers.length}, hasMore: $hasMore)',
          );

          if (parsed.isEmpty) break;
        } else if (response.statusCode == 400) {
          if (!hadCache) emit(FollowerError("Please log in to continue"));
          return;
        } else {
          if (!hadCache) emit(FollowerError("Failed to fetch followers."));
          return;
        }
      }

      _followers = allFollowers;
      _totalFollowers = allFollowers.length;

      await AppCacheService.saveJson(
        cacheKey,
        allFollowers
            .map(
              (f) => {
                'id': f.id,
                'firstName': f.firstName,
                'lastName': f.lastName,
                'userName': f.userName,
                'imageLogo': f.imageLogo,
                'follows': f.follows,
                'isVerifiedSeller': f.isVerifiedSeller,
                'subscriptionTier': f.subscriptionTier,
                'emailConfirmed': f.emailConfirmed,
              },
            )
            .toList(),
      );

      emit(FollowerLoaded(_followers));
      print('✅ [Followers] API refreshed: ${_followers.length}');
    } catch (e) {
      print('⚠️ [Followers] API error: $e');
      if (!hadCache) _handleError(e);
    } finally {
      isFollowersLoading = false;
    }
  }

  // ── getAllSubscribers — Stale-While-Revalidate (Community screen) ─
  Future<void> getAllSubscribers(
    String userId, {
    int pageSize = 20,
    bool append = false,
  }) async {
    final cacheKey = _subscribersKey(userId);
    isSubscribersLoading = true;

    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        _subscribers = list
            .map((e) => Subscriber.fromJson(e as Map<String, dynamic>))
            .toList();
        _totalSubscribers = _subscribers.length;
        emit(SubscriberLoaded(_subscribers));
        hadCache = true;
        print(
          '✅ [Subscribers] Loaded ${_subscribers.length} from cache instantly',
        );
      } catch (e) {
        print('⚠️ [Subscribers] Cache parse error: $e');
      }
    } else {
      emit(SubscriberLoading());
    }

    try {
      List<Subscriber> allSubscribers = [];
      String? lastId;
      bool hasMore = true;
      int pageCount = 0;

      while (hasMore && pageCount < 100) {
        final queryParameters = <String, dynamic>{
          'UserId': userId,
          'pageSize': pageSize,
        };
        if (lastId != null) {
          queryParameters['lastId'] = lastId;
        }

        final response = await _dio.get(
          "${ApiConstants.apiBaseUrl}Search/GetAllSubscriber",
          queryParameters: queryParameters,
        );

        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['result'] ?? [];
          final pagination =
              response.data['pagination'] as Map<String, dynamic>?;

          final parsed = data.map((e) => Subscriber.fromJson(e)).toList();
          allSubscribers.addAll(parsed);

          hasMore = pagination?['hasMore'] ?? false;
          lastId = pagination?['lastId']?.toString();
          pageCount++;

          if (parsed.isEmpty) break;
        } else if (response.statusCode == 400) {
          if (!hadCache) emit(SubscriberError("Please log in to continue"));
          return;
        } else {
          if (!hadCache) emit(SubscriberError("Failed to fetch subscribers."));
          return;
        }
      }

      _subscribers = allSubscribers;
      _totalSubscribers = allSubscribers.length;

      await AppCacheService.saveJson(
        cacheKey,
        allSubscribers
            .map(
              (s) => {
                'id': s.id,
                'firstName': s.firstName,
                'lastName': s.lastName,
                'userName': s.userName,
                'imageLogo': s.imageLogo,
                'follows': s.follows,
                'isVerifiedSeller': s.isVerifiedSeller,
                'subscriptionTier': s.subscriptionTier,
                'emailConfirmed': s.emailConfirmed,
              },
            )
            .toList(),
      );

      emit(SubscriberLoaded(_subscribers));
      print('✅ [Subscribers] API refreshed: ${_subscribers.length}');
    } catch (e) {
      print('⚠️ [Subscribers] API error: $e');
      if (!hadCache) _handleError(e);
    } finally {
      isSubscribersLoading = false;
    }
  }

  // ── getMyFollowing — with SWR cache (myfollowing/myFriends screens) ─
  Future<void> getMyFollowing(String userId) async {
    final cacheKey = _myFollowingKey(userId);
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        _myFollowing = list
            .map((e) => MyConnectionUser.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(MyFollowingLoaded(_myFollowing));
        hadCache = true;
        print('✅ [MyFollowing] Loaded ${_myFollowing.length} from cache');
      } catch (e) {
        print('⚠️ [MyFollowing] Cache parse error: $e');
      }
    } else {
      emit(MyFollowingLoading());
    }

    try {
      final response = await _dio.get(
        "${ApiConstants.apiBaseUrl}Follower/GetMyFollowing?userid=$userId",
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['result'];
        _myFollowing = data.map((e) => MyConnectionUser.fromJson(e)).toList();

        await AppCacheService.saveJson(
          cacheKey,
          _myFollowing.map((f) => f.toJson()).toList(),
        );

        emit(MyFollowingLoaded(_myFollowing));
        print('✅ [MyFollowing] API refreshed: ${_myFollowing.length}');
      } else if (response.statusCode == 400) {
        if (!hadCache) emit(MyFollowingError("Please log in to continue"));
      } else {
        if (!hadCache) emit(MyFollowingError("Failed to fetch my following."));
      }
    } catch (e) {
      print('⚠️ [MyFollowing] API error: $e');
      if (!hadCache) {
        if (e is DioException && e.response?.statusCode == 400) {
          emit(MyFollowingError("Please log in to continue"));
        } else {
          emit(MyFollowingError("An error occurred: $e"));
        }
      }
    }
  }

  // ── getMyFollowers — with SWR cache (myFollowrs_screen) ─────
  Future<void> getMyFollowers(String userId) async {
    final cacheKey = _myFollowersKey(userId);
    final cached = await AppCacheService.getJson(cacheKey);
    bool hadCache = false;

    if (cached != null) {
      try {
        final list = cached as List<dynamic>;
        final myFollowers = list
            .map((e) => MyConnectionUser.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(MyFollowerLoaded(myFollowers));
        hadCache = true;
        print('✅ [MyFollowers] Loaded ${myFollowers.length} from cache');
      } catch (e) {
        print('⚠️ [MyFollowers] Cache parse error: $e');
      }
    } else {
      emit(MyFollowerLoading());
    }

    try {
      final response = await _dio.get(
        "${ApiConstants.apiBaseUrl}Follower/GetMyFollowers?userid=$userId",
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['result'];
        final myFollowers = data
            .map((e) => MyConnectionUser.fromJson(e))
            .toList();

        await AppCacheService.saveJson(
          cacheKey,
          myFollowers.map((f) => f.toJson()).toList(),
        );

        emit(MyFollowerLoaded(myFollowers));
        print('✅ [MyFollowers] API refreshed: ${myFollowers.length}');
      } else if (response.statusCode == 400) {
        if (!hadCache) emit(MyFollowerError("Please log in to continue"));
      } else {
        if (!hadCache) emit(MyFollowerError("Failed to fetch my followers."));
      }
    } catch (e) {
      print('⚠️ [MyFollowers] API error: $e');
      if (!hadCache) {
        if (e is DioException && e.response?.statusCode == 400) {
          emit(MyFollowerError("Please log in to continue"));
        } else {
          emit(MyFollowerError("An error occurred: $e"));
        }
      }
    }
  }

  // ── loadFollowersAndFollowing — with SWR cache (myFollowrs_screen) ─
  Future<void> loadFollowersAndFollowing(String userId) async {
    final followersCacheKey = _myFollowersKey(userId);
    final followingCacheKey = _myFollowingKey(userId);

    final cachedFollowers = await AppCacheService.getJson(followersCacheKey);
    final cachedFollowing = await AppCacheService.getJson(followingCacheKey);
    bool hadCache = false;

    if (cachedFollowers != null && cachedFollowing != null) {
      try {
        final followersList = (cachedFollowers as List<dynamic>)
            .map((e) => MyConnectionUser.fromJson(e as Map<String, dynamic>))
            .toList();
        final followingList = (cachedFollowing as List<dynamic>)
            .map((e) => MyConnectionUser.fromJson(e as Map<String, dynamic>))
            .toList();
        emit(MyFollowersAndFollowingLoaded(followersList, followingList));
        hadCache = true;
        print('✅ [FollowersAndFollowing] Loaded from cache');
      } catch (e) {
        print('⚠️ [FollowersAndFollowing] Cache parse error: $e');
      }
    } else {
      emit(MyFollowerLoading());
    }

    try {
      final followersResponse = await _dio.get(
        "${ApiConstants.apiBaseUrl}Follower/GetMyFollowers?userid=$userId",
      );
      final followingResponse = await _dio.get(
        "${ApiConstants.apiBaseUrl}Follower/GetMyFollowing?userid=$userId",
      );

      if (followersResponse.statusCode == 200 &&
          followingResponse.statusCode == 200) {
        final followersList =
            (followersResponse.data['result'] as List<dynamic>)
                .map((e) => MyConnectionUser.fromJson(e))
                .toList();
        final followingList =
            (followingResponse.data['result'] as List<dynamic>)
                .map((e) => MyConnectionUser.fromJson(e))
                .toList();

        await AppCacheService.saveJson(
          followersCacheKey,
          followersList.map((f) => f.toJson()).toList(),
        );
        await AppCacheService.saveJson(
          followingCacheKey,
          followingList.map((f) => f.toJson()).toList(),
        );

        emit(MyFollowersAndFollowingLoaded(followersList, followingList));
        print('✅ [FollowersAndFollowing] API refreshed');
      } else {
        if (!hadCache)
          emit(MyFollowerError("Failed to load followers or following"));
      }
    } catch (e) {
      print('⚠️ [FollowersAndFollowing] API error: $e');
      if (!hadCache)
        emit(MyFollowerError("Error loading followers and following: $e"));
    }
  }

  static Future<void> clearCache(String userId) async {
    await AppCacheService.clear(_followersKey(userId));
    await AppCacheService.clear(_subscribersKey(userId));
    await AppCacheService.clear(_myFollowingKey(userId));
    await AppCacheService.clear(_myFollowersKey(userId));
    print('✅ [Community] Cache cleared for user $userId');
  }
}
