import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/utils/group_items.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/sales_order.dart';
import '../../data/models/user.dart';
import '../../data/repositories/sales_order_repository.dart';
import 'sales_orders_provider.dart';
import 'widgets/order_updated_banner.dart';

class SalesOrderDetailScreen extends ConsumerStatefulWidget {
  final String orderId;

  const SalesOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  ConsumerState<SalesOrderDetailScreen> createState() =>
      _SalesOrderDetailScreenState();
}

class _SalesOrderDetailScreenState
    extends ConsumerState<SalesOrderDetailScreen> {
  bool _allItemsExpanded = true;
  bool _directiveExpanded = false;
  bool _isProcessingAction = false;

  bool _canEditOrder(SalesOrder order, User? user) {
    final statusEditable = order.status == SalesOrderStatus.draft ||
        order.status == SalesOrderStatus.preparation ||
        order.status == SalesOrderStatus.review;
    if (!statusEditable) return false;
    final role = user?.role;
    if (role == null) return true;
    return role == UserRole.superAdmin ||
        role == UserRole.admin ||
        role == UserRole.manager ||
        role == UserRole.operation;
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.coldQuenchEmerald, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.actionPrimary,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleReject(SalesOrder order) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Reject Order to Preparation?',
      auditTag: '#${order.orderNumber}',
      message:
          'Send order back to the shop-floor preparation queue for physical scale re-weighing and tolerance correction. Please provide a clear rejection reason.',
      confirmLabel: 'Confirm Rejection',
      severity: ConfirmationSeverity.danger,
      icon: Icons.undo,
      requireInput: true,
      inputLabel: 'Rejection Reason (Required for Floor Operator)',
      inputHint: 'e.g. Weight variance exceeds ±2.0% tolerance limit. Please re-check scale calibration.',
    );

    if (result != null && result.confirmed) {
      setState(() => _isProcessingAction = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        await repo.updateStatus(
          order.id,
          'preparation',
          rejectReason: result.input,
        );
        ref.invalidate(salesOrderDetailProvider(widget.orderId));
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        _showToast('Order rejected back to Preparation queue.');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to reject order: $e')),
        );
      } finally {
        if (mounted) setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<void> _handleSendToCoating(SalesOrder order) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Send Order to Coating House?',
      auditTag: '#${order.orderNumber}',
      message:
          'Dispatch profile lot to the continuous conveyor powder coating line. Surface finish: ${order.color ?? 'RAL 7016 Anthracite Grey'} (Qualicoat Class 2).',
      confirmLabel: 'Dispatch to Coating',
      severity: ConfirmationSeverity.standard,
      icon: Icons.format_paint,
    );

    if (result != null && result.confirmed) {
      setState(() => _isProcessingAction = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        await repo.updateStatus(order.id, 'painting');
        ref.invalidate(salesOrderDetailProvider(widget.orderId));
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        _showToast('Order routed to Powder Coating line.');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      } finally {
        if (mounted) setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<void> _handleApproveAndComplete(SalesOrder order) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Approve & Complete Order?',
      auditTag: '#${order.orderNumber}',
      message:
          'This final authorization permanently deducts stock from active warehouse inventory, generates the formal dispatch manifest, and archives the order.',
      confirmLabel: 'Approve & Deduct Stock',
      severity: ConfirmationSeverity.success,
      icon: Icons.verified,
    );

    if (result != null && result.confirmed) {
      setState(() => _isProcessingAction = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        await repo.updateStatus(order.id, 'completed');
        ref.invalidate(salesOrderDetailProvider(widget.orderId));
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        _showToast('Order approved! Permanent stock deduction executed.');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete order: $e')),
        );
      } finally {
        if (mounted) setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<void> _handleReturnFromPainting(SalesOrder order) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Return from Coating Line?',
      auditTag: '#${order.orderNumber}',
      message:
          'Acknowledge that coated profiles have completed curing and adhesion testing, and are returned for final QA inspection.',
      confirmLabel: 'Return to QA Review',
      severity: ConfirmationSeverity.standard,
      icon: Icons.assignment_return,
    );

    if (result != null && result.confirmed) {
      setState(() => _isProcessingAction = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        await repo.updateStatus(order.id, 'review');
        ref.invalidate(salesOrderDetailProvider(widget.orderId));
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        _showToast('Order returned to QA Review.');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e')),
        );
      } finally {
        if (mounted) setState(() => _isProcessingAction = false);
      }
    }
  }

  Future<void> _handleSubmitToPreparation(SalesOrder order) async {
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Submit Order to Preparation?',
      auditTag: '#${order.orderNumber}',
      message:
          'Advance order from draft to preparation. This reserves inventory allocation and sends a notification to the assigned lead preparer.',
      confirmLabel: 'Submit to Preparation',
      severity: ConfirmationSeverity.standard,
      icon: Icons.send,
    );

    if (result != null && result.confirmed) {
      setState(() => _isProcessingAction = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        await repo.updateStatus(order.id, 'preparation');
        ref.invalidate(salesOrderDetailProvider(widget.orderId));
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        _showToast('Order submitted to Preparation.');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit order: $e')),
        );
      } finally {
        if (mounted) setState(() => _isProcessingAction = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(salesOrderDetailProvider(widget.orderId));
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.canvasBackground,
      appBar: AppBar(
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: orderAsync.when(
          data: (order) {
            final statusStyle = AppColors.getStatusStyle(order.status.name);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order.orderNumber,
                      style: AppTypography.labelMd.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusStyle.container,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusStyle.border),
                      ),
                      child: Text(
                        statusStyle.label.toUpperCase(),
                        style: AppTypography.labelSm.copyWith(
                          color: statusStyle.text,
                          fontWeight: FontWeight.w700,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Plant 04 · Riyadh',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            );
          },
          loading: () => Text('Loading...', style: AppTypography.headlineSm),
          error: (_, __) => Text('Order Details', style: AppTypography.headlineSm),
        ),
        actions: [
          if (orderAsync.asData?.value != null &&
              _canEditOrder(orderAsync.asData!.value, user))
            IconButton(
              tooltip: 'Edit Order',
              icon: const Icon(
                Icons.edit_outlined,
                size: 20,
                color: AppColors.brandCobalt,
              ),
              onPressed: () {
                context.go(AppRoutes.salesOrderEdit(orderAsync.asData!.value.id));
              },
            ),
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 20, color: AppColors.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sharing order manifest link...')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.print_outlined, size: 20, color: AppColors.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Preparing PDF dispatch manifest...')),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'refresh', child: Text('Refresh Data')),
              const PopupMenuItem(value: 'logs', child: Text('View Full Audit Log')),
            ],
            onSelected: (val) {
              if (val == 'refresh') {
                ref.refresh(salesOrderDetailProvider(widget.orderId));
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: orderAsync.when(
        data: (order) => _buildOrderContent(context, order, user),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandCobalt),
        ),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFDC2626)),
                const SizedBox(height: 16),
                Text('Failed to load sales order', style: AppTypography.headlineSm),
                const SizedBox(height: 8),
                Text(err.toString(), textAlign: TextAlign.center, style: AppTypography.bodySm),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.actionPrimary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => ref.refresh(salesOrderDetailProvider(widget.orderId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderContent(BuildContext context, SalesOrder order, User? user) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 0. Live-Phase Order Updated Banner
                OrderUpdatedBanner(
                  order: order,
                  currentUser: user,
                  onDismissed: () {
                    ref.invalidate(salesOrderDetailProvider(widget.orderId));
                    ref
                        .read(salesOrdersNotifierProvider.notifier)
                        .fetchOrders(refresh: true);
                  },
                ),

                // 1. Quick Header Action Sub-bar
                _buildInspectionSubBar(),
                const SizedBox(height: 12),

                // 2. Compact Mobile Stepper Card
                _buildStepperCard(order),
                const SizedBox(height: 12),

                // 3. Customer & Dispatch Overview Card
                _buildCustomerCard(order),
                const SizedBox(height: 12),

                // 3b. Related Orders Card (Reference Order & Referenced By)
                if ((order.referenceOrderId != null &&
                        (order.referenceOrderNumber ?? '').isNotEmpty) ||
                    order.referencedBy.isNotEmpty) ...[
                  _buildRelatedOrdersCard(order),
                  const SizedBox(height: 12),
                ],

                // 4. Weight Reconciliation Metric Card
                _buildWeightReconciliationCard(order),
                const SizedBox(height: 12),

                // 5. Powder Coating Directive Card (if isPainting == true)
                if (order.isPainting) ...[
                  _buildCoatingDirectiveCard(order),
                  const SizedBox(height: 12),
                ],

                // 6. Prepared Line Items Section
                _buildPreparedLineItemsSection(order),
                const SizedBox(height: 12),

                // 7. Packaging & Dispatch Directive (Collapsible)
                _buildPackagingDirectiveCard(order),
                const SizedBox(height: 12),

                // 8. Audit Trail & Log
                _buildAuditTrailCard(order),
                const SizedBox(height: 100), // padding for sticky bottom dock
              ],
            ),
          ),
        ),

        // 9. Sticky Role-Based Action Dock
        _buildActionDock(context, order, user),
      ],
    );
  }

  Widget _buildInspectionSubBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.verified, size: 16, color: AppColors.brandCobalt),
              const SizedBox(width: 6),
              Text(
                'INSPECTION RUN #QA-8821',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sharing inspection report...')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.share, size: 13, color: AppColors.textPrimary),
                      const SizedBox(width: 4),
                      Text('Share', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dispatch manifest printed to Network Printer 02.')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.print, size: 13, color: AppColors.textPrimary),
                      const SizedBox(width: 4),
                      Text('Manifest', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepperCard(SalesOrder order) {
    int activeStep = 3;
    String stepName = 'QA Review (Active)';
    double percent = 0.60;

    switch (order.status) {
      case SalesOrderStatus.draft:
        activeStep = 1;
        stepName = 'Draft (Created)';
        percent = 0.20;
        break;
      case SalesOrderStatus.preparation:
        activeStep = 2;
        stepName = 'Prep (Weighing)';
        percent = 0.40;
        break;
      case SalesOrderStatus.review:
        activeStep = 3;
        stepName = 'QA Review (Active)';
        percent = 0.60;
        break;
      case SalesOrderStatus.painting:
        activeStep = 4;
        stepName = 'Coating (Active)';
        percent = 0.80;
        break;
      case SalesOrderStatus.completed:
        activeStep = 5;
        stepName = 'Dispatched (Complete)';
        percent = 1.0;
        break;
      case SalesOrderStatus.cancelled:
        activeStep = 1;
        stepName = 'Order Cancelled';
        percent = 0.0;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.brandCobalt,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Step $activeStep of 5',
                    style: AppTypography.headlineSm.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    ' · $stepName',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(percent * 100).toInt()}% Done',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.brandCobalt,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Linear Rail
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: AppColors.recessedContainerHigh,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brandCobalt),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 5 Milestone Nodes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStepNode('Draft', 1, activeStep),
              _buildStepNode('Prep', 2, activeStep),
              _buildStepNode('QA Check', 3, activeStep),
              _buildStepNode('Coating', 4, activeStep),
              _buildStepNode('Dispatch', 5, activeStep),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepNode(String label, int stepNumber, int activeStep) {
    IconData icon;
    Color color;

    if (stepNumber < activeStep) {
      icon = Icons.check_circle;
      color = AppColors.coldQuenchEmerald;
    } else if (stepNumber == activeStep) {
      icon = Icons.radio_button_checked;
      color = AppColors.brandCobalt;
    } else {
      icon = Icons.radio_button_unchecked;
      color = AppColors.textTertiary;
    }

    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            fontSize: 10,
            fontWeight: stepNumber == activeStep ? FontWeight.w700 : FontWeight.w500,
            color: stepNumber == activeStep ? AppColors.brandCobalt : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerCard(SalesOrder order) {
    final customerName = order.customerName ?? 'Acme Facades Ltd.';
    final location = order.customerLocation ?? 'Riyadh Plant B · Delivery Bay 4';
    final prepLead = order.preparerName ?? 'M. Chen (#F-4412)';
    final qaLead = order.reviewerName ?? 'Sarah Jenkins';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineSm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (order.referenceOrderId != null &&
                        (order.referenceOrderNumber ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => context.go(
                          AppRoutes.salesOrderDetail(order.referenceOrderId!),
                        ),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainer,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.borderNeutral),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.link,
                                size: 13,
                                color: AppColors.brandCobalt,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Ref: ${order.referenceOrderNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.brandCobalt,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.statusCancelledContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.statusCancelledHairline),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.local_fire_department, size: 14, color: AppColors.statusCancelledLabel),
                    const SizedBox(width: 4),
                    Text(
                      'Rush SLA',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.statusCancelledLabel,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Personnel & Dispatch Grid
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TARGET DISPATCH',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.event, size: 14, color: AppColors.textPrimary),
                          const SizedBox(width: 4),
                          Text(
                            '2024-10-22',
                            style: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '7 Days remaining SLA',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: const Color(0xFFD97706),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 40, color: AppColors.borderNeutral),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PREP LEAD / QA LEAD',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.badge_outlined, size: 14, color: AppColors.textPrimary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              prepLead,
                              style: AppTypography.bodySm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'QA: $qaLead',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedOrdersCard(SalesOrder order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree_outlined,
                  size: 18, color: AppColors.brandCobalt),
              const SizedBox(width: 8),
              Text('Related Orders', style: AppTypography.headlineSm),
            ],
          ),
          if (order.referenceOrderId != null &&
              (order.referenceOrderNumber ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'REFERENCE ORDER',
              style: AppTypography.labelSm.copyWith(
                fontSize: 10,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            ActionChip(
              avatar: const Icon(
                Icons.link,
                size: 14,
                color: AppColors.brandCobalt,
              ),
              label: Text(
                order.referenceOrderNumber!,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.brandCobalt,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor: AppColors.recessedContainerLow,
              side: const BorderSide(color: AppColors.borderNeutral),
              visualDensity: VisualDensity.compact,
              onPressed: () => context.go(
                AppRoutes.salesOrderDetail(order.referenceOrderId!),
              ),
            ),
          ],
          if (order.referencedBy.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'REFERENCED BY (${order.referencedBy.length})',
              style: AppTypography.labelSm.copyWith(
                fontSize: 10,
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: order.referencedBy.map((refOrder) {
                return ActionChip(
                  avatar: const Icon(
                    Icons.subdirectory_arrow_right,
                    size: 14,
                    color: AppColors.brandCobalt,
                  ),
                  label: Text(
                    refOrder.orderNumber.isNotEmpty
                        ? refOrder.orderNumber
                        : refOrder.id,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.brandCobalt,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  backgroundColor: AppColors.recessedContainerLow,
                  side: const BorderSide(color: AppColors.borderNeutral),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => context.go(
                    AppRoutes.salesOrderDetail(refOrder.id),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWeightReconciliationCard(SalesOrder order) {
    final actual = order.actualScaleMass ?? order.totalActualWeight;
    final theoretical = order.theoreticalCadMass ?? order.totalEstimatedWeight;
    final varianceKg = actual - theoretical;
    final variancePercent = theoretical > 0 ? (varianceKg / theoretical) * 100 : 0.0;
    final isWithinTol = variancePercent.abs() <= 3.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.scale, size: 20, color: AppColors.brandCobalt),
                  const SizedBox(width: 8),
                  Text('Weight Reconciliation', style: AppTypography.headlineSm),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isWithinTol
                      ? AppColors.statusCompletedContainer
                      : AppColors.statusCancelledContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isWithinTol
                        ? AppColors.statusCompletedHairline
                        : AppColors.statusCancelledHairline,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isWithinTol ? Icons.check_circle : Icons.warning_amber_rounded,
                      size: 13,
                      color: isWithinTol
                          ? AppColors.statusCompletedLabel
                          : AppColors.statusCancelledLabel,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isWithinTol ? '±3.0% TOLERANCE MET' : 'OUT OF TOLERANCE',
                      style: AppTypography.labelSm.copyWith(
                        color: isWithinTol
                            ? AppColors.statusCompletedLabel
                            : AppColors.statusCancelledLabel,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Dual Scale Metric Display
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.fitness_center, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'ACTUAL SCALE MASS',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${actual.toStringAsFixed(2)} ',
                              style: AppTypography.monoDisplay.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: 'kg',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        order.scaleUnitId ?? 'Scale Unit #3 · Verified',
                        style: AppTypography.labelSm.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calculate_outlined, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            'THEORETICAL MASS',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${theoretical.toStringAsFixed(2)} ',
                              style: AppTypography.monoDisplay.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: 'kg',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Billet Density Ref 2.70',
                        style: AppTypography.labelSm.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Variance Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      variancePercent >= 0 ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: isWithinTol
                          ? AppColors.coldQuenchEmerald
                          : AppColors.statusCancelledLabel,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Variance: ${variancePercent >= 0 ? '+' : ''}${variancePercent.toStringAsFixed(1)}% (${varianceKg >= 0 ? '+' : ''}${varianceKg.toStringAsFixed(2)} kg)',
                      style: AppTypography.labelMd.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Max Allowed: ±${(theoretical * 0.02).toStringAsFixed(2)} kg',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoatingDirectiveCard(SalesOrder order) {
    final colorName = order.color ?? 'RAL 7016 Anthracite Grey';
    final hexCode = order.colorHex ?? '#2B303A';
    Color swatchColor = const Color(0xFF2B303A);
    try {
      if (hexCode.startsWith('#')) {
        swatchColor = Color(int.parse(hexCode.replaceFirst('#', '0xFF')));
      }
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.format_paint, size: 20, color: AppColors.brandCobalt),
                  const SizedBox(width: 8),
                  Text('Powder Coating Directive', style: AppTypography.headlineSm),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Line B3',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Live Color Swatch & Spec Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: swatchColor,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      'RAL',
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        colorName,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Hex $hexCode · Matte Architectural',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'Continuous Conveyor · 25-35% Specular Gloss',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Specs Grid
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: [
                      Text('LAYER THICKNESS', style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textTertiary)),
                      Text('60 - 80 µm', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    children: [
                      Text('COMPLIANCE SPEC', style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textTertiary)),
                      Text('Qualicoat Class 2', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreparedLineItemsSection(SalesOrder order) {
    final groups = groupByItemGroup<SalesOrderItem>(
      order.items,
      ungroupedLabel: 'Ungrouped Items',
      getGroupInfo: (i) => ItemGroupInfo(
        id: i.groupId,
        name: i.effectiveGroupName,
      ),
    );
    final groupWeightByKey = {
      for (final gw in order.groupWeights) gw.groupKey: gw.actualWeight,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'Prepared Line Items',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.headlineSm,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.recessedContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${order.items.length} Items',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () {
                setState(() => _allItemsExpanded = !_allItemsExpanded);
              },
              icon: Icon(
                _allItemsExpanded ? Icons.expand_less : Icons.expand_more,
                size: 16,
                color: AppColors.brandCobalt,
              ),
              label: Text(
                _allItemsExpanded ? 'Collapse' : 'Expand Details',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.brandCobalt,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Grouped Items Stack with Group Weight Footers
        for (final bucket in groups) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 8, top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.recessedContainer,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderNeutral),
            ),
            child: Row(
              children: [
                Icon(
                  bucket.isUngrouped
                      ? Icons.category_outlined
                      : Icons.folder_outlined,
                  size: 15,
                  color: AppColors.brandCobalt,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    bucket.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${bucket.items.length} ${bucket.items.length == 1 ? 'item' : 'items'}',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ...bucket.items.map((item) => _buildItemCard(item)),
          _buildGroupWeightFooter(bucket, groupWeightByKey[bucket.key]),
          const SizedBox(height: 10),
        ],

        // Batch Totals Ribbon
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.recessedContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderNeutral),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2, size: 16, color: AppColors.brandCobalt),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${order.items.length} Line Items · ${groups.length} ${groups.length == 1 ? 'Group' : 'Groups'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${order.totalActualWeight.toStringAsFixed(2)} kg Net',
                style: AppTypography.labelMd.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGroupWeightFooter(
    ItemGroupBucket<SalesOrderItem> bucket,
    double? recordedGroupWeight,
  ) {
    final estWeight = bucket.items.fold<double>(
      0.0,
      (sum, item) => sum + item.estimatedWeight,
    );
    final actualWeight = (recordedGroupWeight != null && recordedGroupWeight > 0)
        ? recordedGroupWeight
        : bucket.items.fold<double>(
            0.0,
            (sum, item) => sum + (item.actualWeight ?? 0.0),
          );
    final variance = estWeight > 0 && actualWeight > 0
        ? ((actualWeight - estWeight) / estWeight) * 100.0
        : null;
    final withinTol = variance == null || variance.abs() <= 3.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            '${bucket.label} Est: ${estWeight.toStringAsFixed(2)} kg',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Actual: ${actualWeight > 0 ? '${actualWeight.toStringAsFixed(2)} kg' : '—'}',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (variance != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: withinTol
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${variance >= 0 ? '+' : ''}${variance.toStringAsFixed(1)}%',
                    style: AppTypography.labelSm.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: withinTol
                          ? const Color(0xFF047857)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(SalesOrderItem item) {
    final bay = item.bayLocation ?? item.item.location;
    final itemTotalWeight = item.actualWeight ?? item.estimatedWeight;
    final itemUnitWeight = item.unitWeight ?? (item.height > 0 ? (itemTotalWeight / item.quantity) : 4.85);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x080F172A), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.item.code.isNotEmpty ? item.item.code : 'ALB-TB-S65',
                          style: AppTypography.labelMd.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainerLow,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            bay.isNotEmpty ? bay : 'Bay B-04',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.item.nameEn,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Alloy 6063-T6 Structural Profile',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.check_circle, size: 20, color: AppColors.coldQuenchEmerald),
            ],
          ),

          if (_allItemsExpanded) ...[
            const SizedBox(height: 10),
            // 4-Col Spec Grid
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.recessedContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSpecCol('Cut Len', '${item.height.toStringAsFixed(2)} m'),
                  ),
                  Expanded(
                    child: _buildSpecCol(
                      'Qty',
                      '${item.quantity.toInt()}/${item.quantity.toInt()} pc',
                      isHighlight: true,
                    ),
                  ),
                  Expanded(
                    child: _buildSpecCol('Unit Wt', '${itemUnitWeight.toStringAsFixed(2)} kg'),
                  ),
                  Expanded(
                    child: _buildSpecCol(
                      'Total Wt',
                      '${itemTotalWeight.toStringAsFixed(2)} kg',
                      isBold: true,
                    ),
                  ),
                ],
              ),
            ),

            if (item.notes != null && item.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainerHigh.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, size: 14, color: Color(0xFFD97706)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.notes!,
                        style: AppTypography.bodySm.copyWith(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSpecCol(String label, String value, {bool isHighlight = false, bool isBold = false}) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSm.copyWith(
            fontSize: 9,
            color: AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTypography.labelSm.copyWith(
            fontWeight: isBold || isHighlight ? FontWeight.w700 : FontWeight.w500,
            color: isHighlight
                ? AppColors.brandCobalt
                : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPackagingDirectiveCard(SalesOrder order) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _directiveExpanded = !_directiveExpanded);
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.inventory, size: 18, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Text('Packaging & Dispatch Directive', style: AppTypography.headlineSm),
                    ],
                  ),
                  Icon(
                    _directiveExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_directiveExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user, size: 14, color: AppColors.brandCobalt),
                        const SizedBox(width: 4),
                        Text(
                          'Mandatory Protection Instructions:',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.notes != null && order.notes!.isNotEmpty
                          ? order.notes!
                          : 'Ensure thermal break extrusions are wrapped in protective shrink film. Double check RAL 7016 curing certification and batch adhesion peel test results before final dispatch staging.',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAuditTrailCard(SalesOrder order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.history, size: 18, color: AppColors.brandCobalt),
                  const SizedBox(width: 8),
                  Text('Audit Trail & Log', style: AppTypography.headlineSm),
                ],
              ),
              Text(
                '${order.statusHistory.length} events logged',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Events
          ...order.statusHistory.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.brandCobalt,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, size: 14, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                e.user,
                                style: AppTypography.labelSm.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${e.date.hour}:${e.date.minute.toString().padLeft(2, '0')}',
                                style: AppTypography.labelSm.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e.details ?? e.status,
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildActionDock(BuildContext context, SalesOrder order, User? user) {
    final status = order.status;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        boxShadow: [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Mini-strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: AppColors.recessedContainer,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.checklist, size: 14, color: AppColors.brandCobalt),
                      const SizedBox(width: 4),
                      Text(
                        '${order.items.length} Items Verified',
                        style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const Text(' · '),
                      Text(
                        '${order.totalActualWeight.toStringAsFixed(2)} kg',
                        style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Text(
                    status == SalesOrderStatus.review
                        ? 'Ready for QA Decision'
                        : status == SalesOrderStatus.preparation
                            ? 'Floor Weighing Active'
                            : 'Order ${status.name.toUpperCase()}',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.brandCobalt,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            // Action Buttons Row
            Padding(
              padding: const EdgeInsets.all(12),
              child: _buildRoleBasedButtons(context, order, user),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBasedButtons(BuildContext context, SalesOrder order, User? user) {
    if (_isProcessingAction) {
      return const SizedBox(
        height: 48,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.brandCobalt),
        ),
      );
    }

    // Role-based actions according to prompt transition matrix
    switch (order.status) {
      case SalesOrderStatus.preparation:
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.actionPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.scale, size: 18),
            label: Text(
              'Open Preparation & Scales',
              style: AppTypography.headlineSm.copyWith(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            onPressed: () {
              context.go(AppRoutes.salesOrderPreparation(order.id));
            },
          ),
        );

      case SalesOrderStatus.review:
        return Row(
          children: [
            // Reject Button
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.undo, size: 16),
                label: Text(
                  'Reject',
                  style: AppTypography.headlineSm.copyWith(
                    fontSize: 14,
                    color: const Color(0xFFDC2626),
                  ),
                ),
                onPressed: () => _handleReject(order),
              ),
            ),
            const SizedBox(width: 8),

            // Send to Coating (if isPainting == true)
            if (order.isPainting) ...[
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.recessedContainer,
                      foregroundColor: AppColors.textPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      side: const BorderSide(color: AppColors.borderNeutral),
                    ),
                    icon: const Icon(Icons.format_paint, size: 16, color: AppColors.brandCobalt),
                    label: Text(
                      'Coating Line',
                      style: AppTypography.headlineSm.copyWith(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    onPressed: () => _handleSendToCoating(order),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],

            // Approve & Complete Button
            Expanded(
              flex: order.isPainting ? 1 : 2,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.actionPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(
                    'Approve & Complete',
                    style: AppTypography.headlineSm.copyWith(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: () => _handleApproveAndComplete(order),
                ),
              ),
            ),
          ],
        );

      case SalesOrderStatus.painting:
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandCobalt,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.assignment_return, size: 18),
            label: Text(
              'Mark Returned from Painting',
              style: AppTypography.headlineSm.copyWith(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            onPressed: () => _handleReturnFromPainting(order),
          ),
        );

      case SalesOrderStatus.draft:
        return SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.actionPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.send, size: 18),
            label: Text(
              'Submit to Preparation',
              style: AppTypography.headlineSm.copyWith(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            onPressed: () => _handleSubmitToPreparation(order),
          ),
        );

      case SalesOrderStatus.completed:
        return Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.statusCompletedContainer,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.statusCompletedHairline),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: AppColors.statusCompletedLabel, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Order Complete & Dispatched (Stock Deducted)',
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.statusCompletedLabel,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );

      case SalesOrderStatus.cancelled:
        return Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.statusCancelledContainer,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.statusCancelledHairline),
          ),
          child: Center(
            child: Text(
              'Order Cancelled (Stock Released)',
              style: AppTypography.headlineSm.copyWith(
                color: AppColors.statusCancelledLabel,
                fontSize: 13,
              ),
            ),
          ),
        );
    }
  }
}
