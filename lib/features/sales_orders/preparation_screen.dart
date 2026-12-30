import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/network/api_error.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/group_items.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/sales_order.dart';
import '../../data/repositories/sales_order_repository.dart';
import 'sales_orders_provider.dart';
import 'widgets/order_updated_banner.dart';

class SalesOrderPreparationScreen extends ConsumerStatefulWidget {
  final String orderId;

  const SalesOrderPreparationScreen({
    super.key,
    required this.orderId,
  });

  @override
  ConsumerState<SalesOrderPreparationScreen> createState() =>
      _SalesOrderPreparationScreenState();
}

/// Backwards-compatibility alias for routes referencing PreparationScreen
typedef PreparationScreen = SalesOrderPreparationScreen;

class _SalesOrderPreparationScreenState
    extends ConsumerState<SalesOrderPreparationScreen> {
  SalesOrder? _order;
  List<ItemGroupBucket<SalesOrderItem>> _groups = const [];
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};
  final Map<String, TextEditingController> _groupWeightControllers = {};
  final Map<String, bool> _checkedItems = {};
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final c in _groupWeightControllers.values) {
      c.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(salesOrderRepositoryProvider);
      final order = await repo.getOrder(widget.orderId);
      if (!mounted) return;
      _initializeOrder(order);
    } catch (_) {
      if (!mounted) return;
      final fallback = MockData.salesOrders.firstWhere(
        (o) => o.id == widget.orderId || o.orderNumber == widget.orderId,
        orElse: () => MockData.salesOrders.first,
      );
      _initializeOrder(fallback);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _initializeOrder(SalesOrder order) {
    for (final c in _groupWeightControllers.values) {
      c.dispose();
    }
    _groupWeightControllers.clear();
    _itemKeys.clear();
    _checkedItems.clear();

    _order = order;
    _hasUnsavedChanges = false;
    _notesController.text = order.notes ?? '';

    _groups = groupByItemGroup<SalesOrderItem>(
      order.items,
      ungroupedLabel: 'Ungrouped Items',
      getGroupInfo: (i) => ItemGroupInfo(
        id: i.groupId,
        name: i.effectiveGroupName,
      ),
    );

    for (final item in order.items) {
      _itemKeys[item.id] = GlobalKey();
      _checkedItems[item.id] = item.preparedChecked;
    }

    final existingWeightsByKey = {
      for (final gw in order.groupWeights) gw.groupKey: gw.actualWeight,
    };

    for (final bucket in _groups) {
      double initialWeight = existingWeightsByKey[bucket.key] ?? 0.0;
      // Legacy fallback: sum item actualWeight if groupWeights has no entry
      if (initialWeight <= 0) {
        final legacySum = bucket.items.fold<double>(
          0.0,
          (sum, item) => sum + (item.actualWeight ?? 0.0),
        );
        if (legacySum > 0) {
          initialWeight = legacySum;
        }
      }
      final controller = TextEditingController(
        text: initialWeight > 0 ? initialWeight.toStringAsFixed(2) : '',
      );
      controller.addListener(() {
        if (mounted) {
          setState(() => _hasUnsavedChanges = true);
        }
      });
      _groupWeightControllers[bucket.key] = controller;
    }
  }

  int get _totalItemsCount => _order?.items.length ?? 0;

  int get _checkedCount =>
      _checkedItems.values.where((checked) => checked).length;

  int get _weighedGroupsCount {
    return _groups.where((g) {
      final raw = _groupWeightControllers[g.key]?.text.trim() ?? '';
      final val = double.tryParse(raw);
      return val != null && val > 0;
    }).length;
  }

  bool get _allItemsChecked =>
      _totalItemsCount > 0 && _checkedCount == _totalItemsCount;

  bool get _allGroupsWeighed =>
      _groups.isNotEmpty && _weighedGroupsCount == _groups.length;

  bool get _canSubmitToReview =>
      _allItemsChecked && _allGroupsWeighed && !_isSaving;

  double get _progressRatio {
    final totalUnits = _totalItemsCount + _groups.length;
    if (totalUnits == 0) return 0.0;
    return ((_checkedCount + _weighedGroupsCount) / totalUnits).clamp(0.0, 1.0);
  }

  double _groupEstimatedWeight(ItemGroupBucket<SalesOrderItem> bucket) {
    return bucket.items.fold<double>(0.0, (sum, i) => sum + i.estimatedWeight);
  }

  double get _totalEstimatedWeight =>
      _groups.fold<double>(0.0, (sum, g) => sum + _groupEstimatedWeight(g));

  double get _totalActualWeight {
    return _groups.fold<double>(0.0, (sum, g) {
      final val =
          double.tryParse(_groupWeightControllers[g.key]?.text.trim() ?? '') ??
              0.0;
      return sum + (val > 0 ? val : 0.0);
    });
  }

  List<Map<String, dynamic>> _buildGroupWeightsPayload() {
    return _groups.map((g) {
      final w =
          double.tryParse(_groupWeightControllers[g.key]?.text.trim() ?? '') ??
              0.0;
      return <String, dynamic>{
        'groupKey': g.key,
        if (g.groupId != null) 'groupId': g.groupId,
        if (!g.isUngrouped) 'groupName': g.label,
        'actualWeight': w,
      };
    }).toList();
  }

  List<Map<String, dynamic>> _buildCheckedItemsPayload() {
    final items = _order?.items ?? const <SalesOrderItem>[];
    return items
        .map((item) => <String, dynamic>{
              'id': item.id,
              'checked': _checkedItems[item.id] == true,
            })
        .toList();
  }

  void _toggleGroupCheckAll(ItemGroupBucket<SalesOrderItem> bucket) {
    final allChecked =
        bucket.items.every((item) => _checkedItems[item.id] == true);
    setState(() {
      for (final item in bucket.items) {
        _checkedItems[item.id] = !allChecked;
      }
      _hasUnsavedChanges = true;
    });
  }

  void _autoFillGroupWeight(ItemGroupBucket<SalesOrderItem> bucket) {
    final est = _groupEstimatedWeight(bucket);
    if (est <= 0) return;
    final ctrl = _groupWeightControllers[bucket.key];
    if (ctrl != null) {
      ctrl.text = est.toStringAsFixed(2);
      setState(() => _hasUnsavedChanges = true);
    }
  }

  Future<void> _handleSaveDraft() async {
    if (_order == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final repo = ref.read(salesOrderRepositoryProvider);
      await repo.updateStatus(
        _order!.id,
        'preparation',
        expectedUpdatedAt: _order!.updatedAt,
        groupWeights: _buildGroupWeightsPayload(),
        checkedItems: _buildCheckedItemsPayload(),
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );
      if (!mounted) return;
      _hasUnsavedChanges = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preparation progress saved.'),
          backgroundColor: AppColors.actionPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadOrder();
    } on OrderConflictException catch (conflict) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(conflict.message),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
      await _loadOrder();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleSubmitReadyForReview() async {
    if (_order == null || _isSaving) return;

    if (!_allItemsChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please check all items ($_checkedCount/$_totalItemsCount checked) before submitting to QA Review.',
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!_allGroupsWeighed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a valid actual weight (> 0 kg) for every item group ($_weighedGroupsCount/${_groups.length} weighed).',
          ),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Submit Preparation & Group Weights',
      message:
          'You are submitting verified checklist items and per-group scale weights (${_totalActualWeight.toStringAsFixed(2)} kg) for order ${_order!.orderNumber}. This transitions the order to QA Review.',
      confirmLabel: 'Confirm & Send to Review',
      cancelLabel: 'Back to Scales',
      auditTag: 'AUDIT · PREPARATION COMPLETE',
      severity: ConfirmationSeverity.standard,
      icon: Icons.scale_outlined,
    );

    if (result?.confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(salesOrderRepositoryProvider);
      await repo.updateStatus(
        _order!.id,
        'review',
        expectedUpdatedAt: _order!.updatedAt,
        groupWeights: _buildGroupWeightsPayload(),
        checkedItems: _buildCheckedItemsPayload(),
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );

      ref.read(salesOrdersNotifierProvider.notifier).updateOrderLocal(
            _order!.id,
            _order!.copyWith(
              status: SalesOrderStatus.review,
              actualScaleMass: _totalActualWeight,
            ),
          );
      ref.invalidate(salesOrderDetailProvider(_order!.id));

      if (!mounted) return;
      _hasUnsavedChanges = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order ${_order!.orderNumber} sent to QA Review.',
          ),
          backgroundColor: AppColors.coldQuenchEmerald,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } on OrderConflictException catch (conflict) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(conflict.message),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
      await _loadOrder();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiErr.message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleClose() async {
    if (_hasUnsavedChanges) {
      final res = await showGlobalConfirmationBottomSheet(
        context,
        title: 'Discard Unsaved Changes?',
        message:
            'You have unsaved checklist or group weight entries. Discarding will lose your changes.',
        confirmLabel: 'Discard Changes',
        cancelLabel: 'Keep Editing',
        severity: ConfirmationSeverity.danger,
        icon: Icons.warning_amber_rounded,
      );
      if (res?.confirmed == true && mounted) {
        context.pop();
      }
    } else {
      context.pop();
    }
  }

  void _appendPackagingNote(String text) {
    setState(() {
      final current = _notesController.text.trim();
      _notesController.text = current.isEmpty ? '$text;' : '$current $text;';
      _hasUnsavedChanges = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.precisionSlateCanvas,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.precisionSlateAccent),
        ),
      );
    }

    final order = _order!;
    final currentUser = ref.watch(authProvider).user;

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleClose();
      },
      child: Scaffold(
        backgroundColor: AppColors.precisionSlateCanvas,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.close,
                color: AppColors.precisionSlateTextPrimary, size: 22),
            onPressed: _handleClose,
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PREPARATION & WEIGHING',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionMuted.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                order.orderNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.precisionSlateTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Reload Order',
              icon: const Icon(Icons.refresh,
                  color: AppColors.precisionSlateTextSecondary, size: 20),
              onPressed: _loadOrder,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(color: AppColors.precisionSlateBorder, height: 1),
          ),
        ),
        body: Column(
          children: [
            _buildProgressTrackerStrip(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.brandCobalt,
                onRefresh: _loadOrder,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OrderUpdatedBanner(
                        order: order,
                        currentUser: currentUser,
                        onDismissed: _loadOrder,
                      ),
                      _buildOrderSummaryCard(order),
                      const SizedBox(height: 14),
                      for (final bucket in _groups) ...[
                        _buildGroupCard(bucket),
                        const SizedBox(height: 14),
                      ],
                      _buildTotalsSummaryCard(),
                      const SizedBox(height: 14),
                      _buildPackingNotesCard(),
                    ],
                  ),
                ),
              ),
            ),
            _buildStickyBottomDock(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTrackerStrip() {
    final isComplete = _allItemsChecked && _allGroupsWeighed;
    final pctText = '${(_progressRatio * 100).toInt()}%';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppColors.precisionSlateRecessed,
        border: Border(
          bottom: BorderSide(color: AppColors.precisionSlateBorder, width: 1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isComplete
                      ? AppColors.success
                      : AppColors.precisionSlateAccent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'CHECKED $_checkedCount/$_totalItemsCount · GROUPS $_weighedGroupsCount/${_groups.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                    color: AppColors.precisionSlateTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                pctText,
                style: AppTypography.tabular.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: isComplete
                      ? AppColors.success
                      : AppColors.precisionSlateAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progressRatio,
              minHeight: 6,
              backgroundColor: const Color(0xFFDCE9FF),
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete ? AppColors.success : AppColors.precisionSlateAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryCard(SalesOrder order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.precisionSlateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOMER',
                      style: AppTypography.captionMuted.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.customerName ?? 'Customer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.precisionSlateTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (order.isPainting) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.statusPaintingBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.statusPaintingBorder),
                  ),
                  child: Text(
                    order.color ?? 'PAINTING',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.statusPaintingBorder,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (order.preparerName != null && order.preparerName!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.badge_outlined,
                    size: 14, color: AppColors.precisionSlateTextSecondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    'Preparer: ${order.preparerName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.precisionSlateTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupCard(ItemGroupBucket<SalesOrderItem> bucket) {
    final checkedInGroup =
        bucket.items.where((i) => _checkedItems[i.id] == true).length;
    final allInGroupChecked =
        bucket.items.isNotEmpty && checkedInGroup == bucket.items.length;
    final estWeight = _groupEstimatedWeight(bucket);
    final controller = _groupWeightControllers[bucket.key]!;
    final actualVal = double.tryParse(controller.text.trim());
    double? variance;
    bool isWithinTolerance = true;
    if (actualVal != null && actualVal > 0 && estWeight > 0) {
      variance = ((actualVal - estWeight) / estWeight) * 100.0;
      isWithinTolerance = variance.abs() <= 3.0;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.precisionSlateBorder),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(15, 23, 42, 0.04),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Group Header
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: const BoxDecoration(
              color: AppColors.precisionSlateRecessed,
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
              border: Border(
                bottom: BorderSide(color: AppColors.precisionSlateBorder),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      bucket.isUngrouped
                          ? Icons.category_outlined
                          : Icons.folder_outlined,
                      size: 16,
                      color: AppColors.brandCobalt,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        bucket.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.precisionSlateTextPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: allInGroupChecked
                            ? const Color(0xFFECFDF5)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: allInGroupChecked
                              ? const Color(0xFFA7F3D0)
                              : AppColors.precisionSlateBorder,
                        ),
                      ),
                      child: Text(
                        '$checkedInGroup/${bucket.items.length}',
                        style: AppTypography.tabular.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: allInGroupChecked
                              ? const Color(0xFF047857)
                              : AppColors.precisionSlateTextSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    InkWell(
                      onTap: () => _toggleGroupCheckAll(bucket),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border:
                              Border.all(color: AppColors.precisionSlateBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              allInGroupChecked
                                  ? Icons.deselect
                                  : Icons.done_all,
                              size: 14,
                              color: AppColors.brandCobalt,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              allInGroupChecked ? 'Uncheck All' : 'Check All',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.brandCobalt,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _autoFillGroupWeight(bucket),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border:
                              Border.all(color: AppColors.precisionSlateBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_fix_high,
                              size: 14,
                              color: AppColors.precisionSlatePrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Auto-Fill Est. Wt',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.precisionSlatePrimary,
                                fontWeight: FontWeight.w700,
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

          // Items List
          for (int i = 0; i < bucket.items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                color: AppColors.precisionSlateBorder,
              ),
            _buildItemCheckRow(bucket.items[i]),
          ],

          // Group Weight Footer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(11)),
              border: Border(
                top: BorderSide(color: AppColors.precisionSlateBorder),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GROUP EST. WEIGHT',
                        style: AppTypography.captionMuted.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${estWeight.toStringAsFixed(2)} kg',
                        style: AppTypography.tabular.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.precisionSlateTextPrimary,
                        ),
                      ),
                      if (variance != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${variance >= 0 ? '+' : ''}${variance.toStringAsFixed(1)}% ${isWithinTolerance ? '(Within ±3%)' : '(Exceeds ±3%)'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.tabular.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isWithinTolerance
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'ACTUAL WEIGHT',
                      style: AppTypography.captionMuted.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 116,
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: variance != null && !isWithinTolerance
                              ? const Color(0xFFDC2626)
                              : (actualVal != null && actualVal > 0
                                  ? const Color(0xFF059669)
                                  : AppColors.precisionSlateBorder),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              textAlign: TextAlign.end,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: AppTypography.tabular.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.precisionSlateTextPrimary,
                              ),
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'kg',
                            style: AppTypography.tabular.copyWith(
                              fontSize: 11,
                              color: AppColors.precisionSlateTextSecondary,
                            ),
                          ),
                        ],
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

  Widget _buildItemCheckRow(SalesOrderItem item) {
    final checked = _checkedItems[item.id] == true;

    return InkWell(
      key: _itemKeys[item.id],
      onTap: () {
        setState(() {
          _checkedItems[item.id] = !checked;
          _hasUnsavedChanges = true;
        });
      },
      child: Container(
        color: checked ? const Color(0xFFF0FDF4) : Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: checked,
              activeColor: const Color(0xFF059669),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onChanged: (val) {
                setState(() {
                  _checkedItems[item.id] = val == true;
                  _hasUnsavedChanges = true;
                });
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.itemCode ?? item.item.code,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.tabular.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandCobalt,
                          ),
                        ),
                      ),
                      if ((item.bayLocation ?? item.item.location)
                          .isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '· ${item.bayLocation ?? item.item.location}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.captionMuted
                                .copyWith(fontSize: 11),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.itemName ?? item.item.nameEn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.precisionSlateTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Qty: ${item.quantity.toInt()} pcs · Len: ${item.height.toStringAsFixed(2)} m · Est: ${item.estimatedWeight.toStringAsFixed(2)} kg',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.captionMuted.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsSummaryCard() {
    final totalEst = _totalEstimatedWeight;
    final totalAct = _totalActualWeight;
    final variance =
        totalEst > 0 && totalAct > 0 ? ((totalAct - totalEst) / totalEst) * 100 : null;
    final withinTol = variance == null || variance.abs() <= 3.0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.precisionSlateBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL ESTIMATED',
                  style: AppTypography.captionMuted.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  '${totalEst.toStringAsFixed(2)} kg',
                  style: AppTypography.tabular.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'TOTAL ACTUAL',
                  style: AppTypography.captionMuted.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  '${totalAct.toStringAsFixed(2)} kg',
                  style: AppTypography.tabular.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.brandCobalt,
                  ),
                ),
                if (variance != null)
                  Text(
                    '${variance >= 0 ? '+' : ''}${variance.toStringAsFixed(1)}%',
                    style: AppTypography.tabular.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: withinTol
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackingNotesCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.precisionSlateBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workshop Packing Notes',
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildQuickNoteChip('+ Strapped pallet', 'Strapped on pallet'),
              _buildQuickNoteChip('+ Foam interleaves', 'Foam interleaves added'),
              _buildQuickNoteChip('+ Tags clear', 'Tag inspection clear'),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notesController,
            maxLines: 2,
            onChanged: (_) => _hasUnsavedChanges = true,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.precisionSlateTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Add packaging or scale remarks (optional)...',
              filled: true,
              fillColor: AppColors.precisionSlateRecessed,
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickNoteChip(String label, String value) {
    return InkWell(
      onTap: () => _appendPackagingNote(value),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.precisionSlateRecessed,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.precisionSlateBorder),
        ),
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildStickyBottomDock() {
    final ready = _allItemsChecked && _allGroupsWeighed;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        12 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.precisionSlateBorder),
        ),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.06),
            blurRadius: 10,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ready ? Icons.check_circle : Icons.info_outline,
                size: 14,
                color: ready
                    ? const Color(0xFF059669)
                    : AppColors.precisionSlateAccent,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  ready
                      ? 'ALL ITEMS CHECKED & GROUPS WEIGHED'
                      : 'Check all items & weigh all groups to submit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.tabular.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    color: ready
                        ? const Color(0xFF059669)
                        : AppColors.precisionSlateAccent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.precisionSlateTextPrimary,
                    side:
                        const BorderSide(color: AppColors.precisionSlateBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: const Size(0, 46),
                  ),
                  onPressed: _isSaving ? null : _handleSaveDraft,
                  child: const Text(
                    'Save Draft',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.precisionSlatePrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: const Size(0, 46),
                    elevation: 0,
                  ),
                  onPressed:
                      _canSubmitToReview ? _handleSubmitReadyForReview : null,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Send to Review',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
