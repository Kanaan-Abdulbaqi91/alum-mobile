import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_item.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';

final notificationRepositoryProvider = Provider((ref) {
  return NotificationRepository(ref.watch(apiClientProvider));
});

class NotificationsPageResult {
  final List<NotificationItem> notifications;
  final int totalCount;
  final int totalPages;
  final int page;

  const NotificationsPageResult({
    required this.notifications,
    required this.totalCount,
    required this.totalPages,
    required this.page,
  });
}

class NotificationPollResult {
  final List<NotificationItem> newNotifications;
  final int unreadCount;

  const NotificationPollResult({
    required this.newNotifications,
    required this.unreadCount,
  });
}

class NotificationRepository {
  final Dio _dio;

  NotificationRepository(this._dio);

  Future<NotificationsPageResult> getNotificationsPage({
    int page = 1,
    int limit = 20,
    bool? unreadOnly,
    String? category,
    String? entityType,
  }) async {
    try {
      final response = await _dio.get('/notifications', queryParameters: {
        'page': page,
        'limit': limit,
        if (unreadOnly == true) 'unreadOnly': 'true',
        if (category != null && category.isNotEmpty && category != 'all') 'category': category,
        if (entityType != null && entityType.isNotEmpty) 'entityType': entityType,
      });
      final data = response.data as Map<String, dynamic>;
      final raw = (data['notifications'] as List?) ?? const [];
      final items = raw
          .whereType<Map>()
          .map((e) => NotificationItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return NotificationsPageResult(
        notifications: items,
        totalCount: (data['totalCount'] as num?)?.toInt() ?? items.length,
        totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
        page: (data['page'] as num?)?.toInt() ?? page,
      );
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<List<NotificationItem>> getNotifications({int page = 1, int limit = 50}) async {
    final result = await getNotificationsPage(page: page, limit: limit);
    return result.notifications;
  }

  Future<int> getUnreadCount() async {
    final response = await _dio.get('/notifications/unread-count');
    return (response.data['count'] as num?)?.toInt() ?? 0;
  }

  Future<NotificationPollResult> pollNotifications({DateTime? since}) async {
    final response = await _dio.get('/notifications/poll', queryParameters: {
      if (since != null) 'since': since.toUtc().toIso8601String(),
    });
    final data = response.data as Map<String, dynamic>;
    final raw = (data['newNotifications'] as List?) ?? const [];
    return NotificationPollResult(
      newNotifications: raw
          .whereType<Map>()
          .map((e) => NotificationItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> markAsRead(String id) async {
    try {
      await _dio.patch('/notifications/$id/read');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _dio.patch('/notifications/mark-all-read');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _dio.delete('/notifications/$id');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  Future<void> clearReadNotifications() async {
    try {
      await _dio.delete('/notifications');
    } on DioException catch (e) {
      throw AppApiException.fromDio(e);
    }
  }

  /// Compatibility wrapper for existing callers.
  Future<Map<String, dynamic>> fetchNotificationsFeed({
    String plantId = '04',
    int limit = 50,
    String category = 'all',
  }) async {
    final response = await _dio.get('/notifications', queryParameters: {
      'limit': limit,
      if (category != 'all') 'category': category,
    });
    return Map<String, dynamic>.from(response.data as Map);
  }
}
