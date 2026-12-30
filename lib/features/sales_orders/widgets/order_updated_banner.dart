import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/sales_order.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/sales_order_repository.dart';

/// Displays an amber live-update banner when a sales order was edited while
/// active in `preparation` or `review`, with itemized diffs and a Dismiss action.
class OrderUpdatedBanner extends ConsumerStatefulWidget {
  final SalesOrder order;
  final User? currentUser;
  final VoidCallback? onDismissed;

  const OrderUpdatedBanner({
    super.key,
    required this.order,
    required this.currentUser,
    this.onDismissed,
  });

  static bool shouldShow(SalesOrder order, User? user) {
    if (order.lastEditedAt == null) return false;
    if (order.updateBannerDismissed) return false;
    final editedIn = (order.lastEditedInStatus ?? '').trim().toLowerCase();
    if (editedIn != order.status.name.toLowerCase()) return false;
    if (user == null) return false;

    final isManagerPlus = user.role == UserRole.superAdmin ||
        user.role == UserRole.admin ||
        user.role == UserRole.manager;

    if (order.status == SalesOrderStatus.preparation) {
      return isManagerPlus ||
          (order.preparerId != null && order.preparerId == user.id) ||
          user.role == UserRole.preparer;
    }
    if (order.status == SalesOrderStatus.review) {
      return isManagerPlus || user.role == UserRole.reviewer;
    }
    return false;
  }

  @override
  ConsumerState<OrderUpdatedBanner> createState() => _OrderUpdatedBannerState();
}

class _OrderUpdatedBannerState extends ConsumerState<OrderUpdatedBanner> {
  bool _isDismissing = false;
  bool _locallyDismissed = false;

  String _formatRelativeTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }

  String _formatQty(double? val) {
    if (val == null) return '0';
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  Future<void> _handleDismiss() async {
    if (_isDismissing) return;
    setState(() => _isDismissing = true);
    try {
      await ref
          .read(salesOrderRepositoryProvider)
          .dismissUpdateBanner(widget.order.id);
      if (!mounted) return;
      setState(() {
        _locallyDismissed = true;
        _isDismissing = false;
      });
      widget.onDismissed?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDismissing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not dismiss banner: $e'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_locallyDismissed ||
        !OrderUpdatedBanner.shouldShow(widget.order, widget.currentUser)) {
      return const SizedBox.shrink();
    }

    final order = widget.order;
    final summary = order.lastEditSummary;
    final editorName = (order.lastEditorName ?? '').trim().isNotEmpty
        ? order.lastEditorName!.trim()
        : 'Operations';
    final timeStr = order.lastEditedAt != null
        ? _formatRelativeTime(order.lastEditedAt!)
        : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14F59E0B),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_notifications_outlined,
                  size: 18,
                  color: Color(0xFFB45309),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Updated',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineSm.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timeStr.isNotEmpty
                          ? 'Edited by $editorName · $timeStr'
                          : 'Edited by $editorName',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 12,
                        color: const Color(0xFF92400E),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _isDismissing ? null : _handleDismiss,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF92400E),
                  backgroundColor: const Color(0xFFFEF3C7),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: Color(0xFFFCD34D)),
                  ),
                ),
                child: _isDismissing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF92400E),
                        ),
                      )
                    : Text(
                        'Dismiss',
                        style: AppTypography.labelSm.copyWith(
                          color: const Color(0xFF92400E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
          if (summary != null && !summary.isEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final item in summary.added)
                    _buildDiffLine(
                      prefix: '+',
                      color: const Color(0xFF047857),
                      text:
                          '${item.itemCode ?? item.itemName ?? item.itemId} (×${_formatQty(item.quantity ?? item.newQty)})',
                    ),
                  for (final item in summary.removed)
                    _buildDiffLine(
                      prefix: '-',
                      color: const Color(0xFFB91C1C),
                      text: '${item.itemCode ?? item.itemName ?? item.itemId} removed',
                    ),
                  for (final item in summary.quantityChanged)
                    _buildDiffLine(
                      prefix: '~',
                      color: const Color(0xFFB45309),
                      text:
                          '${item.itemCode ?? item.itemName ?? item.itemId}: ${_formatQty(item.oldQty)} → ${_formatQty(item.newQty)}',
                    ),
                  if (summary.changedFields.isNotEmpty) ...[
                    if (summary.added.isNotEmpty ||
                        summary.removed.isNotEmpty ||
                        summary.quantityChanged.isNotEmpty)
                      const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: summary.changedFields.map((f) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Updated: $f',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: const Color(0xFF92400E),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDiffLine({
    required String prefix,
    required Color color,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 14,
            child: Text(
              prefix,
              style: AppTypography.labelSm.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySm.copyWith(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
