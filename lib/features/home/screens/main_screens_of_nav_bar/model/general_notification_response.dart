import 'package:cloud_firestore/cloud_firestore.dart';

import 'Notification_model.dart';

/// Pagination info returned by GetGeneralNotifications API.
class NotificationPagination {
  final int currentPage;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasMore;

  NotificationPagination({
    required this.currentPage,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasMore,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      currentPage: json['currentPage'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      hasMore: json['hasMore'] as bool? ?? false,
    );
  }
}

/// Response of GET Notification/GetGeneralNotifications.
class GetGeneralNotificationsResponse {
  final List<NotificationModel> notifications;
  final NotificationPagination pagination;

  GetGeneralNotificationsResponse({
    required this.notifications,
    required this.pagination,
  });

  factory GetGeneralNotificationsResponse.fromJson(Map<String, dynamic> json) {
    final list = json['notifications'] as List<dynamic>? ?? [];
    final notifications = list
        .map((e) => NotificationModel.fromApiMap(e as Map<String, dynamic>))
        .toList();
    // final GetGeneralNotificationsReeesponse = list
    //     .map((e) => print(
    //         '🔵 isRead ${list.indexOf(e)} fromApiMap -> e = ${e['isRead']}'))
    //     .toList();
    final paginationJson = json['pagination'] as Map<String, dynamic>? ?? {};
    final pagination = NotificationPagination.fromJson(paginationJson);
    return GetGeneralNotificationsResponse(
      notifications: notifications,
      pagination: pagination,
    );
  }
}
