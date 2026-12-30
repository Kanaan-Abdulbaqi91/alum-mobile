import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/notification_repository.dart';
import '../../data/models/plant_notification_model.dart';

class NotificationsState {
  final List<PlantNotificationModel> notifications;
  final NotificationCategory selectedFilter;
  final String searchQuery;
  final bool isTelemetryLive;
  final DateTime lastSyncTime;
  final bool isSyncing;
  final bool isMarkingAllRead;
  final bool isAllMarkedRead;
  final String? toastMessage;
  final String? errorMessage;

  const NotificationsState({
    required this.notifications,
    this.selectedFilter = NotificationCategory.all,
    this.searchQuery = '',
    this.isTelemetryLive = true,
    required this.lastSyncTime,
    this.isSyncing = false,
    this.isMarkingAllRead = false,
    this.isAllMarkedRead = false,
    this.toastMessage,
    this.errorMessage,
  });

  List<PlantNotificationModel> get filteredNotifications {
    return notifications.where((item) {
      // Category filter
      if (selectedFilter != NotificationCategory.all && item.category != selectedFilter) {
        return false;
      }

      // Search query filter
      if (searchQuery.trim().isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return item.title.toLowerCase().contains(q) ||
          item.subTag.toLowerCase().contains(q) ||
          item.body.toLowerCase().contains(q) ||
          (item.metaKey != null && item.metaKey!.toLowerCase().contains(q)) ||
          (item.metaValue != null && item.metaValue!.toLowerCase().contains(q)) ||
          (item.statusTag != null && item.statusTag!.toLowerCase().contains(q));
    }).toList();
  }

  Map<String, List<PlantNotificationModel>> get groupedByDate {
    final map = <String, List<PlantNotificationModel>>{};
    for (final notif in filteredNotifications) {
      map.putIfAbsent(notif.dateGroup, () => []).add(notif);
    }
    return map;
  }

  int get unresolvedCount =>
      notifications.where((n) => !n.isRead).length;

  int get totalCount => notifications.length;

  int countFor(NotificationCategory cat) {
    if (cat == NotificationCategory.all) return notifications.length;
    return notifications.where((n) => n.category == cat).length;
  }

  NotificationsState copyWith({
    List<PlantNotificationModel>? notifications,
    NotificationCategory? selectedFilter,
    String? searchQuery,
    bool? isTelemetryLive,
    DateTime? lastSyncTime,
    bool? isSyncing,
    bool? isMarkingAllRead,
    bool? isAllMarkedRead,
    String? toastMessage,
    bool clearToast = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      isTelemetryLive: isTelemetryLive ?? this.isTelemetryLive,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      isSyncing: isSyncing ?? this.isSyncing,
      isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
      isAllMarkedRead: isAllMarkedRead ?? this.isAllMarkedRead,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, NotificationsState>(() {
  return NotificationsNotifier();
});

class NotificationsNotifier extends Notifier<NotificationsState> {
  NotificationRepository get _repository => ref.read(notificationRepositoryProvider);
  Timer? _pollingTimer;
  Timer? _toastTimer;

  @override
  NotificationsState build() {
    _initPeriodicHeartbeat();
    _fetchFeedFromBackend();

    ref.onDispose(() {
      _pollingTimer?.cancel();
      _toastTimer?.cancel();
    });

    return NotificationsState(
      notifications: _buildInitialStitchNotifications(),
      lastSyncTime: DateTime.now().subtract(const Duration(seconds: 4)),
    );
  }

  void _initPeriodicHeartbeat() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      state = state.copyWith(
        isTelemetryLive: true,
        lastSyncTime: DateTime.now(),
      );
    });
  }

  Future<void> _fetchFeedFromBackend() async {
    try {
      final res = await _repository.fetchNotificationsFeed(plantId: '04');
      if (res['notifications'] is List && (res['notifications'] as List).isNotEmpty) {
        final list = (res['notifications'] as List)
            .map((item) => PlantNotificationModel.fromJson(item as Map<String, dynamic>))
            .toList();
        state = state.copyWith(
          notifications: list,
          lastSyncTime: DateTime.now(),
        );
      }
    } catch (_) {
      // Gracefully maintain the local Stitch dataset if offline or local dev
    }
  }

  void selectFilter(NotificationCategory filter) {
    HapticFeedback.selectionClick();
    state = state.copyWith(selectedFilter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> markAllRead() async {
    HapticFeedback.mediumImpact();

    // Optimistic UI update: instantly dim all cards, update badge to 0, switch CTA to Completed
    final previousList = state.notifications;
    final updatedList = state.notifications.map((n) => n.copyWith(isRead: true)).toList();

    state = state.copyWith(
      notifications: updatedList,
      isMarkingAllRead: true,
      isAllMarkedRead: true,
      toastMessage: 'All 4 operational notifications marked as read',
    );

    _scheduleToastDismiss();

    try {
      await _repository.markAllAsRead();
      state = state.copyWith(isMarkingAllRead: false);
    } catch (e) {
      // Revert if mutation fails
      state = state.copyWith(
        notifications: previousList,
        isMarkingAllRead: false,
        isAllMarkedRead: false,
        errorMessage: 'Failed to sync read status with PostgreSQL cluster',
      );
    }
  }

  Future<void> markSingleRead(String id) async {
    final updated = state.notifications.map((n) {
      if (n.id == id) return n.copyWith(isRead: true);
      return n;
    }).toList();

    state = state.copyWith(notifications: updated);

    try {
      await _repository.markAsRead(id);
    } catch (_) {}
  }

  Future<void> syncFeed() async {
    state = state.copyWith(isSyncing: true);
    HapticFeedback.lightImpact();

    try {
      await _fetchFeedFromBackend();
      await Future.delayed(const Duration(milliseconds: 500));
      state = state.copyWith(
        isSyncing: false,
        lastSyncTime: DateTime.now(),
        toastMessage: 'Telemetry synchronized with Plant 04 Riyadh',
      );
      _scheduleToastDismiss();
    } catch (_) {
      state = state.copyWith(
        isSyncing: false,
        lastSyncTime: DateTime.now(),
      );
    }
  }

  void resetFilters() {
    HapticFeedback.selectionClick();
    state = state.copyWith(
      selectedFilter: NotificationCategory.all,
      searchQuery: '',
    );
  }

  void showToast(String message) {
    state = state.copyWith(toastMessage: message);
    _scheduleToastDismiss();
  }

  void _scheduleToastDismiss() {
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 3), () {
      state = state.copyWith(clearToast: true, clearError: true);
    });
  }

  static List<PlantNotificationModel> _buildInitialStitchNotifications() {
    return [
      // ─────────────────────────────────────────────────────────────
      // Section: TODAY · 18 May 2026 (4 Unresolved)
      // ─────────────────────────────────────────────────────────────
      // 1. Critical Production Alert (Extrusion Press Cavitation)
      const PlantNotificationModel(
        id: 'notif-40921',
        category: NotificationCategory.production,
        severity: NotificationSeverity.critical,
        title: 'Critical Production Alert',
        subTag: 'Press Line 02 • Cavitation',
        timestamp: StringToDate('2026-05-18T11:38:00Z'),
        relativeTime: '12m ago',
        body:
            'Hydraulic Pressure Drop on Press Line 02. Cavitation detected on valve manifold #3. Dispatched Tech Team C.',
        isRead: false,
        actionType: NotificationActionType.viewTelemetry,
        actionLabel: 'View Line Telemetry',
        metaKey: 'LOG_ID',
        metaValue: '#40921',
        deepLink: 'app://telemetry/press-line-02',
        dateGroup: 'Today · 18 May 2026',
      ),

      // 2. Commercial Credit Hold (Sales Order Cap)
      const PlantNotificationModel(
        id: 'notif-1049',
        category: NotificationCategory.commercial,
        severity: NotificationSeverity.warning,
        title: 'Commercial Hold',
        subTag: 'SO-2026-1049 • Credit Cap',
        timestamp: StringToDate('2026-05-18T11:05:00Z'),
        relativeTime: '45m ago',
        body:
            'Sales Order SO-2026-1049 placed on Credit Hold. Gulf Tower Construction exposure reached \$250k.',
        isRead: false,
        actionType: NotificationActionType.reviewSo,
        actionLabel: 'Review SO',
        metaKey: 'FIN_AUTH',
        metaValue: 'PENDING',
        deepLink: 'app://orders/so-2026-1049',
        dateGroup: 'Today · 18 May 2026',
      ),

      // 3. Inventory Reorder Trigger (Raw Materials Threshold)
      const PlantNotificationModel(
        id: 'notif-tb24',
        category: NotificationCategory.commercial,
        severity: NotificationSeverity.info,
        title: 'Inventory Alert',
        subTag: 'Raw Materials • Reorder Trigger',
        timestamp: StringToDate('2026-05-18T10:50:00Z'),
        relativeTime: '1h ago',
        body:
            'Thermal Break Polyamide Strips reached reorder threshold (88 rolls remaining in Bay C-04).',
        isRead: false,
        actionType: NotificationActionType.triggerPr,
        actionLabel: 'Trigger PR',
        metaKey: 'SKU',
        metaValue: 'TB-PL-24',
        deepLink: 'app://orders/create-po?sku=TB-PL-24',
        dateGroup: 'Today · 18 May 2026',
      ),

      // 4. Quality Clearance (Automated Optical Scanner Pass)
      const PlantNotificationModel(
        id: 'notif-b8841',
        category: NotificationCategory.production,
        severity: NotificationSeverity.success,
        title: 'Quality Clearance',
        subTag: 'Batch #B-8841 Passed',
        timestamp: StringToDate('2026-05-18T09:40:00Z'),
        relativeTime: '2h ago',
        body:
            'Optical Scanner P-04 signed off Batch #B-8841. 0 surface defects detected on 92 MT run.',
        isRead: false,
        actionType: NotificationActionType.none,
        statusTag: 'QA Certified Spec ISO-9001',
        yieldMetric: 'PASS 100%',
        dateGroup: 'Today · 18 May 2026',
      ),

      // Additional Today Production logs to reach 8 in Production category
      const PlantNotificationModel(
        id: 'notif-die-heat',
        category: NotificationCategory.production,
        severity: NotificationSeverity.info,
        title: 'Die Oven Pre-Heat Sync',
        subTag: 'Die #D-402 • 480°C Reached',
        timestamp: StringToDate('2026-05-18T08:15:00Z'),
        relativeTime: '3h ago',
        body: 'Extrusion Die #D-402 soaking cycle completed in Oven 3. Cleared for crane mount.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'DIE_CODE',
        metaValue: '#D-402',
        dateGroup: 'Today · 18 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-quench-flow',
        category: NotificationCategory.production,
        severity: NotificationSeverity.info,
        title: 'Quench Box Telemetry Normal',
        subTag: 'Water Flow Rate 420 L/min',
        timestamp: StringToDate('2026-05-18T07:20:00Z'),
        relativeTime: '4h ago',
        body: 'Spray nozzle array pressure calibrated to 3.8 bar. Cooling rate within ASTM spec.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'ZONE',
        metaValue: 'Q-BOX-01',
        dateGroup: 'Today · 18 May 2026',
      ),

      // ─────────────────────────────────────────────────────────────
      // Section: YESTERDAY · 17 May 2026
      // ─────────────────────────────────────────────────────────────
      // 5. Security & IAM Anomaly (IP Verification)
      const PlantNotificationModel(
        id: 'notif-iam-09',
        category: NotificationCategory.security,
        severity: NotificationSeverity.security,
        title: 'Security Alert',
        subTag: 'IAM Anomaly Challenge',
        timestamp: StringToDate('2026-05-17T18:30:00Z'),
        relativeTime: '18:30',
        body:
            'User login from unauthorized terminal IP (Terminal RUH-MES-09). Two-factor authentication challenged and verified.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'IP',
        metaValue: '10.14.99.112',
        statusTag: 'Resolved via MFA',
        dateGroup: 'Yesterday · 17 May 2026',
      ),

      // 6. System Database Backup (PostgreSQL Mirror Synchronized)
      const PlantNotificationModel(
        id: 'notif-db-cluster',
        category: NotificationCategory.system,
        severity: NotificationSeverity.system,
        title: 'System Backup',
        subTag: 'DB Cluster Maintenance',
        timestamp: StringToDate('2026-05-17T04:00:00Z'),
        relativeTime: '04:00',
        body:
            'Daily PostgreSQL cluster mirror synchronized successfully (1.84 GB compressed snapshot).',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'HASH',
        metaValue: 'e89f...21a',
        statusTag: 'Replica In Sync',
        dateGroup: 'Yesterday · 17 May 2026',
      ),

      // Additional Historical logs completing counts (Commercial: 6, Security: 4, System: 6, Production: 8)
      const PlantNotificationModel(
        id: 'notif-comm-po-appr',
        category: NotificationCategory.commercial,
        severity: NotificationSeverity.info,
        title: 'Purchase Order Approval',
        subTag: 'PO-2026-0881 Approved',
        timestamp: StringToDate('2026-05-17T16:15:00Z'),
        relativeTime: '16:15',
        body: 'Requisition for 40 MT 6063 Billet approved by CFO. Sent to Dubai Aluminum Supply.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'PO_ID',
        metaValue: '#PO-0881',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-comm-dispatch',
        category: NotificationCategory.commercial,
        severity: NotificationSeverity.info,
        title: 'Commercial Dispatch Gatepass',
        subTag: 'Waybill #WB-4902 Printed',
        timestamp: StringToDate('2026-05-17T14:40:00Z'),
        relativeTime: '14:40',
        body: 'Trailer SA-4409 cleared outbound gate with 18.4 MT architectural curtain wall sections.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'TRUCK',
        metaValue: 'SA-4409',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-comm-contract',
        category: NotificationCategory.commercial,
        severity: NotificationSeverity.info,
        title: 'Contract Terms Milestone',
        subTag: 'Riyadh Metro Extension Phase 2',
        timestamp: StringToDate('2026-05-17T11:20:00Z'),
        relativeTime: '11:20',
        body: 'Letter of Credit LC-9921 validated by Riyad Bank. Advance payment release triggered.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'LC_REF',
        metaValue: '#LC-9921',
        dateGroup: 'Yesterday · 17 May 2026',
      ),

      // Security logs (4 total)
      const PlantNotificationModel(
        id: 'notif-sec-badge',
        category: NotificationCategory.security,
        severity: NotificationSeverity.security,
        title: 'Access Control Badge Swipe',
        subTag: 'Zone 4 Billet Yard Gate',
        timestamp: StringToDate('2026-05-17T22:15:00Z'),
        relativeTime: '22:15',
        body: 'Night-shift supervisor badge granted entry to restricted metallurgical testing lab.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'BADGE_ID',
        metaValue: '#EMP-902',
        statusTag: 'Access Authorized',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-sec-certs',
        category: NotificationCategory.security,
        severity: NotificationSeverity.security,
        title: 'TLS Certificate Renewal',
        subTag: 'Edge Gateway IoT-GW-04',
        timestamp: StringToDate('2026-05-17T03:00:00Z'),
        relativeTime: '03:00',
        body: 'mTLS certificate rotation completed automatically via Vault PKI engine.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'CERT_EXP',
        metaValue: '2027-05-17',
        statusTag: 'Valid 365 Days',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-sec-scada',
        category: NotificationCategory.security,
        severity: NotificationSeverity.security,
        title: 'SCADA Firewall Audit',
        subTag: 'Zero Anomalous Inbound Packets',
        timestamp: StringToDate('2026-05-16T23:50:00Z'),
        relativeTime: '23:50',
        body: 'Industrial firewall rule compliance check passed 100%. OT airgap isolation verified.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'FW_ZONE',
        metaValue: 'OT-AIRGAP',
        statusTag: 'Enforced',
        dateGroup: 'Yesterday · 17 May 2026',
      ),

      // System logs (6 total)
      const PlantNotificationModel(
        id: 'notif-sys-opc',
        category: NotificationCategory.system,
        severity: NotificationSeverity.system,
        title: 'OPC-UA Broker Re-Synced',
        subTag: 'Latency 14ms Nominal',
        timestamp: StringToDate('2026-05-17T09:10:00Z'),
        relativeTime: '09:10',
        body: 'Kepware OPC-UA bridge connection refreshed. 4,120 tags streaming in real-time.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'TAGS',
        metaValue: '4,120 active',
        statusTag: 'Online',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-sys-disk',
        category: NotificationCategory.system,
        severity: NotificationSeverity.system,
        title: 'Storage Array Pool Cleaned',
        subTag: 'NAS 01 Free Space 78%',
        timestamp: StringToDate('2026-05-17T02:30:00Z'),
        relativeTime: '02:30',
        body: 'Archived raw thermal infrared camera footage purged according to 90-day retention rule.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'CAPACITY',
        metaValue: '12.4 TB Free',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-sys-redis',
        category: NotificationCategory.system,
        severity: NotificationSeverity.system,
        title: 'Redis Cluster Memory Optimised',
        subTag: 'Cache Hit Ratio 99.4%',
        timestamp: StringToDate('2026-05-16T21:00:00Z'),
        relativeTime: '21:00',
        body: 'In-memory telemetry buffer memory fragmentation reduced below 1.1 ratio.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'CLUSTER',
        metaValue: '3 Nodes Primary',
        statusTag: 'Healthy',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-sys-patch',
        category: NotificationCategory.system,
        severity: NotificationSeverity.system,
        title: 'OS Security Kernel Hotpatch',
        subTag: 'Ubuntu Core Appliance',
        timestamp: StringToDate('2026-05-16T19:00:00Z'),
        relativeTime: '19:00',
        body: 'Kernel livepatch applied with 0 downtime on edge inference appliance node 2.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'KERNEL',
        metaValue: '6.8.0-31',
        statusTag: 'Up to Date',
        dateGroup: 'Yesterday · 17 May 2026',
      ),

      // Production logs (2 remaining to complete 8)
      const PlantNotificationModel(
        id: 'notif-prod-billet-cast',
        category: NotificationCategory.production,
        severity: NotificationSeverity.info,
        title: 'Homogenizing Furnace Cycle End',
        subTag: 'Furnace #H-02 • 560°C Soak',
        timestamp: StringToDate('2026-05-16T18:00:00Z'),
        relativeTime: '18:00',
        body: 'Billet homogenization run #H-992 completed. Cooling fan chamber energized.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'FURNACE',
        metaValue: '#H-02',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
      const PlantNotificationModel(
        id: 'notif-prod-saw-cut',
        category: NotificationCategory.production,
        severity: NotificationSeverity.info,
        title: 'High-Speed Finishing Saw Calibrated',
        subTag: 'Tolerance ± 0.3mm',
        timestamp: StringToDate('2026-05-16T15:30:00Z'),
        relativeTime: '15:30',
        body: 'Blade replacement and laser length gauge calibration approved by shift lead.',
        isRead: true,
        actionType: NotificationActionType.none,
        metaKey: 'SAW',
        metaValue: 'FIN-SAW-01',
        dateGroup: 'Yesterday · 17 May 2026',
      ),
    ];
  }
}

/// Helper constant constructor for DateTime in const classes
class StringToDate implements DateTime {
  final String dateString;
  const StringToDate(this.dateString);

  DateTime get _parsed => DateTime.tryParse(dateString) ?? DateTime(2026, 5, 18);

  @override
  bool isAfter(DateTime other) => _parsed.isAfter(other);
  @override
  bool isBefore(DateTime other) => _parsed.isBefore(other);
  @override
  bool isAtSameMomentAs(DateTime other) => _parsed.isAtSameMomentAs(other);
  @override
  int compareTo(DateTime other) => _parsed.compareTo(other);
  @override
  int get year => _parsed.year;
  @override
  int get month => _parsed.month;
  @override
  int get day => _parsed.day;
  @override
  int get hour => _parsed.hour;
  @override
  int get minute => _parsed.minute;
  @override
  int get second => _parsed.second;
  @override
  int get millisecond => _parsed.millisecond;
  @override
  int get microsecond => _parsed.microsecond;
  @override
  int get weekday => _parsed.weekday;
  @override
  bool get isUtc => _parsed.isUtc;
  @override
  String toIso8601String() => _parsed.toIso8601String();
  @override
  DateTime add(Duration duration) => _parsed.add(duration);
  @override
  DateTime subtract(Duration duration) => _parsed.subtract(duration);
  @override
  Duration difference(DateTime other) => _parsed.difference(other);
  @override
  DateTime toLocal() => _parsed.toLocal();
  @override
  DateTime toUtc() => _parsed.toUtc();
  @override
  String get timeZoneName => _parsed.timeZoneName;
  @override
  Duration get timeZoneOffset => _parsed.timeZoneOffset;
  @override
  int get millisecondsSinceEpoch => _parsed.millisecondsSinceEpoch;
  @override
  int get microsecondsSinceEpoch => _parsed.microsecondsSinceEpoch;
  @override
  String toString() => _parsed.toString();
}
