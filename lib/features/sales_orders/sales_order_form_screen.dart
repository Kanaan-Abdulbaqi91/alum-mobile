import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/group_items.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../core/auth/auth_provider.dart';
import '../../data/models/customer.dart';
import '../../data/models/sales_order.dart';
import '../../data/models/user.dart';
import '../../data/repositories/customer_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/sales_order_repository.dart';
import 'sales_orders_provider.dart';
import 'sales_order_form_provider.dart';
import 'colors_provider.dart';
import 'widgets/search_bottom_sheet.dart';
import 'widgets/item_search_bottom_sheet.dart';
import 'widgets/cad_spec_sheet_dialog.dart';
import 'widgets/reference_order_search_sheet.dart';

class CreateSalesOrderScreen extends SalesOrderFormScreen {
  const CreateSalesOrderScreen({super.key, super.orderId});
}

class SalesOrderFormScreen extends ConsumerStatefulWidget {
  final String? orderId;

  const SalesOrderFormScreen({super.key, this.orderId});

  @override
  ConsumerState<SalesOrderFormScreen> createState() =>
      _SalesOrderFormScreenState();
}

class _SalesOrderFormScreenState extends ConsumerState<SalesOrderFormScreen>
    with SingleTickerProviderStateMixin {
  final _notesController = TextEditingController();
  final _directivesController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;
  bool _isPackagingExpanded = false;
  bool _isDirty = false;
  int _activeStep = 1;
  String _selectedFinishType = 'Matte Architectural (30% Gloss)';

  final List<String> _finishTypes = [
    'Matte Architectural (30% Gloss)',
    'Gloss Super-Durable (80% Gloss)',
    'Textured Anodized Metallic',
  ];

  final List<Map<String, String>> _availableColors = [
    {
      'code': 'RAL 7016',
      'name': 'Anthracite Grey · 30% Gloss',
      'hex': '#2B303A',
      'finish': 'Matte Arch'
    },
    {
      'code': 'RAL 9016',
      'name': 'Traffic White · 70% Gloss',
      'hex': '#F8F9FF',
      'finish': 'High Gloss'
    },
    {
      'code': 'RAL 9005',
      'name': 'Jet Black · Smooth Matte',
      'hex': '#0A0A0A',
      'finish': 'Matte Arch'
    },
    {
      'code': 'RAL 7021',
      'name': 'Black Grey · Textured',
      'hex': '#2F3234',
      'finish': 'Textured'
    },
    {
      'code': 'Natural',
      'name': 'Anodized Silver · 15 Micron',
      'hex': '#CBD5E1',
      'finish': 'Anodized'
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _directivesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final notifier = ref.read(salesOrderFormProvider.notifier);

    if (widget.orderId != null &&
        widget.orderId != 'new' &&
        widget.orderId != 'create') {
      setState(() => _isLoading = true);
      try {
        final repo = ref.read(salesOrderRepositoryProvider);
        final order = await repo.getOrder(widget.orderId!);
        notifier.loadExistingOrder(order);

        final customerRepo = ref.read(customerRepositoryProvider);
        try {
          final customer = await customerRepo.getCustomer(order.customerId);
          notifier.setCustomer(customer);
        } catch (_) {}

        if (order.preparerId != null) {
          final userRepo = ref.read(userRepositoryProvider);
          try {
            final prep = await userRepo.getUser(order.preparerId!);
            notifier.setPreparer(prep);
          } catch (_) {}
        }

        _notesController.text = order.notes ?? '';
        _directivesController.text = ref.read(salesOrderFormProvider).packagingDirectives;
      } catch (_) {
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      // New sales order starts completely clean and empty
      User? currentUser;
      try {
        currentUser = ref.read(authProvider).user;
      } catch (_) {}
      notifier.reset(currentUser: currentUser);
      _notesController.clear();
      _directivesController.clear();
      _isDirty = false;
    }
  }

  void _onCustomerSearch() {
    _isDirty = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchBottomSheet<Customer>(
        title: 'Select Customer',
        hintText: 'Search customer by name, CR, or email...',
        searchFn: (q) async {
          final repo = ref.read(customerRepositoryProvider);
          return await repo.searchCustomers(q);
        },
        itemBuilder: (context, c) {
          final fullName = '${c.firstName} ${c.lastName}'.trim();
          return ListTile(
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.recessedContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.corporate_fare, color: AppColors.brandCobalt, size: 20),
            ),
            title: Text(fullName.isNotEmpty ? fullName : 'Customer', style: AppTypography.headlineSm.copyWith(fontSize: 14)),
            subtitle: Text('${c.location.isNotEmpty ? c.location : 'CR-10104882'} · ${c.email}', style: AppTypography.labelSm.copyWith(fontSize: 11)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.recessedContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('Tier 1', style: AppTypography.labelSm.copyWith(color: AppColors.brandCobalt, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
            onTap: () {
              HapticFeedback.lightImpact();
              ref.read(salesOrderFormProvider.notifier).setCustomer(c);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }

  void _onPreparerSearch() {
    _isDirty = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchBottomSheet<User>(
        title: 'Lead Engineer / Fabrication Lead',
        hintText: 'Search engineers by name or role...',
        searchFn: (q) async {
          final repo = ref.read(userRepositoryProvider);
          final users = await repo.searchUsers(q);
          if (users.isNotEmpty) return users;
          final all = await repo.getUsers();
          return all.where((u) {
            return u.name.toLowerCase().contains(q.toLowerCase()) ||
                u.email.toLowerCase().contains(q.toLowerCase());
          }).toList();
        },
        itemBuilder: (context, u) => ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.recessedContainerHigh,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.badge_outlined, color: AppColors.stitchPrimary, size: 18),
          ),
          title: Text(u.name, style: AppTypography.headlineSm.copyWith(fontSize: 14)),
          subtitle: Text(u.email, style: AppTypography.labelSm.copyWith(fontSize: 11)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.recessedContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              u.role.name.toUpperCase() == 'PREPARER' ? 'FAB LEAD' : u.role.name.toUpperCase(),
              style: AppTypography.labelSm.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
          onTap: () {
            HapticFeedback.lightImpact();
            ref.read(salesOrderFormProvider.notifier).setPreparer(u);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _onAddItem() {
    _isDirty = true;
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ItemSearchBottomSheet(
        onItemSelected: (item, displayName) {
          HapticFeedback.lightImpact();
          ref.read(salesOrderFormProvider.notifier).addItemWithDetails(
                itemId: item.id,
                itemLabel: displayName,
                code: item.code.isNotEmpty ? item.code : 'ALB-EXT-NEW',
                locationName: item.location.isNotEmpty ? item.location : 'Bay B-04',
                availableQty: item.availableQty.toInt(),
                height: item.height > 0 ? item.height : 6.00,
                quantity: 12,
                unitWeight: 4.85,
                groupName: item.group.trim().isNotEmpty ? item.group.trim() : null,
              );
        },
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Discard Unsaved Order?',
      message:
          'You have unsaved changes in this sales order. If you leave now, your entered extrusion line items and coating specifications will be discarded.',
      confirmLabel: 'Discard Order',
      cancelLabel: 'Keep Editing',
      severity: ConfirmationSeverity.warning,
      icon: Icons.warning_amber_rounded,
    );

    return result?.confirmed ?? false;
  }

  Future<void> _handleSaveDraft() async {
    final notifier = ref.read(salesOrderFormProvider.notifier);
    HapticFeedback.lightImpact();
    final createdId = await notifier.submitOrder(asDraft: true);
    if (!mounted) return;
    if (createdId != null) {
      _isDirty = false;
      ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order #$createdId saved as draft successfully!'),
          backgroundColor: AppColors.actionPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go(AppRoutes.salesOrderDetail(createdId));
    } else {
      final err = ref.read(salesOrderFormProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Failed to save draft order.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleSubmitOrder() async {
    final formState = ref.read(salesOrderFormProvider);
    final orderNum = formState.orderNumber.isNotEmpty
        ? formState.orderNumber
        : '#SO-AUTO-NEW';
    final isLiveEdit = formState.isLivePhaseEdit;

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: isLiveEdit
          ? 'Save Changes to Active Order?'
          : 'Submit Order to Production?',
      auditTag: '#$orderNum',
      message: isLiveEdit
          ? 'This order is currently in ${formState.editingOrderStatus?.name.toUpperCase() ?? 'ACTIVE'}. Saving will keep its current status, preserve unchanged checks and group weights, and notify the team.'
          : 'Submitting this order will allocate inventory, initiate warehouse picking, advance status to Preparation, and dispatch notification to Plant 04.',
      confirmLabel: isLiveEdit ? 'Save Changes' : 'Submit & Dispatch',
      severity: isLiveEdit
          ? ConfirmationSeverity.warning
          : ConfirmationSeverity.success,
      icon: isLiveEdit ? Icons.save_outlined : Icons.check_circle_outline,
    );

    if (result != null && result.confirmed) {
      HapticFeedback.lightImpact();
      final notifier = ref.read(salesOrderFormProvider.notifier);
      final createdId = await notifier.submitOrder(asDraft: false);
      if (!mounted) return;
      if (createdId != null) {
        _isDirty = false;
        ref.read(salesOrdersNotifierProvider.notifier).fetchOrders(refresh: true);
        if (formState.editOrderId != null) {
          ref.invalidate(salesOrderDetailProvider(formState.editOrderId!));
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isLiveEdit
                  ? 'Changes saved to active order $orderNum.'
                  : 'Order $orderNum queued successfully for fabrication dispatch.',
            ),
            backgroundColor: AppColors.coldQuenchEmerald,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go(AppRoutes.salesOrderDetail(createdId));
      } else {
        final err = ref.read(salesOrderFormProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err ?? 'Failed to submit sales order.'),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _onReferenceOrderSearch() async {
    final formState = ref.read(salesOrderFormProvider);
    final selected = await ReferenceOrderSearchSheet.show(
      context,
      excludeOrderId: formState.editOrderId,
      currentReferenceNumber: formState.referenceOrderNumber,
      onClear: () {
        _isDirty = true;
        ref.read(salesOrderFormProvider.notifier).setReferenceOrder(null);
      },
    );
    if (selected != null && mounted) {
      HapticFeedback.lightImpact();
      _isDirty = true;
      ref.read(salesOrderFormProvider.notifier).setReferenceOrder(selected);
    }
  }

  void _editCutLength(int index) {
    final item = ref.read(salesOrderFormProvider).items[index];
    final controller = TextEditingController(text: (item.height ?? 6.00).toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Cut Length (m)', style: AppTypography.headlineSm),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Cut Length in meters',
            suffixText: 'm',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandCobalt,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null && val > 0) {
                _isDirty = true;
                ref.read(salesOrderFormProvider.notifier).updateHeight(index, val);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editSawInstruction(int index) {
    final item = ref.read(salesOrderFormProvider).items[index];
    final controller = TextEditingController(text: item.notes ?? '45° miter cuts on corners 1-4 · Saw Station 2');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.precision_manufacturing, color: AppColors.brandCobalt, size: 20),
            const SizedBox(width: 8),
            Text('Saw Station Instruction', style: AppTypography.headlineSm),
          ],
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'e.g., 45° miter cuts on corners 1-4 · Saw Station 2',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandCobalt,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              _isDirty = true;
              ref.read(salesOrderFormProvider.notifier).updateItemNotes(index, controller.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showColorPickerModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final colorsAsync = ref.watch(colorsProvider);

        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.palette_outlined, color: AppColors.brandCobalt, size: 22),
                      const SizedBox(width: 8),
                      Text('Architectural Colors Catalog', style: AppTypography.headlineSm),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: AppColors.borderNeutral),
              Expanded(
                child: colorsAsync.when(
                  data: (catalogColors) {
                    final allColors = [
                      ..._availableColors,
                      ...catalogColors.map((c) => {
                            'code': c.name.split(' ').first,
                            'name': c.name,
                            'hex': '#4A5568',
                            'finish': 'Architectural Powder',
                          }),
                    ];

                    return ListView.separated(
                      itemCount: allColors.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.borderNeutral),
                      itemBuilder: (context, idx) {
                        final c = allColors[idx];
                        Color swatch = const Color(0xFF2B303A);
                        try {
                          if (c['hex']!.startsWith('#')) {
                            swatch = Color(int.parse(c['hex']!.replaceFirst('#', '0xFF')));
                          }
                        } catch (_) {}

                        return ListTile(
                          leading: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: swatch,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.borderNeutral),
                            ),
                          ),
                          title: Text(c['code']!, style: AppTypography.headlineSm.copyWith(fontSize: 14)),
                          subtitle: Text(c['name']!, style: AppTypography.labelSm.copyWith(fontSize: 11)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.recessedContainerLow,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(c['finish'] ?? 'Qualicoat', style: AppTypography.labelSm.copyWith(fontSize: 10)),
                          ),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            _isDirty = true;
                            ref.read(salesOrderFormProvider.notifier).setColor(
                                  c['code'],
                                  '${c['code']} ${c['name']!.split('·').first.trim()}',
                                  c['hex']!,
                                );
                            Navigator.pop(context);
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.brandCobalt)),
                  error: (err, stack) => ListView.separated(
                    itemCount: _availableColors.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.borderNeutral),
                    itemBuilder: (context, idx) {
                      final c = _availableColors[idx];
                      Color swatch = Color(int.parse(c['hex']!.replaceFirst('#', '0xFF')));
                      return ListTile(
                        leading: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderNeutral),
                          ),
                        ),
                        title: Text(c['code']!, style: AppTypography.headlineSm.copyWith(fontSize: 14)),
                        subtitle: Text(c['name']!, style: AppTypography.labelSm.copyWith(fontSize: 11)),
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _isDirty = true;
                          ref.read(salesOrderFormProvider.notifier).setColor(
                                c['code'],
                                '${c['code']} ${c['name']!.split('·').first.trim()}',
                                c['hex']!,
                              );
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _selectTargetDate() async {
    final formState = ref.read(salesOrderFormProvider);
    final initial = formState.targetDispatchDate ?? DateTime.now().add(const Duration(days: 14));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandCobalt,
              onPrimary: Colors.white,
              surface: AppColors.surfaceCard,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _isDirty = true;
      ref.read(salesOrderFormProvider.notifier).setTargetDispatchDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(salesOrderFormProvider);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasBackground,
        appBar: AppBar(
          backgroundColor: Colors.white.withValues(alpha: 0.9),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop && context.mounted) {
                context.pop();
              }
            },
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PLANT 04 · RIYADH INDUSTRIAL',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formState.isEditing ? 'Edit Sales Order' : 'Create Sales Order',
                style: AppTypography.headlineSm.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.actionPrimary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 18, color: Colors.white),
              ),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.brandCobalt))
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Live-Phase Edit Banner (when editing Preparation / Review order)
                          if (formState.isLivePhaseEdit) ...[
                            _buildLivePhaseEditBanner(formState),
                            const SizedBox(height: 12),
                          ],

                          // Progress Stepper Ribbon
                          _buildStepperRibbon(formState),
                          const SizedBox(height: 12),

                          // Operational Header Context Pill
                          _buildOperationalPill(formState),
                          const SizedBox(height: 12),

                          // Card 1: Client & Commercial Metadata
                          _buildCommercialCard(formState),
                          const SizedBox(height: 12),

                          // Card 2: Industrial Powder Coating & Surface Treatment
                          _buildCoatingCard(formState),
                          const SizedBox(height: 12),

                          // Card 3: Line Items & Real-Time Stock Allocation
                          _buildOrderItemsCard(formState),
                          const SizedBox(height: 12),

                          // Card 4: Batch Operational Metrics & Financial Breakdown
                          _buildBatchMetricsCard(formState),
                          const SizedBox(height: 90), // padding for bottom dock
                        ],
                      ),
                    ),
                  ),

                  // Sticky Mobile Bottom Actions Bar
                  _buildBottomBar(formState),
                ],
              ),
      ),
    );
  }

  Widget _buildLivePhaseEditBanner(SalesOrderFormState state) {
    final statusLabel =
        state.editingOrderStatus == SalesOrderStatus.preparation
            ? 'Preparation'
            : 'Review';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: Color(0xFFB45309),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Editing Active Order ($statusLabel)',
                  style: AppTypography.headlineSm.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Saving changes keeps this order in $statusLabel, preserves unchanged item checks & group weights, and alerts the assigned team.',
                  style: AppTypography.bodySm.copyWith(
                    fontSize: 12,
                    color: const Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // B. Workflow Progress Ribbon (Stitch Stepper)
  // ─────────────────────────────────────────────────────────────
  Widget _buildStepperRibbon(SalesOrderFormState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Row(
        children: [
          // Step 1: Details & Client
          Flexible(
            child: _buildStepItem(
              stepNumber: 1,
              label: 'Details',
              isActive: _activeStep >= 1,
              isCurrent: _activeStep == 1,
              onTap: () => setState(() => _activeStep = 1),
            ),
          ),

          // Connecting Divider 1
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: _activeStep > 1 ? AppColors.brandCobalt : AppColors.brandContainer,
            ),
          ),

          // Step 2: Powder Coating
          Flexible(
            child: _buildStepItem(
              stepNumber: 2,
              label: 'Coating',
              isActive: _activeStep >= 2,
              isCurrent: _activeStep == 2,
              onTap: () => setState(() => _activeStep = 2),
            ),
          ),

          // Connecting Divider 2
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: _activeStep > 2 ? AppColors.brandCobalt : AppColors.recessedContainerHigh,
            ),
          ),

          // Step 3: Review & BOQ
          Flexible(
            child: _buildStepItem(
              stepNumber: 3,
              label: 'Review',
              isActive: _activeStep >= 3,
              isCurrent: _activeStep == 3,
              onTap: () => setState(() => _activeStep = 3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({
    required int stepNumber,
    required String label,
    required bool isActive,
    required bool isCurrent,
    required VoidCallback onTap,
  }) {
    final circleColor = isActive ? AppColors.brandCobalt : AppColors.recessedContainerHigh;
    final textColor = isActive ? AppColors.brandCobalt : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: circleColor,
              shape: BoxShape.circle,
              boxShadow: isCurrent
                  ? [BoxShadow(color: AppColors.brandCobalt.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))]
                  : null,
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: AppTypography.labelSm.copyWith(
                  color: isActive ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: AppTypography.labelSm.copyWith(
                color: textColor,
                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                fontSize: 10,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // C. Operational Context Pill
  // ─────────────────────────────────────────────────────────────
  Widget _buildOperationalPill(SalesOrderFormState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.tag, size: 16, color: AppColors.brandCobalt),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    state.orderNumber.isNotEmpty ? state.orderNumber : '#SO-AUTO-NEW',
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMd.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'AUTO',
                    style: AppTypography.labelSm.copyWith(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulsingDot(color: AppColors.coldQuenchEmerald),
              const SizedBox(width: 5),
              Text(
                'Live Stock Sync',
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // D. Card 1: Client & Commercial Metadata
  // ─────────────────────────────────────────────────────────────
  Widget _buildCommercialCard(SalesOrderFormState state) {
    final customer = state.customer;
    final customerName = customer != null
        ? '${customer.firstName} ${customer.lastName}'.trim()
        : '';
    final email = customer?.email ?? '';
    final crNumber = 'CR-10104882';
    final preparerName = state.preparer?.name ?? 'Select Lead Engineer';

    final dispatchDateStr = state.targetDispatchDate != null
        ? '${state.targetDispatchDate!.year}-${state.targetDispatchDate!.month.toString().padLeft(2, '0')}-${state.targetDispatchDate!.day.toString().padLeft(2, '0')}'
        : 'Select Dispatch Date';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 8, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.corporate_fare, size: 20, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Client & Commercial',
                        style: AppTypography.headlineSm,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _onCustomerSearch,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: AppColors.brandCobalt,
                ),
                child: Text(
                  customer != null ? 'CHANGE' : 'SELECT',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.brandCobalt,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Customer Profile Box or Autocomplete
          if (customer == null)
            InkWell(
              onTap: _onCustomerSearch,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.recessedContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderNeutral),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Search customer by name, CR, or email...',
                        style: AppTypography.bodySm.copyWith(color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.recessedContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              customerName.isNotEmpty ? customerName : 'Selected Customer',
                              style: AppTypography.headlineSm.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email.isNotEmpty ? '$crNumber · $email' : crNumber,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.recessedContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Tier 1 Commercial Account',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.brandCobalt,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Credit SLA Exposure Note
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 16, color: AppColors.coldQuenchEmerald),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Credit Limit \$250k: ',
                                        style: AppTypography.bodySm.copyWith(fontSize: 12),
                                      ),
                                      TextSpan(
                                        text: '\$18,450 committed',
                                        style: AppTypography.bodySm.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Within SLA',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.coldQuenchEmerald,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),

          // Lead Engineer / Fabrication Lead Row
          InkWell(
            onTap: _onPreparerSearch,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.recessedContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.recessedContainerHigh,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(Icons.badge_outlined, size: 18, color: AppColors.stitchPrimary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lead Engineer / Fabrication Lead',
                          style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.textSecondary),
                        ),
                        Text(
                          preparerName,
                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.recessedContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('Fab Lead', style: AppTypography.labelSm.copyWith(fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Target Dispatch Date Picker Row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: _selectTargetDate,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(Icons.event, size: 18, color: Color(0xFFD97706)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: _selectTargetDate,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Target Dispatch Date',
                          style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.textSecondary),
                        ),
                        Text(
                          dispatchDateStr,
                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    _isDirty = true;
                    ref.read(salesOrderFormProvider.notifier).setRush(!state.isRush);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: state.isRush ? const Color(0xFFFEF3C7) : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: state.isRush ? const Color(0xFFFDE68A) : AppColors.borderNeutral,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: state.isRush ? const Color(0xFFD97706) : AppColors.textTertiary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          state.isRush ? 'High Priority Dispatch' : 'Standard Queue',
                          style: AppTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: state.isRush ? const Color(0xFFB45309) : AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Reference Order Link Picker
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.recessedContainerHigh,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.link,
                        size: 18,
                        color: AppColors.brandCobalt,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reference Sales Order (Optional)',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (state.referenceOrderId != null &&
                              (state.referenceOrderNumber ?? '').isNotEmpty)
                            InkWell(
                              onTap: () => context.go(
                                AppRoutes.salesOrderDetail(
                                  state.referenceOrderId!,
                                ),
                              ),
                              child: Text(
                                state.referenceOrderNumber!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandCobalt,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            )
                          else
                            Text(
                              'None linked',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _onReferenceOrderSearch,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.brandCobalt,
                      ),
                      child: Text(
                        state.referenceOrderId != null ? 'CHANGE' : 'LINK',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.brandCobalt,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.isEditing && state.referencedBy.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'REFERENCED BY',
                    style: AppTypography.labelSm.copyWith(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: state.referencedBy.map((refOrder) {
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
                        backgroundColor: AppColors.surfaceCard,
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
          ),

          const SizedBox(height: 8),

          // Packaging & Slings Directives Accordion
          Container(
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () {
                    setState(() => _isPackagingExpanded = !_isPackagingExpanded);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.textSecondary),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Packaging Directives',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(_isPackagingExpanded ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                if (_isPackagingExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderNeutral),
                      ),
                      child: TextField(
                        controller: _directivesController,
                        maxLines: 3,
                        style: AppTypography.bodySm.copyWith(fontSize: 12, color: AppColors.textPrimary),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                          hintText: 'Enter protective handling notes, slings and staging directives...',
                        ),
                        onChanged: (val) {
                          _isDirty = true;
                          ref.read(salesOrderFormProvider.notifier).setPackagingDirectives(val);
                        },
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

  // ─────────────────────────────────────────────────────────────
  // E. Card 2: Industrial Powder Coating & Surface Treatment
  // ─────────────────────────────────────────────────────────────
  Widget _buildCoatingCard(SalesOrderFormState state) {
    Color swatchColor = const Color(0xFF2B303A);
    try {
      if (state.colorHex.startsWith('#')) {
        swatchColor = Color(int.parse(state.colorHex.replaceFirst('#', '0xFF')));
      }
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 8, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.format_paint, size: 20, color: AppColors.brandCobalt),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Powder Coating Treatment',
                        style: AppTypography.headlineSm,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: state.isPainting,
                activeThumbColor: AppColors.brandCobalt,
                activeTrackColor: AppColors.brandContainer,
                onChanged: (val) {
                  HapticFeedback.lightImpact();
                  _isDirty = true;
                  ref.read(salesOrderFormProvider.notifier).togglePainting(val);
                },
              ),
            ],
          ),

          if (state.isPainting) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.recessedContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Assigned Line
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'QUEUE',
                        style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _PulsingDot(color: AppColors.brandCobalt),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Line B3 · Overhead Conveyor',
                                style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700, color: AppColors.brandCobalt),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Selected Color Swatch Preview
                  InkWell(
                    onTap: _showColorPickerModal,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderNeutral),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: swatchColor,
                              borderRadius: BorderRadius.circular(21),
                              boxShadow: const [BoxShadow(color: Color(0x24000000), blurRadius: 4, offset: Offset(0, 1))],
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.colorName.isNotEmpty ? state.colorName : 'RAL 7016 Anthracite Grey',
                                  style: AppTypography.headlineSm.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '30% Specular Gloss · Architectural Polyester',
                                  style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.recessedContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _selectedFinishType.contains('Matte') ? 'Matte Arch' : 'Custom Finish',
                              style: AppTypography.labelSm.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Finish Type & Gloss Selector Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFinishType,
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down, color: AppColors.brandCobalt),
                        style: AppTypography.bodySm.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                        items: _finishTypes.map((type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            HapticFeedback.lightImpact();
                            setState(() => _selectedFinishType = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Quick Color Swatches Row + Browse Button
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 32,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _availableColors.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 6),
                            itemBuilder: (context, index) {
                              final c = _availableColors[index];
                              final isSel = state.colorName.contains(c['code']!);
                              return InkWell(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  _isDirty = true;
                                  ref.read(salesOrderFormProvider.notifier).setColor(
                                        c['code'],
                                        '${c['code']} ${c['name']!.split('·').first.trim()}',
                                        c['hex']!,
                                      );
                                },
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isSel ? AppColors.actionPrimary : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: isSel ? AppColors.actionPrimary : AppColors.borderNeutral),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Color(int.parse(c['hex']!.replaceFirst('#', '0xFF'))),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        c['code']!,
                                        style: AppTypography.labelSm.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: isSel ? Colors.white : AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: _showColorPickerModal,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.search, size: 16, color: AppColors.brandCobalt),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Quality & Micron Specification Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SPEC: 60 - 80 µm', style: AppTypography.labelSm.copyWith(fontSize: 11, fontWeight: FontWeight.w600)),
                        Text('Qualicoat Class 2', style: AppTypography.labelSm.copyWith(fontSize: 11, color: AppColors.brandCobalt, fontWeight: FontWeight.w700)),
                      ],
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

  // ─────────────────────────────────────────────────────────────
  // F. Card 3: Line Items & Real-Time Stock Allocation
  // ─────────────────────────────────────────────────────────────
  Widget _buildOrderItemsCard(SalesOrderFormState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Items', style: AppTypography.headlineSm),
                  const SizedBox(height: 2),
                  Text(
                    '${state.items.length} items · ~${state.totalTheoreticalMass.toStringAsFixed(1)} kg gross',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.recessedContainer,
                foregroundColor: AppColors.textPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.add, size: 16, color: AppColors.brandCobalt),
              label: Text('Add Item', style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.w700)),
              onPressed: _onAddItem,
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (state.items.isEmpty)
          // Empty State
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderNeutral, style: BorderStyle.solid),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textMuted),
                  const SizedBox(height: 12),
                  Text(
                    'No items added yet',
                    style: AppTypography.headlineSm.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add profile extrusions to calculate live stock and mass',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandCobalt,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _onAddItem,
                    child: const Text('Add First Item'),
                  ),
                ],
              ),
            ),
          )
        else
          // Grouped Item Cards via groupByItemGroup
          ...groupByItemGroup<MapEntry<int, SalesOrderFormItem>>(
            state.items.asMap().entries.toList(),
            ungroupedLabel: 'Ungrouped Items',
            pendingLabel: 'Pending Selection',
            isPending: (e) => e.value.itemId.isEmpty,
            getGroupInfo: (e) => ItemGroupInfo(
              id: e.value.groupId,
              name: e.value.groupName,
            ),
          ).expand((bucket) {
            return [
              Container(
                margin: const EdgeInsets.only(bottom: 8, top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              ...bucket.items.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final isOverStock = item.availableQty != null && item.quantity > item.availableQty!;
                final allocationPct = item.availableQty != null && item.availableQty! > 0
                    ? ((item.availableQty! / item.quantity) * 100).clamp(0, 100).toInt()
                    : (item.availableQty == 0 ? 0 : 100);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderNeutral),
                    boxShadow: const [BoxShadow(color: Color(0x0A0F172A), blurRadius: 6, offset: Offset(0, 1))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Row 1: CAD Thumbnail + Details + Delete Button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Interactive CAD Lightbox Thumbnail
                          InkWell(
                            onTap: () {
                              CadSpecSheetDialog.show(
                                context,
                                title: item.itemLabel,
                                code: item.code ?? 'ALB-TB-S65-BLK',
                                imageUrl: item.imagePath,
                                bayLocation: item.locationName ?? 'Bay B-04',
                                cutLength: item.height ?? 6.00,
                                unitWeight: item.unitWeight ?? 4.85,
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.recessedContainerLow,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.borderNeutral),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (item.imagePath != null && item.imagePath!.isNotEmpty)
                                    Image.network(
                                      item.imagePath!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.architecture, color: AppColors.brandCobalt, size: 28),
                                    )
                                  else
                                    const Icon(Icons.architecture, color: AppColors.brandCobalt, size: 28),
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Icon(Icons.zoom_in, size: 12, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Item Profile Meta
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.itemLabel.isNotEmpty ? item.itemLabel : 'Aluminum Profile',
                                  style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.code ?? 'ALB-TB-S65'} · ${item.locationName ?? 'Bay B-04'}',
                                  style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.availableQty != null
                                      ? (isOverStock
                                          ? 'Only ${item.availableQty} currently available'
                                          : '${item.availableQty} pcs avail in warehouse')
                                      : '180 pcs avail in warehouse',
                                  style: AppTypography.labelSm.copyWith(
                                    color: isOverStock ? const Color(0xFFD97706) : AppColors.textSecondary,
                                    fontWeight: isOverStock ? FontWeight.w700 : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Delete Button with confirmation
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.textSecondary),
                            visualDensity: VisualDensity.compact,
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              final confirm = await showGlobalConfirmationBottomSheet(
                                context,
                                title: 'Remove Line Item?',
                                message: 'Remove ${item.itemLabel} from this sales order?',
                                confirmLabel: 'Remove Item',
                                severity: ConfirmationSeverity.danger,
                                icon: Icons.delete_outline,
                              );
                              if (confirm?.confirmed ?? false) {
                                _isDirty = true;
                                ref.read(salesOrderFormProvider.notifier).removeItem(idx);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 3-Col Inputs Grid: Length | Ordered | Allocation
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.recessedContainerLow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            // Cut Length Input
                            Expanded(
                              child: InkWell(
                                onTap: () => _editCutLength(idx),
                                child: Column(
                                  children: [
                                    Text('CUT LENGTH', style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textSecondary)),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${item.height?.toStringAsFixed(2) ?? '6.00'} m',
                                          style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(width: 2),
                                        const Icon(Icons.edit, size: 10, color: AppColors.brandCobalt),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Ordered Quantity with +/- controls
                            Expanded(
                              child: Column(
                                children: [
                                  Text('ORDERED', style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textSecondary)),
                                  const SizedBox(height: 2),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if (item.quantity > 1) {
                                            HapticFeedback.lightImpact();
                                            _isDirty = true;
                                            ref.read(salesOrderFormProvider.notifier).updateQuantity(idx, item.quantity - 1);
                                          }
                                        },
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.borderNeutral)),
                                          child: const Icon(Icons.remove, size: 12),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 6),
                                        child: Text('${item.quantity} pcs', style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700)),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          _isDirty = true;
                                          ref.read(salesOrderFormProvider.notifier).updateQuantity(idx, item.quantity + 1);
                                        },
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.borderNeutral)),
                                          child: const Icon(Icons.add, size: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Allocation Status Tag
                            Expanded(
                              child: Column(
                                children: [
                                  Text('ALLOCATION', style: AppTypography.labelSm.copyWith(fontSize: 9, color: AppColors.textSecondary)),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isOverStock
                                          ? const Color(0xFFFEF3C7)
                                          : (allocationPct == 0 ? AppColors.roseBg : AppColors.statusCompletedContainer),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      isOverStock
                                          ? '$allocationPct% Partial'
                                          : (allocationPct == 0 ? '0% Backorder' : '100% OK'),
                                      style: AppTypography.labelSm.copyWith(
                                        color: isOverStock
                                            ? const Color(0xFFB45309)
                                            : (allocationPct == 0 ? AppColors.errorRed : AppColors.statusCompletedLabel),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Stock Warning Banner (Conditional)
                      if (isOverStock) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFD97706)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Exceeds stock (${item.availableQty} available in ${item.locationName ?? 'Bay C-09'}). Remainder ${item.quantity - item.availableQty!} units will initiate automatic backorder requisition to Supplier.',
                                  style: AppTypography.bodySm.copyWith(fontSize: 11, color: AppColors.textPrimary),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Saw Station Cutting Instructions Strip
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _editSawInstruction(idx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainerHigh,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.precision_manufacturing, size: 14, color: AppColors.brandCobalt),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.notes?.isNotEmpty ?? false
                                      ? item.notes!
                                      : '45° miter cuts on corners 1-4 · Saw Station 2',
                                  style: AppTypography.labelSm.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                ),
                              ),
                              const Icon(Icons.edit_note, size: 14, color: AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ];
          }),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // G. Card 4: Batch Operational Metrics & Financial Breakdown
  // ─────────────────────────────────────────────────────────────
  Widget _buildBatchMetricsCard(SalesOrderFormState state) {
    final allocPct = state.allocationPercentage.toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [BoxShadow(color: Color(0x0A0F172A), blurRadius: 8, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Batch Metrics',
                  style: AppTypography.headlineSm,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: state.items.isEmpty
                        ? AppColors.recessedContainer
                        : (allocPct < 100 ? const Color(0xFFFEF3C7) : AppColors.statusCompletedContainer),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: state.items.isEmpty
                              ? AppColors.textMuted
                              : (allocPct < 100 ? const Color(0xFFD97706) : AppColors.coldQuenchEmerald),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          state.items.isEmpty ? 'No Items' : '$allocPct% Allocated',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: state.items.isEmpty
                                ? AppColors.textSecondary
                                : (allocPct < 100 ? const Color(0xFFB45309) : AppColors.statusCompletedLabel),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2x2 Operational Metrics Grid
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'PROFILES',
                  '${state.profileLengths} Lengths (${state.profileTotalMeters.toInt()}m)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  'HARDWARE',
                  '${state.hardwareRolls} Rolls (${state.hardwareTotalMeters.toInt()}m)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'TOTAL MASS',
                  '${state.totalTheoreticalMass.toStringAsFixed(1)} kg gross',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  'EST FREIGHT',
                  state.totalTheoreticalMass > 0 ? '1 Flatbed Flatrack' : '-',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Financial Breakdown
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                _buildFinanceRow('Base Extrusion Metal', '\$${state.baseMetalCost.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _buildFinanceRow('Qualicoat Powder Coating', '\$${state.coatingSurcharge.toStringAsFixed(2)}'),
                const SizedBox(height: 6),
                _buildFinanceRow('Gaskets & Ancillary Accessories', '\$${state.accessoryCost.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Estimated Order Total',
                          style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '\$${state.estimatedOrderTotal.toStringAsFixed(2)} USD',
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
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

  Widget _buildMetricTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildFinanceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(amount, style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────
  // H. Sticky Mobile Bottom Action Bar
  // ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(SalesOrderFormState state) {
    final backorders = state.backorderItemsCount;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        boxShadow: [
          BoxShadow(color: Color(0x140F172A), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Left Summary Trigger
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '\$${state.estimatedOrderTotal.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headlineSm.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: state.items.isEmpty
                              ? AppColors.textMuted
                              : (backorders > 0 ? const Color(0xFFD97706) : AppColors.coldQuenchEmerald),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${state.items.length} Items · ${state.items.isEmpty ? 'No Items' : (backorders > 0 ? '$backorders Partial Backorder' : '100% Allocated')}',
                    style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Actions
            Expanded(
              flex: 3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (!state.isLivePhaseEdit) ...[
                    Flexible(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.borderNeutral),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                        onPressed: state.isSubmitting ? null : _handleSaveDraft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bookmark_border, size: 16),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Draft',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    flex: 2,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandCobalt,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        elevation: 2,
                      ),
                      onPressed: state.isSubmitting || !state.canSubmit ? null : _handleSubmitOrder,
                      child: state.isSubmitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    state.isLivePhaseEdit ? 'Save Changes' : 'Submit Order',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodySm.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  state.isLivePhaseEdit ? Icons.check : Icons.arrow_forward,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Pulsing Indicator Dot Widget
// ─────────────────────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  final Color color;

  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: _animation.value),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _animation.value * 0.5),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}
