enum NotificationCategory {
  all,
  production,
  commercial,
  security,
  system,
}

enum NotificationSeverity {
  critical,
  warning,
  info,
  success,
  security,
  system,
}

enum NotificationActionType {
  viewTelemetry,
  reviewSo,
  triggerPr,
  reviewInventoryAdjustment,
  none,
}

class PlantNotificationModel {
  final String id;
  final NotificationCategory category;
  final NotificationSeverity severity;
  final String title;
  final String subTag;
  final DateTime timestamp;
  final String relativeTime;
  final String body;
  final bool isRead;
  final NotificationActionType actionType;
  final String? actionLabel;
  final String? metaKey;
  final String? metaValue;
  final String? statusTag;
  final String? yieldMetric;
  final String? deepLink;
  final String dateGroup;
  final String? notificationType;
  final String? entityType;
  final String? entityId;

  const PlantNotificationModel({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.subTag,
    required this.timestamp,
    required this.relativeTime,
    required this.body,
    this.isRead = false,
    this.actionType = NotificationActionType.none,
    this.actionLabel,
    this.metaKey,
    this.metaValue,
    this.statusTag,
    this.yieldMetric,
    this.deepLink,
    required this.dateGroup,
    this.notificationType,
    this.entityType,
    this.entityId,
  });

  PlantNotificationModel copyWith({
    String? id,
    NotificationCategory? category,
    NotificationSeverity? severity,
    String? title,
    String? subTag,
    DateTime? timestamp,
    String? relativeTime,
    String? body,
    bool? isRead,
    NotificationActionType? actionType,
    String? actionLabel,
    String? metaKey,
    String? metaValue,
    String? statusTag,
    String? yieldMetric,
    String? deepLink,
    String? dateGroup,
    String? notificationType,
    String? entityType,
    String? entityId,
  }) {
    return PlantNotificationModel(
      id: id ?? this.id,
      category: category ?? this.category,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      subTag: subTag ?? this.subTag,
      timestamp: timestamp ?? this.timestamp,
      relativeTime: relativeTime ?? this.relativeTime,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      actionType: actionType ?? this.actionType,
      actionLabel: actionLabel ?? this.actionLabel,
      metaKey: metaKey ?? this.metaKey,
      metaValue: metaValue ?? this.metaValue,
      statusTag: statusTag ?? this.statusTag,
      yieldMetric: yieldMetric ?? this.yieldMetric,
      deepLink: deepLink ?? this.deepLink,
      dateGroup: dateGroup ?? this.dateGroup,
      notificationType: notificationType ?? this.notificationType,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
    );
  }

  factory PlantNotificationModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['type'] ?? json['notificationType'])?.toString().trim().toLowerCase();
    final rawEntityType = (json['entity_type'] ?? json['entityType'])?.toString();
    final rawEntityId = (json['entity_id'] ?? json['entityId'])?.toString();

    NotificationCategory parseCategory(String? cat) {
      switch (cat?.toLowerCase()) {
        case 'production':
          return NotificationCategory.production;
        case 'commercial':
          return NotificationCategory.commercial;
        case 'security':
        case 'security & iam':
          return NotificationCategory.security;
        case 'system':
          return NotificationCategory.system;
        default:
          if (rawType == 'sales_order_updated' ||
              (rawType != null && rawType.contains('sales_order')) ||
              (rawType != null && rawType.contains('purchase_order'))) {
            return NotificationCategory.commercial;
          }
          if (rawType != null && rawType.contains('inventory_adjustment')) {
            return NotificationCategory.production;
          }
          return NotificationCategory.all;
      }
    }

    NotificationSeverity parseSeverity(String? sev) {
      switch (sev?.toLowerCase()) {
        case 'critical':
          return NotificationSeverity.critical;
        case 'warning':
          return NotificationSeverity.warning;
        case 'info':
        case 'secondary':
          return NotificationSeverity.info;
        case 'success':
          return NotificationSeverity.success;
        case 'security':
          return NotificationSeverity.security;
        case 'system':
          return NotificationSeverity.system;
        default:
          if (rawType == 'sales_order_updated' ||
              rawType == 'inventory_adjustment_requested') {
            return NotificationSeverity.warning;
          }
          if (rawType == 'inventory_adjustment_approved') {
            return NotificationSeverity.success;
          }
          if (rawType == 'inventory_adjustment_rejected') {
            return NotificationSeverity.critical;
          }
          return NotificationSeverity.info;
      }
    }

    NotificationActionType parseActionType(String? action) {
      switch (action?.toUpperCase()) {
        case 'VIEW_TELEMETRY':
          return NotificationActionType.viewTelemetry;
        case 'REVIEW_SO':
          return NotificationActionType.reviewSo;
        case 'TRIGGER_PR':
          return NotificationActionType.triggerPr;
        case 'REVIEW_INVENTORY_ADJUSTMENT':
          return NotificationActionType.reviewInventoryAdjustment;
        default:
          if (rawType == 'sales_order_updated' ||
              (rawEntityType?.toLowerCase() == 'sales_order')) {
            return NotificationActionType.reviewSo;
          }
          if ((rawType != null && rawType.contains('inventory_adjustment')) ||
              rawEntityType?.toLowerCase() == 'inventory_adjustment') {
            return NotificationActionType.reviewInventoryAdjustment;
          }
          return NotificationActionType.none;
      }
    }

    String defaultSubTag() {
      if (json['subTag'] is String && (json['subTag'] as String).isNotEmpty) {
        return json['subTag'] as String;
      }
      switch (rawType) {
        case 'sales_order_updated':
          return 'Sales Order Updated';
        case 'inventory_adjustment_requested':
          return 'Stock Adjustment Requested';
        case 'inventory_adjustment_approved':
          return 'Stock Adjustment Approved';
        case 'inventory_adjustment_rejected':
          return 'Stock Adjustment Rejected';
        default:
          return (rawType ?? '').replaceAll('_', ' ');
      }
    }

    String? defaultActionLabel() {
      if (json['actionLabel'] is String && (json['actionLabel'] as String).isNotEmpty) {
        return json['actionLabel'] as String;
      }
      if (rawType == 'sales_order_updated') return 'View Updated Order';
      if (rawType == 'inventory_adjustment_requested') return 'Review Adjustment';
      if (rawType == 'inventory_adjustment_approved' ||
          rawType == 'inventory_adjustment_rejected') {
        return 'View Adjustments';
      }
      return null;
    }

    final tsRaw = json['timestamp'] ?? json['created_at'] ?? json['createdAt'];
    final ts = tsRaw != null
        ? DateTime.tryParse(tsRaw.toString()) ?? DateTime.now()
        : DateTime.now();

    String computeRelativeTime() {
      if (json['relativeTime'] is String && (json['relativeTime'] as String).isNotEmpty) {
        return json['relativeTime'] as String;
      }
      final diff = DateTime.now().difference(ts);
      if (diff.inSeconds < 60) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${diff.inDays}d ago';
    }

    String computeDateGroup() {
      if (json['dateGroup'] is String && (json['dateGroup'] as String).isNotEmpty) {
        return json['dateGroup'] as String;
      }
      final now = DateTime.now();
      final isToday =
          ts.year == now.year && ts.month == now.month && ts.day == now.day;
      final yesterday = now.subtract(const Duration(days: 1));
      final isYesterday = ts.year == yesterday.year &&
          ts.month == yesterday.month &&
          ts.day == yesterday.day;
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final dateStr = '${ts.day} ${months[ts.month - 1]} ${ts.year}';
      if (isToday) return 'Today · $dateStr';
      if (isYesterday) return 'Yesterday · $dateStr';
      return 'Earlier · $dateStr';
    }

    return PlantNotificationModel(
      id: (json['id'] ?? 'notif-${DateTime.now().millisecondsSinceEpoch}').toString(),
      category: parseCategory(json['category'] as String?),
      severity: parseSeverity(json['severity'] as String?),
      title: (json['title'] ?? 'Notification').toString(),
      subTag: defaultSubTag(),
      timestamp: ts,
      relativeTime: computeRelativeTime(),
      body: (json['body'] ?? json['message'] ?? '').toString(),
      isRead: (json['isRead'] ?? json['is_read']) == true,
      actionType: parseActionType(json['actionType'] as String?),
      actionLabel: defaultActionLabel(),
      metaKey: json['metaKey'] as String?,
      metaValue: json['metaValue'] as String?,
      statusTag: json['statusTag'] as String?,
      yieldMetric: json['yieldMetric'] as String?,
      deepLink: (json['deepLink'] ?? json['action_url'] ?? json['actionUrl'])?.toString(),
      dateGroup: computeDateGroup(),
      notificationType: rawType,
      entityType: rawEntityType,
      entityId: rawEntityId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'severity': severity.name,
      'title': title,
      'subTag': subTag,
      'timestamp': timestamp.toIso8601String(),
      'relativeTime': relativeTime,
      'body': body,
      'isRead': isRead,
      'actionType': actionType.name,
      'actionLabel': actionLabel,
      'metaKey': metaKey,
      'metaValue': metaValue,
      'statusTag': statusTag,
      'yieldMetric': yieldMetric,
      'deepLink': deepLink,
      'dateGroup': dateGroup,
    };
  }
}
