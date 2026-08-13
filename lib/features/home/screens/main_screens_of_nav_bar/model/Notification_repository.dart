import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../core/networking/api_service.dart';
import '../../../../../core/networking/api_constants.dart';
import '../../../../../core/shared_constants.dart';
import 'Notification_model.dart';
import 'general_notification_response.dart';

class NotificationRepository {
  final SharedPreferences? prefs;
  final ApiService? _apiService;

  NotificationRepository(this.prefs, [this._apiService]) {
    if (prefs == null) {
      throw ArgumentError('SharedPreferences cannot be null');
    }
  }

  static const String _userNotificationsKey = 'user_notifications';
  static const String _generalNotificationsKey = 'general_notifications';

  String _cacheKey(bool isProfile) =>
      isProfile ? _userNotificationsKey : _generalNotificationsKey;

  // ── Unread count ────────────────────────────────────────────────
  Future<int> getUnreadCount({bool isProfile = false}) async {
    if (prefs == null) return 0;
    final jsonString = prefs!.getString(_cacheKey(isProfile));
    if (jsonString == null) return 0;
    final List<dynamic> jsonList = jsonDecode(jsonString);
    final notifications = jsonList
        .map((e) => NotificationModel.fromMap(e))
        .toList();
    return notifications.where((n) => n.isRead == false).length;
  }

  // ── Local cache read ────────────────────────────────────────────
  Future<List<NotificationModel>> getNotifications({
    bool isProfile = false,
  }) async {
    if (prefs == null) return [];
    final jsonString = prefs!.getString(_cacheKey(isProfile));
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => NotificationModel.fromMap(e)).toList();
  }

  // ── Local cache write ───────────────────────────────────────────
  Future<void> saveNotifications(
    List<NotificationModel> notifications, {
    bool isProfile = false,
  }) async {
    if (prefs == null) return;
    final jsonList = notifications.map((e) => e.toMap()).toList();
    await prefs!.setString(_cacheKey(isProfile), jsonEncode(jsonList));
  }

  Future<void> addNotification(
    NotificationModel notification, {
    bool isProfile = false,
  }) async {
    final notifications = await getNotifications(isProfile: isProfile);
    notifications.insert(0, notification);
    await saveNotifications(notifications, isProfile: isProfile);
  }

  // ── Mark as read ────────────────────────────────────────────────
  Future<void> markAsRead(String notificationId) async {
    if (_apiService != null) {
      try {
        final dio = Dio();
        final userId = uId ?? '';
        final url =
            '${ApiConstants.baseUrl}/Notification/MarkAsRead/$notificationId?userId=$userId';
        await dio.put(url);
      } catch (e) {
        // ignore network errors — fall back to local update
      }
    }

    for (final isProfile in [true, false]) {
      final notifications = await getNotifications(isProfile: isProfile);
      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        notifications[index].isRead = true;
        await saveNotifications(notifications, isProfile: isProfile);
      }
    }
  }

  Future<void> markAllAsRead({bool isProfile = false}) async {
    final notifications = await getNotifications(isProfile: isProfile);
    for (var notification in notifications) {
      notification.isRead = true;
    }
    await saveNotifications(notifications, isProfile: isProfile);
  }

  // ── General notifications (public) — uses ApiService ───────────
  // ── General notifications (public) — direct Dio, matches swagger exactly
  Future<GetGeneralNotificationsResponse> getGeneralNotificationsFromApi({
    bool isProfile = false,
    int page = 1,
    int pageSize = 10,
  }) async {
    final userId = uId ?? '';
    if (userId.isEmpty) {
      print('⚠️ [NotifRepo] getGeneralNotificationsFromApi: uId is null/empty');
      return _emptyResponse(pageSize);
    }

    try {
      final dio = Dio();
      final url =
          '${ApiConstants.apiBaseUrl}${ApiConstants.getGeneralNotifications}';

      print(
        '🌐 [NotifRepo] GET $url | userId=$userId page=$page pageSize=$pageSize',
      );

      final response = await dio.get(
        url,
        queryParameters: {'userId': userId, 'page': page, 'pageSize': pageSize},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final result = GetGeneralNotificationsResponse.fromJson(data);
        print(
          '✅ [NotifRepo] getGeneralNotifications returned ${result.notifications.length} items',
        );
        return result;
      }

      print(
        '⚠️ [NotifRepo] getGeneralNotifications unexpected status: ${response.statusCode}',
      );
      return _emptyResponse(pageSize);
    } on DioException catch (e) {
      print('❌ [NotifRepo] getGeneralNotifications DioException: ${e.message}');
      return _emptyResponse(pageSize);
    } catch (e) {
      print('❌ [NotifRepo] getGeneralNotifications error: $e');
      return _emptyResponse(pageSize);
    }
  }

  // ── Member notifications (private) — calls GetUserNotifications
  //    directly via Dio so it always hits the correct endpoint.
  // ────────────────────────────────────────────────────────────────
  Future<GetGeneralNotificationsResponse> getUserNotificationsFromApi({
    int page = 1,
    int pageSize = 20,
  }) async {
    final userId = uId ?? '';
    if (userId.isEmpty) {
      print('⚠️ [NotifRepo] getUserNotificationsFromApi: uId is null/empty');
      return _emptyResponse(pageSize);
    }

    try {
      final dio = Dio();
      final url =
          '${ApiConstants.apiBaseUrl}${ApiConstants.getUserNotifications}';

      print(
        '🌐 [NotifRepo] GET $url | userId=$userId page=$page pageSize=$pageSize',
      );

      final response = await dio.get(
        url,
        queryParameters: {
          'userId': userId,
          'page': page,
          'pageSize': pageSize,
          'unreadOnly': false,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final result = GetGeneralNotificationsResponse.fromJson(data);
        print(
          '✅ [NotifRepo] getUserNotifications returned ${result.notifications.length} items',
        );
        return result;
      }

      print(
        '⚠️ [NotifRepo] getUserNotifications unexpected status: ${response.statusCode}',
      );
      return _emptyResponse(pageSize);
    } on DioException catch (e) {
      print('❌ [NotifRepo] getUserNotifications DioException: ${e.message}');
      return _emptyResponse(pageSize);
    } catch (e) {
      print('❌ [NotifRepo] getUserNotifications error: $e');
      return _emptyResponse(pageSize);
    }
  }

  // ── Helper ──────────────────────────────────────────────────────
  GetGeneralNotificationsResponse _emptyResponse(int pageSize) {
    return GetGeneralNotificationsResponse(
      notifications: [],
      pagination: NotificationPagination(
        currentPage: 1,
        pageSize: pageSize,
        totalCount: 0,
        totalPages: 0,
        hasMore: false,
      ),
    );
  }
}
