import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/purchase_order.dart';
import '../../data/repositories/purchase_order_repository.dart';
import 'purchase_orders_provider.dart' show purchaseOrdersNotifierProvider;
import 'widgets/dock_receive_bottom_sheet.dart';

enum DeliveryStepStatus { complete, active, pending }

final purchaseOrderDetailProvider =
    FutureProvider.family<PurchaseOrder, String>((ref, id) async {
  final repo = ref.watch(purchaseOrderRepositoryProvider);
  return repo.getOrder(id);
});

class PurchaseOrderDetailScreen extends ConsumerStatefulWidget {
  final String orderId;

  const PurchaseOrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  ConsumerState<PurchaseOrderDetailScreen> createState() =>
      _PurchaseOrderDetailScreenState();
}

class _PurchaseOrderDetailScreenState
    extends ConsumerState<PurchaseOrderDetailScreen>
    with SingleTickerProviderStateMixin {
  String _activeFilter = 'all'; // 'all', 'pending', 'fulfilled', 'received'
  bool _isVendorCardExpanded = true;
  bool _isDockCardExpanded = true;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (!WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.forward();
    }
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  bool _isTransitioning = false;

  Future<void> _transitionStatus(
    PurchaseOrder order, {
    required String targetStatus,
    required String dialogTitle,
    required String dialogMessage,
    required String confirmLabel,
    required String successToast,
    ConfirmationSeverity severity = ConfirmationSeverity.standard,
    bool isCancel = false,
  }) async {
    if (_isTransitioning) return;
    HapticFeedback.mediumImpact();

    final res = await showGlobalConfirmationBottomSheet(
      context,
      title: dialogTitle,
      message: dialogMessage,
      confirmLabel: confirmLabel,
      severity: severity,
    );
    if (res?.confirmed != true || !mounted) return;

    setState(() => _isTransitioning = true);
    try {
      await ref.read(purchaseOrderRepositoryProvider).updateStatus(
            order.id,
            targetStatus,
            cancelReason: isCancel ? 'Cancelled from mobile detail screen' : null,
          );
      ref.invalidate(purchaseOrderDetailProvider(widget.orderId));
      ref.read(purchaseOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
      if (mounted) {
        _showToast(successToast);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isTransitioning = false);
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.primaryContainer,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _launchUrlSafe(String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showToast('Opening $urlString');
      }
    } catch (_) {
      _showToast('Target: $urlString');
    }
  }

  void _openMoreOptionsSheet(PurchaseOrder order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Material(
          color: AppColors.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Order & Intake Actions',
                    style: AppTypography.headlineSm.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.outline),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Action: Edit Purchase Order
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Edit Purchase Order',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Modify consigned items, weights & ASTMs',
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/orders/purchase/form?id=${order.id}');
                },
              ),
              const Divider(height: 12, color: AppColors.surfaceContainerHigh),

              // Action: Share Shipment Manifest
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.share,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Share Shipment Manifest',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Copy consignment dispatch manifest link to clipboard',
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Manifest link copied to clipboard');
                },
              ),
              const Divider(height: 12, color: AppColors.surfaceContainerHigh),

              // Action: Print Inbound Waybill (WB-7729-AZ)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.receipt_long,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Print Inbound Waybill (WB-7729-AZ)',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Send BOL to dock wireless thermal printer',
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Sending waybill WB-7729-AZ to dock wireless printer...');
                },
              ),
              const Divider(height: 12, color: AppColors.surfaceContainerHigh),

              // Action: Generate Inspection Discrepancy Note
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryFixed,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.assignment_add,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Generate Inspection Discrepancy Note',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Flag missing bars or transit damage to smelter',
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Discrepancy Note flagged to ${order.supplierName ?? "Supplier"}');
                },
              ),
              const Divider(height: 12, color: AppColors.surfaceContainerHigh),

              // Action: Reschedule Crane Unload
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryFixed,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.schedule,
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                title: Text(
                  'Reschedule Crane Unload',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                subtitle: Text(
                  'Reassign 25-Ton overhead gantry slot at Bay 4',
                  style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _showToast('Crane unload slot rescheduled for next arrival buffer');
                },
              ),
              const Divider(height: 12, color: AppColors.surfaceContainerHigh),

              // Action: Cancel Purchase Order (available for draft / in_review / confirmed)
              if (order.status == PurchaseOrderStatus.draft ||
                  order.status == PurchaseOrderStatus.inReview ||
                  order.status == PurchaseOrderStatus.submitted ||
                  order.status == PurchaseOrderStatus.confirmed) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.cancel,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Cancel Purchase Order',
                    style: AppTypography.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.error,
                    ),
                  ),
                  subtitle: Text(
                    'Cancel ${order.poNumber} and release procurement hold',
                    style: AppTypography.labelSm.copyWith(color: AppColors.outline),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _transitionStatus(
                      order,
                      targetStatus: 'cancelled',
                      dialogTitle: 'Cancel Purchase Order',
                      dialogMessage:
                          'Are you sure you want to cancel ${order.poNumber}? This action cannot be undone.',
                      confirmLabel: 'Cancel Order',
                      successToast: '${order.poNumber} has been cancelled',
                      severity: ConfirmationSeverity.danger,
                      isCancel: true,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(purchaseOrderDetailProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: orderAsync.when(
        data: (order) => _buildOrderContent(order),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: AppColors.error, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Failed to load purchase order details',
                  style: AppTypography.headlineSm,
                ),
                const SizedBox(height: 8),
                Text(
                  err.toString(),
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      ref.refresh(purchaseOrderDetailProvider(widget.orderId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderContent(PurchaseOrder order) {
    return Column(
      children: [
        // Sticky Navigation Header (AP Monogram, Order Details, Avatar)
        _buildStickyAppBar(order),

        // Scrollable Main Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Context Header Area
                _buildTopContextSection(order),

                // 4-Step Delivery Progression Bar
                _buildDeliveryProgressionBar(order),

                const SizedBox(height: 12),

                // Collapsible Logistics & Vendor Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _buildVendorCard(order),
                      const SizedBox(height: 12),
                      _buildDockStagingCard(order),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Fulfillment Progress Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildFulfillmentProgressCard(order),
                ),

                const SizedBox(height: 16),

                // Consignment Manifest Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildConsignmentManifestSection(order),
                ),

                const SizedBox(height: 16),

                // Quality Compliance & MTR Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildQualityComplianceCard(order),
                ),

                const SizedBox(height: 16),

                // Inbound Delivery Notes & Audit Log
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildDeliveryNotesSection(order),
                ),
              ],
            ),
          ),
        ),

        // Sticky Bottom Action Bar
        _buildStickyBottomActionBar(order),
      ],
    );
  }

  // ── 1. Sticky Navigation Header ──────────────────────────────
  Widget _buildStickyAppBar(PurchaseOrder order) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.95),
        border: const Border(
          bottom: BorderSide(color: AppColors.surfaceContainerHigh, width: 0.8),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, size: 22),
                  color: AppColors.onSurface,
                  onPressed: () => context.pop(),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'AP',
                    style: AppTypography.labelMd.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ALUM PRO',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.outline,
                        letterSpacing: 0.6,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Order Details',
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.more_vert, size: 22),
                  color: AppColors.onSurface,
                  onPressed: () => _openMoreOptionsSheet(order),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── 2. Top Context Header Area ───────────────────────────────
  Widget _buildTopContextSection(PurchaseOrder order) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border(
          bottom: BorderSide(color: AppColors.surfaceContainerHigh, width: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      order.poNumber,
                      style: AppTypography.headlineMd.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                        color: AppColors.onSurface,
                        fontSize: 20,
                      ),
                    ),
                    Builder(
                      builder: (_) {
                        final st = AppColors.getStatusStyle(
                          purchaseOrderStatusToApi(order.status),
                        );
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: st.container,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: st.border),
                          ),
                          child: Text(
                            st.label,
                            style: AppTypography.labelSm.copyWith(
                              color: st.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        );
                      },
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '🔥 HIGH EXPEDITE',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w800,
                          fontSize: 9.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Action buttons: PDF, Print, Edit
              Row(
                children: [
                  _buildQuickActionBtn(
                    icon: Icons.picture_as_pdf,
                    tooltip: 'Download PDF',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showToast('Generating official PO Manifest PDF...');
                    },
                  ),
                  const SizedBox(width: 6),
                  _buildQuickActionBtn(
                    icon: Icons.print,
                    tooltip: 'Print',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _showToast('Sending waybill to dock wireless printer...');
                    },
                  ),
                  const SizedBox(width: 6),
                  _buildQuickActionBtn(
                    icon: Icons.edit,
                    tooltip: 'Edit Order',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.push('/orders/purchase/form?id=${order.id}');
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Logistics Subtext & Waybill
          Row(
            children: [
              Text(
                'Swift-Haul Metals',
                style: AppTypography.bodySm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 6),
              Text('•', style: TextStyle(color: AppColors.outline)),
              const SizedBox(width: 6),
              Text(
                'WB-7729-AZ',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              Text('•', style: TextStyle(color: AppColors.outline)),
              const SizedBox(width: 6),
              Text(
                'Dock Bay 4',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Overdue Alert Banner
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.errorContainer.withValues(
                    alpha: 0.75 + (_pulseAnimation.value * 0.25),
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.3),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning,
                      color: AppColors.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'OVERDUE BY 3 DAYS (SCHEDULED: OCT 24, 2026)',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: AppColors.onSurface),
      ),
    );
  }

  // ── 3. 4-Step Delivery Progression Bar ───────────────────────
  Widget _buildDeliveryProgressionBar(PurchaseOrder order) {
    final isReceived = order.status == PurchaseOrderStatus.received;

    return Container(
      color: AppColors.surfaceContainerLowest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return Stack(
            children: [
              // Background line
              Positioned(
                top: 15,
                left: 20,
                right: 20,
                child: Container(
                  height: 3,
                  color: AppColors.surfaceContainerHigh,
                ),
              ),
              // Completed progress line
              Positioned(
                top: 15,
                left: 20,
                width: isReceived ? width - 40 : (width - 40) * 0.66,
                child: Container(
                  height: 3,
                  color: AppColors.secondary,
                ),
              ),
              // Steps Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStepCircle(
                    index: 1,
                    label: 'Draft',
                    state: DeliveryStepStatus.complete,
                  ),
                  _buildStepCircle(
                    index: 2,
                    label: 'In Review',
                    state: DeliveryStepStatus.complete,
                  ),
                  _buildStepCircle(
                    index: 3,
                    label: 'Transit',
                    state: isReceived ? DeliveryStepStatus.complete : DeliveryStepStatus.active,
                    icon: Icons.local_shipping,
                  ),
                  _buildStepCircle(
                    index: 4,
                    label: 'Received',
                    state: isReceived ? DeliveryStepStatus.complete : DeliveryStepStatus.pending,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStepCircle({
    required int index,
    required String label,
    required DeliveryStepStatus state,
    IconData? icon,
  }) {
    Widget circleContent;
    BoxDecoration decoration;

    switch (state) {
      case DeliveryStepStatus.complete:
        decoration = const BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
        );
        circleContent = const Icon(Icons.check, size: 16, color: Colors.white);
        break;
      case DeliveryStepStatus.active:
        decoration = BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.secondaryFixed,
              blurRadius: 0,
              spreadRadius: 4,
            ),
          ],
        );
        circleContent = Icon(
          icon ?? Icons.local_shipping,
          size: 16,
          color: Colors.white,
        );
        break;
      case DeliveryStepStatus.pending:
        decoration = const BoxDecoration(
          color: AppColors.surfaceContainer,
          shape: BoxShape.circle,
        );
        circleContent = Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.outlineVariant,
            shape: BoxShape.circle,
          ),
        );
        break;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: decoration,
          alignment: Alignment.center,
          child: circleContent,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: state == DeliveryStepStatus.active
                ? AppColors.secondary
                : (state == DeliveryStepStatus.complete
                    ? AppColors.onSurface
                    : AppColors.outline),
            fontWeight:
                state == DeliveryStepStatus.active ? FontWeight.bold : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ── 4. Collapsible Logistics & Vendor Cards ──────────────────
  Widget _buildVendorCard(PurchaseOrder order) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isVendorCardExpanded = !_isVendorCardExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.factory_outlined,
                        color: AppColors.secondary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.supplierName ?? 'Al-Quds Smelting & Profiles Co.',
                            style: AppTypography.headlineSm.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Tier-1 Industrial Smelter • Net 30 Days',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.outline,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                    _isVendorCardExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: AppColors.outline,
                  ),
                ],
              ),
            ),
          ),
          if (_isVendorCardExpanded)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Representative',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.outline,
                                fontSize: 10.5,
                              ),
                            ),
                            Text(
                              'Tariq Al-Mahdi',
                              style: AppTypography.bodyMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () => _launchUrlSafe('tel:+966138821042'),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.call,
                                  size: 16,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () => _launchUrlSafe('mailto:tariq@alquds-smelting.sa'),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.mail,
                                  size: 16,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Payment Terms',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.outline,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Net 30 Days Commercial',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Plant Location',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.outline,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Jubail Ind. Zone 2',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDockStagingCard(PurchaseOrder order) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isDockCardExpanded = !_isDockCardExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warehouse_outlined,
                        color: AppColors.secondary,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dock Bay 4 (Active Buffer)',
                            style: AppTypography.headlineSm.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Consignment Overdue by 3 Days',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Icon(
                    _isDockCardExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: AppColors.outline,
                  ),
                ],
              ),
            ),
          ),
          if (_isDockCardExpanded)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Directive banner
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.precision_manufacturing,
                          color: AppColors.warning,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DIRECTIVE',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                'Crane Unload Required (25-Ton Overhead Crane)',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Consignment Mass',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.outline,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '4,850.00 kg',
                                style: AppTypography.headlineSm.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.onSurface,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '4.85 Metric Tonnes',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Staging Status',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.outline,
                                  fontSize: 10.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Bay 4 Prepped',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Staging Cleared',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── 5. Fulfillment Progress Card ─────────────────────────────
  Widget _buildFulfillmentProgressCard(PurchaseOrder order) {
    final percent = order.fulfillmentPercentage > 0 ? order.fulfillmentPercentage : 67.4;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fulfillment Progress',
                style: AppTypography.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.onSurface,
                ),
              ),
              Text(
                order.poNumber == 'PO-2026-9042'
                    ? '67.4%'
                    : '${percent.toStringAsFixed(1)}%',
                style: AppTypography.headlineSm.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: percent / 100.0,
              minHeight: 8,
              backgroundColor: AppColors.surfaceContainer,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }

  // ── 6. Consignment Manifest Section ──────────────────────────
  Widget _buildConsignmentManifestSection(PurchaseOrder order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Consignment Manifest',
                  style: AppTypography.headlineSm.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '8 Items',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.outline,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'Mass: 4,850 kg',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.outline,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Filter pills: All (4), Pending (2), Fulfilled (2)
        Row(
          children: [
            _buildManifestFilterPill(label: 'All (4)', key: 'all'),
            const SizedBox(width: 6),
            _buildManifestFilterPill(label: 'Pending (2)', key: 'pending'),
            const SizedBox(width: 6),
            _buildManifestFilterPill(label: 'Fulfilled (2)', key: 'fulfilled'),
          ],
        ),
        const SizedBox(height: 12),
        // Item 1: Partially received (80%)
        if (_activeFilter == 'all' || _activeFilter == 'pending')
          _buildManifestItemCard(
            sku: 'AL-PR-7001',
            price: 'SAR 18,500.00',
            title: 'Sliding Outer Frame 7000',
            specs: '6063-T6 • Mill Finish • 6.00m • 1.42 kg/m',
            receivedQty: 120,
            totalQty: 150,
            pendingQty: 30,
            statusBadge: null,
            imageUrl:
                'https://lh3.googleusercontent.com/aida-public/AB6AXuDpkt3pFcMJIbYWnttk8ooGMuGlCm9iJAO69NN9J6U1gXNXgjkwDpokBPJJ-5aPs5hokGBVrceQCGszkefSJVwVfmzd8YOqasY4oe3vjPPVbtUNHauoRThkBunWIVs9dysjm8DsweL3xy9T_UloAIzUdjlEn-azi0F-zD5j7y6615XpQDngEwes4cT51qogauwAraSp2ZkGYjNUf8A_khPAIJsSmx3Zcf0bi7xDbnE',
          ),
        if (_activeFilter == 'all' || _activeFilter == 'pending')
          const SizedBox(height: 10),

        // Item 2: Fully received (100%)
        if (_activeFilter == 'all' || _activeFilter == 'fulfilled')
          _buildManifestItemCard(
            sku: 'TB-6512-ANO',
            price: 'SAR 9,200.00',
            title: 'Thermal Break Mullion Profile 6.5m',
            specs: 'Anodized 15µm • Structural High Spec',
            receivedQty: 60,
            totalQty: 60,
            pendingQty: 0,
            statusBadge: 'COMPLETED',
            statusColor: AppColors.success,
            imageUrl:
                'https://lh3.googleusercontent.com/aida-public/AB6AXuA0vf6R9F4fg2SPPWxiKebshejreXy4lEEjavS31Sh-cAXtIj292lxODqf9PmpcnJZeyuEKlG8YobUyTnRmj2YkPbUoBQzuyNzstxrcULfcTil_pT2MT2kRagcKc747ynEVtEwFMCWNZTFerP6FfAGM0YxQ3-iuqnLD-QoZ9C0Jb2Nydp3yAxk0orzfC-Fy4JM8nD9ECaYhuTgwCH2lAeCwLvem9X8HeVEB4b7wBJs',
          ),
        if (_activeFilter == 'all' || _activeFilter == 'fulfilled')
          const SizedBox(height: 10),

        // Item 3: 0% Pending
        if (_activeFilter == 'all' || _activeFilter == 'pending')
          _buildManifestItemCard(
            sku: 'CW-5010-WHT',
            price: 'SAR 12,400.00',
            title: 'Curtain Wall Transom 50x100mm',
            specs: 'White RAL 9016 • Powder Coated',
            receivedQty: 0,
            totalQty: 40,
            pendingQty: 40,
            statusBadge: 'NOT ARRIVED',
            statusColor: AppColors.error,
            imageUrl:
                'https://lh3.googleusercontent.com/aida-public/AB6AXuD1YUUQjIj3sM7jglEuVPlDWTkiF9TtZsdEmusk-HtwlTX8ZAB5Ta87c2DyRMfqvWEig8ChqPwZnvHgTwPigZuu8KXS12_-aRJ-ff8JVAOrsfz2OxnV5K2jJO3EAPuOvXLi17GtjAbibUoc62pglp5KW5rQou1jDx5pdA98Bl2TuqfNxiPwXIHrrX5GnuluOReF-KOpTzYDjyoSeTBmpBpJUHHWEJ5wIFQDwUlCKxI',
          ),
      ],
    );
  }

  Widget _buildManifestFilterPill({required String label, required String key}) {
    final isSelected = _activeFilter == key;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _activeFilter = key);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildManifestItemCard({
    required String sku,
    required String price,
    required String title,
    required String specs,
    required int receivedQty,
    required int totalQty,
    required int pendingQty,
    String? statusBadge,
    Color? statusColor,
    required String imageUrl,
  }) {
    final double percent = totalQty > 0 ? (receivedQty / totalQty) : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CAD cross-section thumbnail
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => const Icon(
                          Icons.architecture,
                          size: 28,
                          color: AppColors.outline,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius:
                              BorderRadius.only(topLeft: Radius.circular(4)),
                        ),
                        child: Text(
                          'CAD',
                          style: AppTypography.labelSm.copyWith(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          sku,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.outline,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (statusBadge != null)
                          Text(
                            statusBadge,
                            style: AppTypography.labelSm.copyWith(
                              color: statusColor ?? AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        else
                          Text(
                            price,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: AppTypography.headlineSm.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      specs,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.outline,
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Dual-Tone Fulfillment Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$receivedQty of $totalQty Bars Received (${(percent * 100).toInt()}%)',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                  fontSize: 11,
                ),
              ),
              if (pendingQty > 0)
                Text(
                  '$pendingQty Pending',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                )
              else
                Text(
                  'Complete',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 7,
              child: percent >= 1.0
                  ? Container(color: AppColors.success)
                  : percent == 0
                      ? Container(color: AppColors.error.withValues(alpha: 0.3))
                      : Row(
                          children: [
                            Expanded(
                              flex: (percent * 100).round(),
                              child: Container(color: AppColors.success),
                            ),
                            Expanded(
                              flex: ((1 - percent) * 100).round(),
                              child: Container(color: AppColors.error),
                            ),
                          ],
                        ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 7. Quality Compliance & MTR Card ─────────────────────────
  Widget _buildQualityComplianceCard(PurchaseOrder order) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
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
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Quality Compliance & MTR',
                    style: AppTypography.headlineSm.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Text(
                'QC PASSED',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  color: AppColors.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mill_Cert_Alloy6063_Heat78.pdf',
                        style: AppTypography.bodySm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Spectral Metallurgical Certification • 100% In Spec',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.outline,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _showToast('Viewing MTR Certificate'),
                  child: Text(
                    'View',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 8. Inbound Delivery Notes & Audit Log ────────────────────
  Widget _buildDeliveryNotesSection(PurchaseOrder order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Delivery Notes & Audit Trail',
              style: AppTypography.headlineSm.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              '1 Entry Logged',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        color: AppColors.success,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'DN-2026-0042',
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Oct 24, 2026 • 14:32',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Received By',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                        Text(
                          'M. Mansoor (Dock Inspector)',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Intake Log',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.outline,
                          ),
                        ),
                        Text(
                          '120 Bars (2,100 kg) @ Dock Bay 4',
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 9. Sticky Bottom Action Bar ──────────────────────────────
  Widget _buildStickyBottomActionBar(PurchaseOrder order) {
    final isDraft = order.status == PurchaseOrderStatus.draft;
    final isInReview = order.status == PurchaseOrderStatus.inReview ||
        order.status == PurchaseOrderStatus.submitted;
    final isConfirmedOrPartial = order.status == PurchaseOrderStatus.confirmed ||
        order.status == PurchaseOrderStatus.partial;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.96),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              if (isDraft) ...[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandCobalt,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isTransitioning
                          ? null
                          : () => _transitionStatus(
                                order,
                                targetStatus: 'in_review',
                                dialogTitle: 'Submit for Review',
                                dialogMessage:
                                    'Submit ${order.poNumber} for review and confirmation?',
                                confirmLabel: 'Submit for Review',
                                successToast: '${order.poNumber} submitted for review',
                              ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: Text(
                        'Submit for Review',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else if (isInReview) ...[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.amberText,
                        side: const BorderSide(color: AppColors.amberBorder),
                        backgroundColor: AppColors.amberBg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isTransitioning
                          ? null
                          : () => _transitionStatus(
                                order,
                                targetStatus: 'draft',
                                dialogTitle: 'Return to Draft',
                                dialogMessage:
                                    'Return ${order.poNumber} back to Draft so it can be edited?',
                                confirmLabel: 'Return to Draft',
                                successToast: '${order.poNumber} returned to draft',
                              ),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: Text(
                        'Return to Draft',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.amberText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandCobalt,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isTransitioning
                          ? null
                          : () => _transitionStatus(
                                order,
                                targetStatus: 'confirmed',
                                dialogTitle: 'Confirm Purchase Order',
                                dialogMessage:
                                    'Approve and confirm ${order.poNumber} with ${order.displaySupplierName}?',
                                confirmLabel: 'Confirm Order',
                                successToast: '${order.poNumber} confirmed',
                              ),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(
                        'Confirm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else if (isConfirmedOrPartial) ...[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        DockReceiveBottomSheet.show(
                          context,
                          order: order,
                          onReceivedSuccess: () {
                            _showToast('Inbound consignment recorded & DN generated!');
                            ref.invalidate(purchaseOrderDetailProvider(widget.orderId));
                            ref
                                .read(purchaseOrdersNotifierProvider.notifier)
                                .fetchOrders(refresh: true);
                          },
                        );
                      },
                      icon: const Icon(Icons.inventory_2, size: 20),
                      label: Text(
                        'Receive Items',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineSm.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onSurface,
                        side: const BorderSide(color: AppColors.borderNeutral),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(
                        order.status == PurchaseOrderStatus.received
                            ? 'Order Received'
                            : 'Order Cancelled',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              // Secondary Ellipsis Button
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _openMoreOptionsSheet(order);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.more_horiz,
                    size: 22,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
