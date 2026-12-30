enum AlarmCategory {
  critical,
  warning,
  system,
  resolved,
}

enum AlarmMetricStyle {
  critical,
  warning,
  neutral,
  success,
}

enum AlarmActionType {
  dispatch,
  createPo,
  inspectTank,
  reviewTerms,
  none,
}

class PlantAlarmItem {
  final String id;
  final String code;
  final AlarmCategory category;
  final String badgeLabel;
  final String title;
  final String narrative;
  final String location;
  final String timeAgo;
  final String metric;
  final AlarmMetricStyle metricStyle;
  final String? deltaLabel;
  final String? assetDetail;
  final String? imageUrl;
  final bool isAcknowledged;
  final bool isDispatched;
  final String? dispatchedTeam;
  final String? primaryActionLabel;
  final AlarmActionType primaryActionType;

  const PlantAlarmItem({
    required this.id,
    required this.code,
    required this.category,
    required this.badgeLabel,
    required this.title,
    required this.narrative,
    required this.location,
    required this.timeAgo,
    required this.metric,
    this.metricStyle = AlarmMetricStyle.neutral,
    this.deltaLabel,
    this.assetDetail,
    this.imageUrl,
    this.isAcknowledged = false,
    this.isDispatched = false,
    this.dispatchedTeam,
    this.primaryActionLabel,
    this.primaryActionType = AlarmActionType.none,
  });

  PlantAlarmItem copyWith({
    String? id,
    String? code,
    AlarmCategory? category,
    String? badgeLabel,
    String? title,
    String? narrative,
    String? location,
    String? timeAgo,
    String? metric,
    AlarmMetricStyle? metricStyle,
    String? deltaLabel,
    String? assetDetail,
    String? imageUrl,
    bool? isAcknowledged,
    bool? isDispatched,
    String? dispatchedTeam,
    String? primaryActionLabel,
    AlarmActionType? primaryActionType,
  }) {
    return PlantAlarmItem(
      id: id ?? this.id,
      code: code ?? this.code,
      category: category ?? this.category,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      title: title ?? this.title,
      narrative: narrative ?? this.narrative,
      location: location ?? this.location,
      timeAgo: timeAgo ?? this.timeAgo,
      metric: metric ?? this.metric,
      metricStyle: metricStyle ?? this.metricStyle,
      deltaLabel: deltaLabel ?? this.deltaLabel,
      assetDetail: assetDetail ?? this.assetDetail,
      imageUrl: imageUrl ?? this.imageUrl,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
      isDispatched: isDispatched ?? this.isDispatched,
      dispatchedTeam: dispatchedTeam ?? this.dispatchedTeam,
      primaryActionLabel: primaryActionLabel ?? this.primaryActionLabel,
      primaryActionType: primaryActionType ?? this.primaryActionType,
    );
  }
}
