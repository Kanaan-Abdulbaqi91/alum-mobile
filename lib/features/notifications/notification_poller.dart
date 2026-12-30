import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_provider.dart';
import '../../data/models/notification_item.dart';
import '../../data/repositories/notification_repository.dart';

/// Lightweight counter signal incremented whenever a `sales_order_updated`
/// notification arrives during polling so open Sales Order screens can refresh.
class SalesOrderUpdatedSignalNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final salesOrderUpdatedSignalProvider =
    NotifierProvider<SalesOrderUpdatedSignalNotifier, int>(
  SalesOrderUpdatedSignalNotifier.new,
);

class NotificationPollerState {
  final int unreadCount;
  final List<NotificationItem> latestBatch;
  final DateTime? lastPolledAt;

  const NotificationPollerState({
    this.unreadCount = 0,
    this.latestBatch = const [],
    this.lastPolledAt,
  });

  NotificationPollerState copyWith({
    int? unreadCount,
    List<NotificationItem>? latestBatch,
    DateTime? lastPolledAt,
  }) {
    return NotificationPollerState(
      unreadCount: unreadCount ?? this.unreadCount,
      latestBatch: latestBatch ?? this.latestBatch,
      lastPolledAt: lastPolledAt ?? this.lastPolledAt,
    );
  }
}

/// Global authenticated notification poller mirroring Web's `useNotificationPoller`.
/// Polls `GET /api/notifications/poll?since=...` every 45s while authenticated.
final notificationPollerProvider =
    NotifierProvider<NotificationPollerNotifier, NotificationPollerState>(
  NotificationPollerNotifier.new,
);

class NotificationPollerNotifier extends Notifier<NotificationPollerState> {
  Timer? _timer;

  @override
  NotificationPollerState build() {
    final isAuthenticated = ref.watch(authProvider.select((s) => s.isAuthenticated));

    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });

    _timer?.cancel();
    if (isAuthenticated) {
      Future.microtask(pollNow);
      _timer = Timer.periodic(const Duration(seconds: 45), (_) => pollNow());
    }

    return const NotificationPollerState();
  }

  Future<void> pollNow() async {
    if (!ref.read(authProvider).isAuthenticated) return;
    try {
      final repo = ref.read(notificationRepositoryProvider);
      final result = await repo.pollNotifications(since: state.lastPolledAt);
      state = state.copyWith(
        unreadCount: result.unreadCount,
        latestBatch: result.newNotifications,
        lastPolledAt: DateTime.now().toUtc(),
      );

      final hasSalesOrderUpdate = result.newNotifications.any(
        (n) => n.type.trim().toLowerCase() == 'sales_order_updated',
      );
      if (hasSalesOrderUpdate) {
        ref.read(salesOrderUpdatedSignalProvider.notifier).bump();
      }
    } catch (_) {
      // Non-fatal background poll error; will retry on next tick
    }
  }

  void setUnreadCount(int count) {
    state = state.copyWith(unreadCount: count < 0 ? 0 : count);
  }
}
