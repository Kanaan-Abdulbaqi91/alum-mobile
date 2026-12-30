import 'package:json_annotation/json_annotation.dart';

part 'notification_item.g.dart';

@JsonSerializable()
class NotificationItem {
  final String id;
  final String type; // 'alert', 'sales', 'purchase', 'user'
  final String title;
  final String description;
  final bool isRead;
  final DateTime createdAt;
  final String? actionUrl;

  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.isRead,
    required this.createdAt,
    this.actionUrl,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => _$NotificationItemFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationItemToJson(this);
}
