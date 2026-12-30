import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../theme/dashboard_style.dart';

class RecentActivityCard extends StatelessWidget {
  final List<RecentActivityItem> activities;
  final ValueChanged<RecentActivityItem> onActivityTapped;

  const RecentActivityCard({
    super.key,
    required this.activities,
    required this.onActivityTapped,
  });

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: DashboardStyle.cardDecoration(
          background: AppColors.surfaceContainerLowest,
          radius: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    color: AppColors.stitchSecondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Activity',
                        style: DashboardStyle.titleSmall(color: AppColors.slate900),
                      ),
                      Text(
                        'Latest Sales & Purchase Order updates',
                        style: DashboardStyle.labelCaption(color: AppColors.slate500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: DashboardStyle.cardOutline),
                  ),
                  child: Text(
                    '${activities.length}',
                    style: DashboardStyle.monoBadge(
                      color: AppColors.stitchSecondary,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(color: DashboardStyle.cardOutline, height: 1),
            const SizedBox(height: 12),
            if (activities.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'No recent order activity yet',
                    style: DashboardStyle.bodySmall(color: AppColors.slate500),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: activities.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = activities[index];
                  final statusStyle = AppColors.getStatusStyle(item.status);
                  final isSo = item.isSalesOrder;

                  return InkWell(
                    onTap: item.entityId.isNotEmpty
                        ? () => onActivityTapped(item)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: DashboardStyle.cardOutline),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Actor Initials Avatar
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: isSo
                                  ? AppColors.brandContainer
                                  : AppColors.emeraldBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.actorInitials,
                              style: DashboardStyle.monoBadge(
                                color: isSo
                                    ? AppColors.brandPrimary
                                    : AppColors.emeraldText,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        item.referenceNumber.isNotEmpty
                                            ? item.referenceNumber
                                            : (isSo ? 'Sales Order' : 'Purchase Order'),
                                        style: DashboardStyle.titleSmall(
                                                color: AppColors.slate900)
                                            .copyWith(fontSize: 13),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: statusStyle.container,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(color: statusStyle.border),
                                      ),
                                      child: Text(
                                        statusStyle.label,
                                        style: DashboardStyle.monoBadge(
                                          color: statusStyle.text,
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.notes != null && item.notes!.trim().isNotEmpty
                                      ? '${item.actorName} · ${item.notes!.trim()}'
                                      : '${item.actorName} · ${isSo ? "Sales Order" : "Purchase Order"}',
                                  style: DashboardStyle.labelCaption(
                                      color: AppColors.slate600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                _relativeTime(item.createdAt),
                                style: DashboardStyle.monoLabel(
                                  color: AppColors.slate500,
                                  fontSize: 10,
                                ),
                              ),
                              if (item.entityId.isNotEmpty)
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: AppColors.slate400,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
