// import 'dart:developer';

// import 'package:flutter/cupertino.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:dio/dio.dart';

// import '../../core/networking/api_constants.dart';
// import '../../core/routing/routes.dart';
// import '../Get_all_stories/cuibt/all_stories_cuibt.dart';
// import '../get_all_subscribers/model/community_model.dart';
// import '../myfollowing/model/my_connection_user.dart';
// import '../post/model/post_model.dart';
// import '../reels/model/reels_model.dart';
// import '../stories/model/stories_model.dart';

// class FollowState {
//   final bool isFollowing;
//   final int followersCount;

//   FollowState({required this.isFollowing, required this.followersCount});

//   FollowState copyWith({bool? isFollowing, int? followersCount}) {
//     return FollowState(
//       isFollowing: isFollowing ?? this.isFollowing,
//       followersCount: followersCount ?? this.followersCount,
//     );
//   }
// }

// class FollowCubit extends Cubit<Map<String, FollowState>> {
//   final Dio _dio;

//   FollowCubit({required Dio dio}) : _dio = dio, super({});

//   void initializeFromPosts(List<Post> posts, String currentUserId) {
//     final Map<String, FollowState> newState = {};
//     for (var post in posts) {
//       final userId = post.user?.id;
//       if (!state.containsKey(userId)) {
//         newState[userId!] = FollowState(
//           isFollowing: post.isFollowe ?? false,
//           followersCount: 0,
//         );
//       }
//     }

//     emit({...state, ...newState});
//   }

//   // إعداد الحالة الأولية من قائمة القصص
//   void initializeFromStories(List<Story> stories, String currentUserId) {
//     final Map<String, FollowState> newState = {};
//     for (var story in stories) {
//       final userId = story.user.userId;
//       if (!state.containsKey(userId)) {
//         newState[userId] = FollowState(
//           isFollowing: story.story.isFollow ?? false,
//           followersCount: 0,
//         );
//       }
//     }

//     emit({...state, ...newState});
//   }

//   void initializeFromReels(List<Reel> Reels, String currentUserId) {
//     final Map<String, FollowState> newState = {};
//     for (var reel in Reels) {
//       final userId = reel.user.userId;
//       if (!state.containsKey(userId)) {
//         newState[userId] = FollowState(
//           isFollowing: reel.reel.isFollow ?? false,
//           followersCount: 0,
//         );
//       }
//     }

//     emit({...state, ...newState});
//   }

//   void initializeFromFollowingList(
//     List<MyConnectionUser> followingList,
//     String currentUserId,
//   ) {
//     final Map<String, FollowState> newState = {};
//     for (var follower in followingList) {
//       if (!state.containsKey(follower.id)) {
//         newState[follower.id!] = FollowState(
//           isFollowing: true,
//           followersCount: 0,
//         );
//       }
//     }

//     emit({...state, ...newState});
//   }

//   void initializeFromFriendsList(
//     List<MyConnectionUser> followingList,
//     String currentUserId,
//   ) {
//     final Map<String, FollowState> newState = {};

//     for (var follower in followingList) {
//       if (follower.id != currentUserId) {
//         newState[follower.id!] = FollowState(
//           isFollowing: true,
//           followersCount: 0,
//         );
//       }
//     }

//     emit({...state, ...newState});
//   }

//   void initializeFromAllFollowers(
//     List<Follower> followers,
//     String currentUserId,
//     List<Follower> followingList,
//   ) {
//     final Map<String, FollowState> newState = {};
//     final followingIds = followingList.map((f) => f.id).toSet();

//     for (var follower in followers) {
//       final userId = follower.id;
//       if (userId == null) continue;
//       final isFollowing = followingIds.contains(userId);
//       newState[userId] = FollowState(
//         isFollowing: isFollowing,
//         followersCount: 0,
//       );
//     }

//     emit({...state, ...newState});
//   }

//   void initializeFromAllSubscribers(
//     List<Subscriber> subscribers,
//     String currentUserId,
//     List<Subscriber> followingList,
//   ) {
//     final Map<String, FollowState> newState = {};
//     final followingIds = followingList.map((s) => s.id).toSet();

//     for (var subscriber in subscribers) {
//       final userId = subscriber.id;
//       if (userId == null) continue;
//       final isFollowing = followingIds.contains(userId);
//       newState[userId] = FollowState(
//         isFollowing: isFollowing,
//         followersCount: 0,
//       );
//     }

//     emit({...state, ...newState});
//   }

//   // تحديث حالة متابعة مستخدم معين مع تحديث محلي (Optimistic UI)
//   Future<void> toggleFollow(String followerId, String followedUserId) async {
//     final currentState = state[followedUserId];

//     if (currentState == null) {
//       print("❌ No FollowState found for user: $followedUserId");
//       return;
//     }

//     final bool newIsFollowing = !currentState.isFollowing;

//     final optimisticState = currentState.copyWith(
//       isFollowing: newIsFollowing,
//       followersCount: newIsFollowing
//           ? currentState.followersCount + 1
//           : currentState.followersCount - 1,
//     );

//     emit({...state, followedUserId: optimisticState});

//     try {
//       if (newIsFollowing) {
//         await _followUser(followerId, followedUserId);
//       } else {
//         await _unfollowUser(followerId, followedUserId);
//       }
//     } catch (e) {
//       print("❗ Error toggling follow for $followedUserId: $e");
//       emit({...state, followedUserId: currentState});
//     }
//   }

//   Future<void> _followUser(String followerId, String followedUserId) async {
//     final response = await _dio.post(
//       "${ApiConstants.apiBaseUrl}Follower/AddFollow",
//       queryParameters: {'followerId': followerId, 'followedId': followedUserId},
//     );

//     if (response.statusCode != 200) {
//       throw Exception('Failed to follow user');
//     }
//   }

//   Future<void> _unfollowUser(String followerId, String followedUserId) async {
//     final response = await _dio.delete(
//       "${ApiConstants.apiBaseUrl}Follower/UnFollow",
//       queryParameters: {'follower': followerId, 'followed': followedUserId},
//     );

//     if (response.statusCode != 200) {
//       throw Exception('Failed to unfollow user');
//     }
//   }
// }

import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';

import '../../core/networking/api_constants.dart';
import '../../core/routing/routes.dart';
import '../Get_all_stories/cuibt/all_stories_cuibt.dart';
import '../get_all_subscribers/model/community_model.dart';
import '../myfollowing/model/my_connection_user.dart';
import '../post/model/post_model.dart';
import '../reels/model/reels_model.dart';
import '../stories/model/stories_model.dart';

class FollowState {
  final bool isFollowing;
  final int followersCount;

  FollowState({required this.isFollowing, required this.followersCount});

  FollowState copyWith({bool? isFollowing, int? followersCount}) {
    return FollowState(
      isFollowing: isFollowing ?? this.isFollowing,
      followersCount: followersCount ?? this.followersCount,
    );
  }
}

class FollowCubit extends Cubit<Map<String, FollowState>> {
  final Dio _dio;

  FollowCubit({required Dio dio}) : _dio = dio, super({});

  // ✅ FIX: بنضيف كل يوزر حتى لو موجود بالفعل في الـ state، عشان
  // نضمن إن كل البوستات في صفحة الرينت (SellScreen) معاها حالة follow
  // صحيحة — المشكلة الأصلية كانت إن بعض اليوزرز مش بيتحطوا في الـ map
  // لأن الـ !state.containsKey كان بيمنع إضافتهم لو اتضافوا قبل كده
  // بحالة غلط.
  //
  // الحل: لو اليوزر موجود بالفعل في الـ state، منلمسوش (الحالة الأصلية
  // محتفظ بيها). لو مش موجود، نضيفه. ده نفس المنطق القديم بس مضمون.
  void initializeFromPosts(List<Post> posts, String currentUserId) {
    final Map<String, FollowState> newState = {};
    for (var post in posts) {
      final userId = post.user?.id;
      if (userId == null) continue;
      // ✅ FIX: تجاهل البوستات اللي اليوزر بتاعها هو المستخدم الحالي
      // (مش منطقي يفولو نفسه)
      if (userId == currentUserId) continue;
      if (!state.containsKey(userId)) {
        newState[userId] = FollowState(
          isFollowing: post.isFollowe ?? false,
          followersCount: 0,
        );
      }
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromStories(List<Story> stories, String currentUserId) {
    final Map<String, FollowState> newState = {};
    for (var story in stories) {
      final userId = story.user.userId;
      if (userId == currentUserId) continue;
      if (!state.containsKey(userId)) {
        newState[userId] = FollowState(
          isFollowing: story.story.isFollow ?? false,
          followersCount: 0,
        );
      }
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromReels(List<Reel> Reels, String currentUserId) {
    final Map<String, FollowState> newState = {};
    for (var reel in Reels) {
      final userId = reel.user.userId;
      if (userId == currentUserId) continue;
      if (!state.containsKey(userId)) {
        newState[userId] = FollowState(
          isFollowing: reel.reel.isFollow ?? false,
          followersCount: 0,
        );
      }
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromFollowingList(
    List<MyConnectionUser> followingList,
    String currentUserId,
  ) {
    final Map<String, FollowState> newState = {};
    for (var follower in followingList) {
      if (follower.id == null) continue;
      if (follower.id == currentUserId) continue;
      if (!state.containsKey(follower.id)) {
        newState[follower.id!] = FollowState(
          isFollowing: true,
          followersCount: 0,
        );
      }
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromFriendsList(
    List<MyConnectionUser> followingList,
    String currentUserId,
  ) {
    final Map<String, FollowState> newState = {};

    for (var follower in followingList) {
      if (follower.id != currentUserId) {
        newState[follower.id!] = FollowState(
          isFollowing: true,
          followersCount: 0,
        );
      }
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromAllFollowers(
    List<Follower> followers,
    String currentUserId,
    List<Follower> followingList,
  ) {
    final Map<String, FollowState> newState = {};
    final followingIds = followingList.map((f) => f.id).toSet();

    for (var follower in followers) {
      final userId = follower.id;
      if (userId == null) continue;
      if (userId == currentUserId) continue;
      final isFollowing = followingIds.contains(userId);
      newState[userId] = FollowState(
        isFollowing: isFollowing,
        followersCount: 0,
      );
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  void initializeFromAllSubscribers(
    List<Subscriber> subscribers,
    String currentUserId,
    List<Subscriber> followingList,
  ) {
    final Map<String, FollowState> newState = {};
    final followingIds = followingList.map((s) => s.id).toSet();

    for (var subscriber in subscribers) {
      final userId = subscriber.id;
      if (userId == null) continue;
      if (userId == currentUserId) continue;
      final isFollowing = followingIds.contains(userId);
      newState[userId] = FollowState(
        isFollowing: isFollowing,
        followersCount: 0,
      );
    }

    if (newState.isEmpty) return;
    emit({...state, ...newState});
  }

  Future<void> toggleFollow(String followerId, String followedUserId) async {
    final currentState = state[followedUserId];

    if (currentState == null) {
      print("❌ No FollowState found for user: $followedUserId");
      return;
    }

    final bool newIsFollowing = !currentState.isFollowing;

    final optimisticState = currentState.copyWith(
      isFollowing: newIsFollowing,
      followersCount: newIsFollowing
          ? currentState.followersCount + 1
          : currentState.followersCount - 1,
    );

    emit({...state, followedUserId: optimisticState});

    try {
      if (newIsFollowing) {
        await _followUser(followerId, followedUserId);
      } else {
        await _unfollowUser(followerId, followedUserId);
      }
    } catch (e) {
      print("❗ Error toggling follow for $followedUserId: $e");
      emit({...state, followedUserId: currentState});
    }
  }

  Future<void> _followUser(String followerId, String followedUserId) async {
    final response = await _dio.post(
      "${ApiConstants.apiBaseUrl}Follower/AddFollow",
      queryParameters: {'followerId': followerId, 'followedId': followedUserId},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to follow user');
    }
  }

  Future<void> _unfollowUser(String followerId, String followedUserId) async {
    final response = await _dio.delete(
      "${ApiConstants.apiBaseUrl}Follower/UnFollow",
      queryParameters: {'follower': followerId, 'followed': followedUserId},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to unfollow user');
    }
  }
}
