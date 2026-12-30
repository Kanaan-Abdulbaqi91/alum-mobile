import 'dart:ui';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/purchase_order.dart';
import '../../data/models/supplier.dart';
import '../../data/models/inventory_item.dart';
import '../../data/repositories/alert_repository.dart';
import '../../data/repositories/purchase_order_repository.dart';
import '../../data/repositories/supplier_repository.dart';
import '../inventory/data/repositories/inventory_repository.dart';
import 'purchase_order_form_provider.dart';
import 'widgets/material_catalog_bottom_sheet.dart';
import 'widgets/shortage_order_summary_bottom_sheet.dart';
import 'widgets/supplier_search_bottom_sheet.dart';

class CreatePurchaseOrderScreen extends StatelessWidget {
  final String? orderId;
  final String? itemId;
  final String? supplierId;
  final String? fromAlerts;
  final double? initialQty;

  const CreatePurchaseOrderScreen({
    super.key,
    this.orderId,
    this.itemId,
    this.supplierId,
    this.fromAlerts,
    this.initialQty,
  });

  @override
  Widget build(BuildContext context) {
    return PurchaseOrderFormScreen(
      orderId: orderId,
      itemId: itemId,
      supplierId: supplierId,
      fromAlerts: fromAlerts,
      initialQty: initialQty,
    );
  }
}

class PurchaseOrderFormScreen extends ConsumerStatefulWidget {
  final String? orderId;
  final String? itemId;
  final String? supplierId;
  final String? fromAlerts;
  final double? initialQty;

  const PurchaseOrderFormScreen({
    super.key,
    this.orderId,
    this.itemId,
    this.supplierId,
    this.fromAlerts,
    this.initialQty,
  });

  @override
  ConsumerState<PurchaseOrderFormScreen> createState() =>
      _PurchaseOrderFormScreenState();
}

class _PurchaseOrderFormScreenState
    extends ConsumerState<PurchaseOrderFormScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.orderId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(purchaseOrderFormProvider.notifier)
            .initializeForEdit(widget.orderId!);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.supplierId != null && widget.supplierId!.isNotEmpty) {
          _handleInitialSupplierId(widget.supplierId!);
        }
        if (widget.fromAlerts != null && widget.fromAlerts!.isNotEmpty) {
          _handleInitialFromAlerts(widget.fromAlerts!);
        } else if (widget.itemId != null && widget.itemId!.isNotEmpty) {
          _handleInitialItemId(widget.itemId!, initialQty: widget.initialQty);
        }
      });
    }
  }

  Future<void> _handleInitialSupplierId(String supplierId) async {
    try {
      final supplier = await ref.read(supplierRepositoryProvider).getSupplier(supplierId);
      if (mounted) {
        ref.read(purchaseOrderFormProvider.notifier).setSupplier(supplier);
      }
    } catch (_) {}
  }

  Future<void> _handleInitialFromAlerts(String mode) async {
    try {
      final severity = mode == 'critical' ? 'critical' : null;
      final alerts = await ref.read(alertRepositoryProvider).getAlerts(severity: severity);
      if (!mounted) return;
      final notifier = ref.read(purchaseOrderFormProvider.notifier);
      for (final alert in alerts) {
        final deficit = (alert.threshold - alert.quantity).clamp(1.0, 999999.0);
        notifier.addItem(
          InventoryItem(
            id: alert.id,
            code: alert.itemCode,
            nameEn: alert.itemName,
            nameAr: alert.nameAr ?? '',
            nameHe: alert.nameHe ?? '',
            location: alert.location,
            system: alert.system,
            group: '',
            quantity: alert.quantity,
            lowStockThreshold: alert.threshold,
          ),
          requestedQty: deficit,
        );
      }
    } catch (_) {}
  }

  Future<void> _handleInitialItemId(String itemId, {double? initialQty}) async {
    final notifier = ref.read(purchaseOrderFormProvider.notifier);
    try {
      final realItem = await ref.read(inventoryRepositoryProvider).getItemById(itemId);
      if (realItem != null && mounted) {
        final computedDeficit =
            ((realItem.lowStockThreshold ?? 50.0) - realItem.quantity).clamp(1.0, 999999.0);
        final requestedQty = (initialQty != null && initialQty > 0) ? initialQty : computedDeficit;
        notifier.addItem(
          InventoryItem(
            id: realItem.id,
            code: realItem.effectiveCode,
            nameEn: realItem.nameEn ?? realItem.effectiveCode,
            nameAr: realItem.nameAr ?? '',
            nameHe: realItem.nameHe ?? '',
            location: realItem.location?.name ?? '',
            system: realItem.system?.name ?? '',
            group: realItem.group?.name ?? '',
            height: realItem.height ?? 6.0,
            quantity: realItem.quantity,
            lowStockThreshold: realItem.lowStockThreshold ?? 0.0,
          ),
          requestedQty: requestedQty,
        );
        // Auto-select last supplier used for this item if none already chosen
        if (widget.supplierId == null) {
          final lastSupplierId = await ref
              .read(purchaseOrderRepositoryProvider)
              .getLastSupplierIdForItem(itemId);
          if (lastSupplierId != null && mounted) {
            await _handleInitialSupplierId(lastSupplierId);
          }
        }
        return;
      }
    } catch (_) {}

    // Offline/test fallback
    final String code;
    final String nameEn;
    final double qty;
    if (itemId.contains('cleats') || itemId.contains('KLIL') || itemId.contains('9000')) {
      code = 'KLIL-CLT-9000';
      nameEn = 'Heavy Duty Corner Cleats (Klil 9000 & 9200)';
      qty = 50.0;
    } else if (itemId.contains('6063') || itemId.contains('ingot') || itemId.contains('INGOT')) {
      code = 'ALB-6063-INGOT';
      nameEn = '6063 Ingot Billets (7in Diameter)';
      qty = 38.0;
    } else {
      code = 'ALB-TB-S65';
      nameEn = 'Thermal Break Sliding Sash Profile';
      qty = 50.0;
    }

    final fallbackItem = InventoryItem(
      id: itemId,
      code: code,
      nameEn: nameEn,
      location: 'Warehouse Bay A-12',
      system: 'Extrusion Feed',
      group: 'Raw Billets',
      height: 6.50,
      quantity: 112.0,
      lowStockThreshold: 150.0,
    );
    notifier.addItem(
      fallbackItem,
      requestedQty: (initialQty != null && initialQty > 0) ? initialQty : qty,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final state = ref.read(purchaseOrderFormProvider);
    if (!state.isDraftSaved && state.items.isNotEmpty) {
      final result = await showGlobalConfirmationBottomSheet(
        context,
        title: 'Discard Purchase Order?',
        message:
            'You have unsaved changes in this purchase order wizard. Are you sure you want to discard this order or keep editing?',
        auditTag: 'PO-DRAFT-DISCARD',
        confirmLabel: 'Discard Order',
        cancelLabel: 'Keep Editing',
        severity: ConfirmationSeverity.danger,
        icon: Icons.delete_outline,
      );
      return result?.confirmed ?? false;
    }
    return true;
  }

  void _showDatePicker(DateTime current) async {
    final now = DateTime.now();
    final minLeadDate = now.add(const Duration(days: 14));
    final initial = current.isBefore(minLeadDate) ? minLeadDate : current;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandPrimary,
              onPrimary: Colors.white,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      ref.read(purchaseOrderFormProvider.notifier).setExpectedArrivalDate(picked);
    }
  }

  void _openSupplierSelector(Supplier? current) {
    SupplierSearchBottomSheet.show(
      context,
      selectedSupplier: current,
      onSupplierSelected: (s) {
        ref.read(purchaseOrderFormProvider.notifier).setSupplier(s);
      },
    );
  }

  void _openItemSearch() {
    MaterialCatalogBottomSheet.show(
      context,
      onItemAdded: (item, defaultQty, packaging, directiveNote, profileType) {
        ref.read(purchaseOrderFormProvider.notifier).addItem(
              item,
              requestedQty: defaultQty,
              packaging: packaging,
              directiveNote: directiveNote,
              profileType: profileType,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Added ${item.nameEn.isNotEmpty ? item.nameEn : item.code} to order'),
            backgroundColor: AppColors.brandDark,
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  void _showQuantityEditDialog(int index, double currentQty, String unit) {
    final controller =
        TextEditingController(text: currentQty.toInt().toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Quantity ($unit)', style: AppTypography.headlineSm),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Quantity in $unit',
            suffixText: unit,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onSubmitted: (val) {
            final parsed = double.tryParse(val);
            if (parsed != null && parsed > 0) {
              ref
                  .read(purchaseOrderFormProvider.notifier)
                  .updateItemQuantity(index, parsed);
            }
            Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final parsed = double.tryParse(controller.text);
              if (parsed != null && parsed > 0) {
                ref
                    .read(purchaseOrderFormProvider.notifier)
                    .updateItemQuantity(index, parsed);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseOrderFormProvider);
    final notifier = ref.read(purchaseOrderFormProvider.notifier);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasBackground,
        body: Stack(
          children: [
            // Main Scrolling Body
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 88, bottom: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Stepper & Progress Section
                    _buildStepperSection(state, notifier),

                    const SizedBox(height: 12),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Edit Mode vs Wizard Steps
                          if (state.isEditMode) ...[
                            // 1. Supplier & Dispatch Card (Interactive Accordion)
                            _buildEditSupplierAccordion(state),
                            const SizedBox(height: 16),

                            // 2. Consigned Line Items Header & Cargo Line Cards
                            _buildEditConsignedLineItems(state, notifier),
                            const SizedBox(height: 16),

                            // 3. ASTM & Total Tonnage Quality Banner
                            _buildEditAstmBanner(state),
                          ] else ...[
                            // Step 1: Configure Order
                            if (state.currentStep == 1) ...[
                              // 2. Contextual Low Stock Resolution Alert Card
                              if (state.showShortageAlert)
                                _buildShortageAlertCard(state, notifier),

                              if (state.showShortageAlert)
                                const SizedBox(height: 16),

                              // 3. Commercial Directives Card
                              _buildCommercialDirectivesCard(state, notifier),

                              const SizedBox(height: 20),

                              // 4. Line Items Section & Extrusion Builder
                              _buildLineItemsSection(state, notifier),

                              const SizedBox(height: 20),

                              // 5. Lot Aggregation & Billet Mass Summary Card
                              _buildLotAggregationCard(state),
                            ],

                            // Step 2: Weights & Tolerances
                            if (state.currentStep == 2)
                              _buildWeightsStepContent(state, notifier),

                            // Step 3: Review & Transmit
                            if (state.currentStep == 3)
                              _buildReviewStepContent(state, notifier),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pinned Glassmorphism App Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildPinnedAppBar(context, state),
            ),

            // Sticky Bottom Execution Drawer
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildStickyBottomDrawer(context, state, notifier),
            ),
          ],
        ),
      ),
    );
  }

  // ── 1. App Bar ───────────────────────────────────────────────
  Widget _buildPinnedAppBar(BuildContext context, PurchaseOrderFormState state) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.canvasBackground.withValues(alpha: 0.85),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button (44x44 Touch Target) and Title Group
                  Expanded(
                    child: Row(
                      children: [
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              final shouldPop = await _onWillPop();
                              if (shouldPop && context.mounted) {
                                context.pop();
                              }
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.arrow_back,
                                color: AppColors.textPrimary,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Title Group
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      state.isEditMode
                                          ? 'Edit Purchase Order'
                                          : 'New Purchase Order',
                                      style: AppTypography.headlineSm.copyWith(
                                        color: AppColors.textPrimary,
                                        height: 1.1,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      state.isEditMode
                                          ? (state.editOrderNumber ?? 'PO-2026-0042')
                                          : 'PLANT 04 RIYADH',
                                      style: AppTypography.labelSm.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 10,
                                        letterSpacing: 0.6,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.isEditMode
                                    ? 'ALUM PRO'
                                    : 'PO WIZARD · STEP ${state.currentStep} OF 3',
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
                  ),

                  // Trailing Actions (more_vert & User Avatar)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.more_vert, size: 20),
                        color: AppColors.textSecondary,
                        onPressed: () {
                          _showQuickActionSheet(context);
                        },
                        tooltip: 'Context options',
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppColors.brandDark,
                          shape: BoxShape.circle,
                        ),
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
          ),
        ),
      ),
    );
  }

  void _showQuickActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: AppColors.brandPrimary),
                title: const Text('Export Order Spec PDF'),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generating PO Spec PDF...')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh, color: AppColors.textSecondary),
                title: const Text('Reset Line Items to Shortage'),
                onTap: () {
                  Navigator.pop(ctx);
                  ref.invalidate(purchaseOrderFormProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Stepper Navigation & Progress Bar ────────────────────────
  Widget _buildStepperSection(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    if (state.isEditMode) {
      return _buildEditStepperSection(state);
    }
    return Container(
      color: AppColors.canvasBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step Pills Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStepPill(
                  stepNum: 1,
                  label: 'Configure',
                  isActive: state.currentStep == 1,
                  isPassed: state.currentStep > 1,
                  onTap: () => notifier.setStep(1),
                ),
                _buildStepDivider(),
                _buildStepPill(
                  stepNum: 2,
                  label: 'Weights',
                  isActive: state.currentStep == 2,
                  isPassed: state.currentStep > 2,
                  onTap: () => notifier.setStep(2),
                ),
                _buildStepDivider(),
                _buildStepPill(
                  stepNum: 3,
                  label: 'Review',
                  isActive: state.currentStep == 3,
                  isPassed: state.currentStep > 3,
                  onTap: () => notifier.setStep(3),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Active Step Title & Linear Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  state.stepTitle,
                  style: AppTypography.headlineSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                state.progressPercentageLabel,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Continuous 6px rounded progress track
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: constraints.maxWidth * state.progressPercentage,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.brandPrimary,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPill({
    required int stepNum,
    required String label,
    required bool isActive,
    required bool isPassed,
    required VoidCallback onTap,
  }) {
    final bg = isActive
        ? AppColors.brandDark
        : (isPassed ? AppColors.surfaceContainer : AppColors.surfaceContainerLow);
    final fg = isActive
        ? Colors.white
        : (isPassed ? AppColors.brandPrimary : AppColors.textSecondary);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(9999),
          boxShadow: isActive
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.white
                    : (isPassed ? AppColors.brandPrimary : AppColors.outlineVariant.withValues(alpha: 0.5)),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$stepNum',
                style: TextStyle(
                  color: isActive ? AppColors.brandDark : (isPassed ? Colors.white : AppColors.textSecondary),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelSm.copyWith(
                color: fg,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepDivider() {
    return Container(
      width: 12,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: AppColors.surfaceContainer,
    );
  }

  // ── 2. Contextual Low Stock Resolution Alert Card ─────────────
  Widget _buildShortageAlertCard(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 4px Amber Vertical Stripe
            Container(
              width: 4,
              color: AppColors.forgeAmber,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Emergency Icon (28x28 in soft container)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.emergency,
                        color: AppColors.forgeAmber,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Alert Text Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'LOW STOCK RESOLUTION',
                                style: AppTypography.labelSm.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  state.shortageSku,
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.35,
                              ),
                              children: [
                                const TextSpan(text: 'Pre-filled from shortage: '),
                                TextSpan(
                                  text: '${state.shortageRequiredPcs} pcs',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const TextSpan(text: ' needed for backorder '),
                                TextSpan(
                                  text: state.shortageBackorderSo,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.brandPrimary,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      ShortageOrderSummaryBottomSheet.show(
                                        context,
                                        orderNumber: state.shortageBackorderSo,
                                        sku: state.shortageSku,
                                        requiredQuantity: state.shortageRequiredPcs,
                                        standardLotQuantity: state.shortageAdjustedLot,
                                      );
                                    },
                                ),
                                const TextSpan(text: '. Auto-adjusted to '),
                                TextSpan(
                                  text: '${state.shortageAdjustedLot} pcs',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const TextSpan(text: ' standard mill billet lot.'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Dismiss Button
                    IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      color: AppColors.textSecondary,
                      onPressed: () => notifier.dismissShortageAlert(),
                      tooltip: 'Dismiss alert',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Commercial Directives & Supplier Card ───────────────────
  Widget _buildCommercialDirectivesCard(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    final dateFormat = DateFormat('yyyy-MM-dd');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row: Section Title & Urgent Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'COMMERCIAL DIRECTIVES',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSm.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: InkWell(
                  onTap: () => notifier.toggleUrgent(),
                  borderRadius: BorderRadius.circular(9999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: state.isUrgentMillRun
                          ? AppColors.roseBg
                          : AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: state.isUrgentMillRun
                                ? AppColors.industrialRose
                                : AppColors.textSecondary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Urgent Mill Run',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: state.isUrgentMillRun
                                  ? AppColors.industrialRose
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Verified Supplier Container (#F3F3FA)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Leading Icon in Soft Blue Box (36x36)
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.corporate_fare,
                    color: AppColors.brandPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),

                // Center Supplier Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              state.supplier?.companyName ?? 'Emirates Extrusions LLC',
                              style: AppTypography.headlineSm.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified,
                            color: AppColors.brandPrimary,
                            size: 16,
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${state.supplier?.location ?? "Sharjah Ind. Zone 2"} · ${state.supplier?.certifications ?? "ISO 9001/14001"}',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Trailing Switch Button (32x32)
                IconButton(
                  icon: const Icon(Icons.cached, size: 18),
                  color: AppColors.textSecondary,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  onPressed: () => _openSupplierSelector(state.supplier),
                  tooltip: 'Switch supplier',
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Commercial Metadata Grid (2 Columns)
          Row(
            children: [
              // Column 1: Assigned Lead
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
                        'Assigned Lead',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.assignedLead,
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        state.procNumber,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Column 2: Expected Arrival
              Expanded(
                child: InkWell(
                  onTap: () => _showDatePicker(state.expectedArrivalDate),
                  borderRadius: BorderRadius.circular(8),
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
                          'Expected Arrival',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dateFormat.format(state.expectedArrivalDate),
                          style: AppTypography.labelMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '14-Day Mill SLA',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Delivery Directives Accordion (Collapsible)
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => notifier.toggleDockNotes(),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_shipping,
                                color: AppColors.brandPrimary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Delivery Directives & Dock Notes',
                                  style: AppTypography.bodyMd.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          state.isDockNotesExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),

                if (state.isDockNotesExpanded) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 12, right: 12, bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.forklift, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTypography.bodySm.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                  children: [
                                    const TextSpan(text: 'Unloading Bay: '),
                                    TextSpan(
                                      text: state.unloadingBay,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.inventory_2, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Packaging: ${state.packagingDirective}',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. Line Items Section & Extrusion Builder ─────────────────
  Widget _buildLineItemsSection(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'Line Items',
                      style: AppTypography.headlineSm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      '${state.items.length} items',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // "+ Add Item" Dark Pill Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
              ),
              onPressed: _openItemSearch,
              icon: const Icon(Icons.add, size: 16),
              label: Text('Add Item', style: AppTypography.labelSm.copyWith(color: Colors.white)),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Line Item Cards List
        if (state.items.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
            ),
            alignment: Alignment.center,
            child: Column(
              children: [
                const Icon(Icons.playlist_add, size: 36, color: AppColors.textSecondary),
                const SizedBox(height: 8),
                Text('No line items added', style: AppTypography.bodyMd),
                const SizedBox(height: 4),
                Text(
                  'Tap "+ Add Item" to select extrusions or accessories',
                  style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.items.length,
            separatorBuilder: (context, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return _buildLineItemCard(item, index, notifier);
            },
          ),
      ],
    );
  }

  Widget _buildLineItemCard(
      PurchaseOrderFormItem item, int index, PurchaseOrderFormNotifier notifier) {
    IconData profileIcon;
    switch (item.profileType) {
      case 'architecture':
        profileIcon = Icons.architecture;
        break;
      case 'view_column':
        profileIcon = Icons.view_column;
        break;
      case 'donut_large':
        profileIcon = Icons.donut_large;
        break;
      default:
        profileIcon = Icons.construction;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row: Profile Icon, Name, SKU, Bay & Delete Action
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(profileIcon, color: AppColors.textPrimary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.sku,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              item.bayLocation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Delete Action Button (>= 44x44 touch target, heavy haptic)
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18),
                color: AppColors.textSecondary,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: EdgeInsets.zero,
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  notifier.removeItem(index);
                },
                tooltip: 'Remove item',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Metrics Sub-Card (2-Column Recessed Box)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                      children: [
                        TextSpan(text: item.unit == 'rls' ? 'Packaging: ' : 'Cut Length: '),
                        TextSpan(
                          text: item.unit == 'rls'
                              ? item.packaging
                              : '${item.cutLength.toStringAsFixed(2)} m',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                      children: [
                        TextSpan(text: item.unit == 'rls' ? 'Mass/Rl: ' : 'Mass/Pc: '),
                        TextSpan(
                          text: '${item.weightPerUnit.toStringAsFixed(2)} kg',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Quantity Stepper & Calculated Mass Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Total Weight Readout
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL WEIGHT',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    '${item.totalWeight.toStringAsFixed(2)} kg',
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),

              // Quantity Stepper Control (Ergonomic 36x36 Buttons + Tap to Edit)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(3),
                child: Row(
                  children: [
                    // Decrement Button (36x36)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => notifier.decrementQuantity(index),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: const [
                              BoxShadow(color: Color(0x0A000000), blurRadius: 2),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.remove, size: 16, color: AppColors.textPrimary),
                        ),
                      ),
                    ),

                    // Centered Editable Numeric Quantity (Tap to type)
                    InkWell(
                      onTap: () => _showQuantityEditDialog(index, item.quantity, item.unit),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 44),
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        child: Text(
                          item.quantity.toInt().toString(),
                          style: AppTypography.labelMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),

                    Text(
                      item.unit,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 4),

                    // Increment Button (36x36)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => notifier.incrementQuantity(index),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: const [
                              BoxShadow(color: Color(0x0A000000), blurRadius: 2),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.add, size: 16, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (item.directiveNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            // Inline Directive Note
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, size: 14, color: AppColors.brandPrimary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item.directiveNote,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── 5. Lot Aggregation & Billet Mass Summary Card ─────────────
  Widget _buildLotAggregationCard(PurchaseOrderFormState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'LOT AGGREGATION & METRICS',
                  style: AppTypography.labelSm.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.emeraldBg,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.coldQuenchEmerald,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'In Mill SLA Tolerance',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.emeraldText,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 2x2 Aggregation Grid
          Row(
            children: [
              // Box 1 (Extrusions)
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
                        'Extrusions',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.totalExtrusionsPcs.toInt()} Pcs',
                        style: AppTypography.headlineSm.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${state.totalExtrusionsMeters.toInt()} m Total',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Box 2 (Gaskets & Acc.)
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
                        'Gaskets & Acc.',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.totalGasketRolls.toInt()} Rolls',
                        style: AppTypography.headlineSm.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${state.totalGasketMeters.toInt()} m Total',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Theoretical Billet Mass Calculation Box (#E5EEFF)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theoretical Billet Mass',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.theoreticalBilletMass.toStringAsFixed(3)} kg',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Expected Variance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.expectedVariance,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandPrimary,
                        ),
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

  // ── Step 2 Content: Weights & Tolerances ──────────────────────
  Widget _buildWeightsStepContent(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.scale, color: AppColors.brandPrimary),
                  const SizedBox(width: 8),
                  Text('Mill Weight Reconciliation', style: AppTypography.headlineSm),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Theoretical extrusion billet mass is calculated using linear density per 6063-T6 alloy profile specifications. Mill delivery tolerance SLA is bounded within ±1.5%.',
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _buildWeightRow('Calculated Extrusion Mass', '${(state.theoreticalBilletMass - (state.totalGasketRolls * 1.25)).toStringAsFixed(2)} kg'),
                    const Divider(height: 16),
                    _buildWeightRow('Hardware & Weatherseal Mass', '${(state.totalGasketRolls * 1.25).toStringAsFixed(2)} kg'),
                    const Divider(height: 16),
                    _buildWeightRow('Gross Order Target Billet Mass', '${state.theoreticalBilletMass.toStringAsFixed(2)} kg', isBold: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeightRow(String title, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTypography.bodyMd.copyWith(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: AppTypography.labelMd.copyWith(fontWeight: isBold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
  }

  // ── Step 3 Content: Review & Transmit ─────────────────────────
  Widget _buildReviewStepContent(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_turned_in, color: AppColors.brandPrimary),
                  const SizedBox(width: 8),
                  Text('Order Transmit Review', style: AppTypography.headlineSm),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Please review commercial directives and supplier dispatch agreements prior to final electronic PO transmission to ${state.supplier?.companyName}.',
                style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              _buildReviewSummaryTile('Vendor', state.supplier?.companyName ?? 'Emirates Extrusions LLC'),
              _buildReviewSummaryTile('Incoterms', 'FOB Sharjah Industrial / Riyadh Plant 04'),
              _buildReviewSummaryTile('Expected Dock Arrival', DateFormat('yyyy-MM-dd').format(state.expectedArrivalDate)),
              _buildReviewSummaryTile('Unloading Logistics', state.unloadingBay),
              _buildReviewSummaryTile('Total Line Items', '${state.items.length} SKUs (${state.totalUnitsCount.toInt()} Units)'),
              _buildReviewSummaryTile('Gross Mass Commitment', '${state.theoreticalBilletMass.toStringAsFixed(2)} kg'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewSummaryTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  // ── Stitch Screen b2ece22857d4409aa9091b12cf93714c (Edit PO) ──
  Widget _buildEditStepperSection(PurchaseOrderFormState state) {
    return Container(
      color: AppColors.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status Row: PO-2026-0042, DRAFT, LATE ARRIVAL, REV 04
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    state.editOrderNumber ?? 'PO-2026-0042',
                    style: AppTypography.headlineSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'DRAFT',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  if (state.isLateArrival) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.industrialRose.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.industrialRose,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LATE ARRIVAL',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.industrialRose,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                state.editRevision ?? 'REV 04',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Stepper Context Card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step 2 of 3: Weights & ASTM Check',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '66% Complete',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: 0.666,
                    minHeight: 6,
                    backgroundColor: AppColors.surfaceContainer,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.brandPrimary),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '1. Origin',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '2. Verification',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '3. Release',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary.withValues(alpha: 0.4),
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

  Widget _buildEditSupplierAccordion(PurchaseOrderFormState state) {
    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.corporate_fare, color: AppColors.textPrimary, size: 20),
          ),
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.coldQuenchEmerald,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.supplier?.companyName ?? 'Gulf Aluminum Rolling Mills (GARMCO)',
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Text(
                  state.supplier?.vendorCode ?? 'VEND-9041',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontFamily: 'JetBrains Mono',
                  ),
                ),
                const SizedBox(width: 6),
                const Text('•', style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
                const SizedBox(width: 6),
                Text(
                  state.overdueNote.isNotEmpty ? state.overdueNote : 'Overdue (Oct 24, 2026)',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.industrialRose,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Row(
              children: [
                // Delivery Bay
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
                        Row(
                          children: [
                            const Icon(Icons.local_shipping, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'DELIVERY BAY',
                              style: AppTypography.labelSm.copyWith(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.unloadingBay,
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.deliveryBayGate,
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Lead Officer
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
                        Row(
                          children: [
                            const Icon(Icons.verified_user, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'LEAD OFFICER',
                              style: AppTypography.labelSm.copyWith(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.leadOfficerName,
                          style: AppTypography.bodySm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 12, color: AppColors.coldQuenchEmerald),
                            const SizedBox(width: 3),
                            Text(
                              state.leadOfficerStatus,
                              style: AppTypography.labelSm.copyWith(
                                fontSize: 10,
                                color: AppColors.coldQuenchEmerald,
                                fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildEditConsignedLineItems(
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consigned Line Items',
                  style: AppTypography.headlineSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${state.items.length} SKUs • High Density Load',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontFamily: 'JetBrains Mono',
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.qr_code_scanner, size: 20),
                    color: AppColors.textPrimary,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Barcode scanner active at dock bay')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    minimumSize: const Size(0, 36),
                  ),
                  onPressed: _openItemSearch,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add SKU'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...state.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEditCargoLineCard(item, index, notifier),
          );
        }),
      ],
    );
  }

  Widget _buildEditCargoLineCard(
      PurchaseOrderFormItem item, int index, PurchaseOrderFormNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(
                  item.profileType == 'view_column'
                      ? Icons.view_column
                      : (item.profileType == 'hardware'
                          ? Icons.hardware
                          : (item.profileType == 'donut_large'
                              ? Icons.album
                              : Icons.architecture)),
                  color: AppColors.brandPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: AppTypography.bodyMd.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.more_horiz, size: 18, color: AppColors.textSecondary),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.sku,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontFamily: 'JetBrains Mono',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        item.isLowStock ? 'LOW STOCK' : 'IN YARD',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: item.isLowStock ? AppColors.industrialRose : AppColors.textSecondary,
                          fontWeight: item.isLowStock ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.inYardQuantity > 0
                            ? '${item.inYardQuantity.toInt()} ${item.unit}'
                            : '${item.quantity.toInt()} ${item.unit}',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: item.isLowStock ? AppColors.industrialRose : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'EST. UNIT',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.weightPerUnit.toStringAsFixed(2)} kg',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'LINE MASS',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.totalWeight.toStringAsFixed(2)} kg',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (item.directiveTag != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.directiveTag!.contains('RAL')
                        ? AppColors.surfaceContainer
                        : (item.directiveTag!.contains('Miter')
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFFDBE1FF)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      if (item.directiveTagIcon != null) ...[
                        Icon(
                          item.directiveTagIcon,
                          size: 13,
                          color: item.directiveTag!.contains('Miter')
                              ? AppColors.stitchWarning
                              : AppColors.brandPrimary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        item.directiveTag!,
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 11,
                          color: item.directiveTag!.contains('Miter')
                              ? const Color(0xFF92400E)
                              : (item.directiveTag!.contains('RAL')
                                  ? AppColors.textPrimary
                                  : const Color(0xFF003EA7)),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Text(
                  'Line Mass: ${item.totalWeight.toStringAsFixed(2)} kg',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.textSecondary,
                    fontFamily: 'JetBrains Mono',
                  ),
                ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  children: [
                    Material(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => notifier.decrementQuantity(index),
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          child: const Icon(Icons.remove, size: 18, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showQuantityEditDialog(index, item.quantity, item.unit),
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 60),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            Text(
                              item.quantity.toInt().toString(),
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              item.unit,
                              style: AppTypography.labelSm.copyWith(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Material(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => notifier.incrementQuantity(index),
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          child: const Icon(Icons.add, size: 18, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatMass(double mass) {
    final parts = mass.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '$integerPart.${parts[1]}';
  }

  Widget _buildEditAstmBanner(PurchaseOrderFormState state) {
    final double metricTonnes = state.theoreticalBilletMass / 1000.0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.balance, color: AppColors.brandPrimary, size: 22),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CONSIGNMENT TOTAL MASS',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_formatMass(state.theoreticalBilletMass)} kg (${metricTonnes.toStringAsFixed(2)} MT)',
                        style: AppTypography.headlineMd.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${state.items.length} SKUs',
                  style: AppTypography.labelSm.copyWith(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrains Mono',
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified, size: 18, color: AppColors.coldQuenchEmerald),
                  const SizedBox(width: 6),
                  Text(
                    state.astmSpecTitle,
                    style: AppTypography.bodySm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  state.astmSpecTolerance,
                  style: AppTypography.labelSm.copyWith(
                    fontSize: 10,
                    color: AppColors.coldQuenchEmerald,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleProceedToConfirmation(
      BuildContext context, PurchaseOrderFormState state) async {
    final notifier = ref.read(purchaseOrderFormProvider.notifier);
    final isDraft = state.editingStatus == PurchaseOrderStatus.draft;
    final isInReview = state.editingStatus == PurchaseOrderStatus.inReview ||
        state.editingStatus == PurchaseOrderStatus.submitted;
    final targetStatus = isDraft
        ? 'in_review'
        : (isInReview ? 'confirmed' : null);

    final title = isDraft
        ? 'Save & Submit for Review'
        : (isInReview ? 'Save & Confirm Purchase Order' : 'Save Purchase Order Changes');
    final confirmLabel = isDraft
        ? 'Submit for Review'
        : (isInReview ? 'Confirm Order' : 'Save Changes');

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: title,
      message:
          'You are about to update PO ${state.editOrderNumber ?? ""} (${state.items.length} SKUs, ${state.theoreticalBilletMass.toStringAsFixed(2)} kg) for ${state.supplier?.companyName ?? "Supplier"}.',
      auditTag: 'AUDIT · ${state.editOrderNumber ?? ""}',
      confirmLabel: confirmLabel,
      cancelLabel: 'Keep Reviewing',
      severity: ConfirmationSeverity.standard,
      icon: Icons.send_rounded,
    );
    if (result?.confirmed == true && context.mounted) {
      final ok = await notifier.saveAndTransitionEditOrder(targetStatus: targetStatus);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                ok ? Icons.check_circle : Icons.error_outline,
                color: ok ? AppColors.coldQuenchEmerald : Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ok
                      ? 'PO ${state.editOrderNumber ?? ""} updated successfully.'
                      : 'Failed to save changes: ${ref.read(purchaseOrderFormProvider).errorMessage ?? "Unknown error"}',
                  style: AppTypography.bodySm.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: ok ? AppColors.brandDark : AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      if (ok && state.editOrderId != null) {
        context.pushReplacement('/orders/purchase/detail?id=${state.editOrderId}');
      }
    }
  }

  // ── 6. Sticky Bottom Execution Drawer ─────────────────────────
  Widget _buildStickyBottomDrawer(BuildContext context,
      PurchaseOrderFormState state, PurchaseOrderFormNotifier notifier) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.canvasBackground.withValues(alpha: 0.95),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 440),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Telemetry Sub-Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.scale, size: 15, color: AppColors.brandPrimary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                                  children: [
                                    const TextSpan(text: 'Mass: '),
                                    TextSpan(
                                      text: '${state.theoreticalBilletMass.toStringAsFixed(2)} kg',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.brandPrimary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                '${state.items.length} Item Types (${state.totalUnitsCount.toInt()} Units)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Dual Action Button Row (Thumb-Friendly, 48px height)
                  Row(
                    children: [
                      // Secondary CTA: "Draft" Button (Flex: 2)
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surfaceCard,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.outlineVariant, width: 0.8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: state.isSubmitting
                                ? null
                                : () async {
                                    final isInReview = state.isEditMode &&
                                        (state.editingStatus == PurchaseOrderStatus.inReview ||
                                            state.editingStatus == PurchaseOrderStatus.submitted);
                                    final success = isInReview
                                        ? await notifier.saveAndTransitionEditOrder(
                                            targetStatus: 'draft',
                                          )
                                        : await notifier.saveDraft();
                                    if (success && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isInReview
                                                ? 'Purchase Order returned to draft'
                                                : 'Purchase Order saved as draft',
                                          ),
                                          backgroundColor: AppColors.brandDark,
                                        ),
                                      );
                                      if (!state.isEditMode) {
                                        context.pop();
                                      }
                                    }
                                  },
                            icon: Icon(
                              (state.isEditMode &&
                                      (state.editingStatus == PurchaseOrderStatus.inReview ||
                                          state.editingStatus == PurchaseOrderStatus.submitted))
                                  ? Icons.undo_rounded
                                  : Icons.save,
                              size: 18,
                            ),
                            label: Text(
                              state.isEditMode
                                  ? ((state.editingStatus == PurchaseOrderStatus.inReview ||
                                          state.editingStatus == PurchaseOrderStatus.submitted)
                                      ? 'Return to Draft'
                                      : 'Save Draft')
                                  : 'Draft',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Primary CTA: "Next: Weights" / "Proceed to Confirmation" / "Submit Order" (Flex: 3)
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandPrimary,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: state.isSubmitting
                                ? null
                                : () async {
                                    if (state.isEditMode) {
                                      _handleProceedToConfirmation(context, state);
                                      return;
                                    }
                                    if (state.currentStep < 3) {
                                      notifier.advanceStep();
                                    } else {
                                      final orderId = await notifier.submitOrder();
                                      if (orderId != null && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Order submitted & transmitted successfully!'),
                                            backgroundColor: AppColors.coldQuenchEmerald,
                                          ),
                                        );
                                        context.pushReplacement('/orders/purchase/detail?id=$orderId');
                                      }
                                    }
                                  },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    state.isEditMode
                                        ? (state.editingStatus == PurchaseOrderStatus.draft
                                            ? 'Submit for Review'
                                            : ((state.editingStatus == PurchaseOrderStatus.inReview ||
                                                    state.editingStatus == PurchaseOrderStatus.submitted)
                                                ? 'Save & Confirm'
                                                : 'Save Changes'))
                                        : (state.currentStep == 1
                                            ? 'Next: Weights'
                                            : (state.currentStep == 2
                                                ? 'Next: Review'
                                                : 'Submit Order')),
                                    style: AppTypography.bodyMd.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward, size: 16),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
