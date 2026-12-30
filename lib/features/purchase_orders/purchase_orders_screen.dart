import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/albar_app_bar.dart';
import '../../data/models/supplier.dart';
import '../../data/models/user.dart';
import '../../data/repositories/supplier_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'purchase_orders_provider.dart';
import 'widgets/purchase_order_card.dart';

class PurchaseOrdersScreen extends ConsumerStatefulWidget {
  final bool hideAppBar;

  const PurchaseOrdersScreen({
    super.key,
    this.hideAppBar = false,
  });

  @override
  ConsumerState<PurchaseOrdersScreen> createState() =>
      _PurchaseOrdersScreenState();
}

class _PurchaseOrdersScreenState extends ConsumerState<PurchaseOrdersScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  String _currentStatus = 'All';
  DateTimeRange? _selectedDateRange;

  final List<Map<String, String>> _statusTabs = const [
    {'key': 'All', 'label': 'All Orders', 'count': '86'},
    {'key': 'draft', 'label': 'Draft', 'count': '6'},
    {'key': 'in_review', 'label': 'In Review', 'count': '12'},
    {'key': 'confirmed', 'label': 'Confirmed', 'count': '18'},
    {'key': 'received', 'label': 'Received', 'count': '56'},
    {'key': 'cancelled', 'label': 'Cancelled', 'count': '4'},
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(purchaseOrdersNotifierProvider.notifier).fetchOrders();
    }
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      ref.read(purchaseOrdersNotifierProvider.notifier).updateFilters(
            status: _currentStatus,
            q: query.trim(),
          );
    });
  }

  void _onStatusTabSelected(String statusKey) {
    if (_currentStatus == statusKey) return;
    HapticFeedback.selectionClick();
    setState(() => _currentStatus = statusKey);
    ref.read(purchaseOrdersNotifierProvider.notifier).updateFilters(
          status: statusKey,
          q: _searchController.text.trim(),
        );
  }

  String _formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  void _showDatePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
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
      setState(() => _selectedDateRange = picked);
      ref.read(purchaseOrdersNotifierProvider.notifier).updateFilters(
            status: _currentStatus,
            q: _searchController.text.trim(),
            dateFrom: _formatIsoDate(picked.start),
            dateTo: _formatIsoDate(picked.end),
          );
    }
  }

  Future<void> _openFilterDialog() async {
    final currentState = ref.read(purchaseOrdersNotifierProvider);
    List<Supplier> suppliers = const [];
    List<User> users = const [];
    try {
      suppliers = await ref.read(supplierRepositoryProvider).getSuppliers(limit: 100);
    } catch (_) {}
    try {
      users = await ref.read(userRepositoryProvider).getUsers(limit: 100);
    } catch (_) {}

    if (!mounted) return;

    String? tempSupplierId = currentState.supplierId;
    String? tempSupplierName = currentState.supplierName;
    String? tempOfficerId = currentState.responsibleUserId;
    String? tempOfficerName = currentState.responsibleUserName;
    String? tempDateFrom = currentState.dateFrom;
    String? tempDateTo = currentState.dateTo;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Filter Procurement Orders',
                            style: AppTypography.headlineSm.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempSupplierId = null;
                              tempSupplierName = null;
                              tempOfficerId = null;
                              tempOfficerName = null;
                              tempDateFrom = null;
                              tempDateTo = null;
                            });
                          },
                          child: const Text('Clear All'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Supplier Filter
                    Text('Supplier', style: AppTypography.labelMd),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String?>(
                      initialValue: suppliers.any((s) => s.id == tempSupplierId)
                          ? tempSupplierId
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.borderNeutral),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Suppliers'),
                        ),
                        ...suppliers.map(
                          (s) => DropdownMenuItem<String?>(
                            value: s.id,
                            child: Text(
                              s.companyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setSheetState(() {
                          tempSupplierId = val;
                          tempSupplierName = val == null
                              ? null
                              : suppliers.where((s) => s.id == val).firstOrNull?.companyName;
                        });
                      },
                    ),
                    const SizedBox(height: 14),

                    // Responsible Officer Filter
                    Text('Responsible Officer', style: AppTypography.labelMd),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String?>(
                      initialValue: users.any((u) => u.id == tempOfficerId)
                          ? tempOfficerId
                          : null,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.borderNeutral),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Officers'),
                        ),
                        ...users.map(
                          (u) => DropdownMenuItem<String?>(
                            value: u.id,
                            child: Text(
                              u.name.isNotEmpty ? u.name : u.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setSheetState(() {
                          tempOfficerId = val;
                          tempOfficerName = val == null
                              ? null
                              : users.where((u) => u.id == val).firstOrNull?.name;
                        });
                      },
                    ),
                    const SizedBox(height: 14),

                    // Date Range Filter
                    Text('Expected Arrival Date Range', style: AppTypography.labelMd),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDateRangePicker(
                                context: ctx,
                                firstDate: DateTime(2023),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setSheetState(() {
                                  tempDateFrom = _formatIsoDate(picked.start);
                                  tempDateTo = _formatIsoDate(picked.end);
                                });
                              }
                            },
                            icon: const Icon(Icons.date_range, size: 16),
                            label: Text(
                              (tempDateFrom != null && tempDateTo != null)
                                  ? '$tempDateFrom → $tempDateTo'
                                  : 'Select Date Range',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        if (tempDateFrom != null || tempDateTo != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              setSheetState(() {
                                tempDateFrom = null;
                                tempDateTo = null;
                              });
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.actionPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            if (tempDateFrom != null && tempDateTo != null) {
                              final s = DateTime.tryParse(tempDateFrom!);
                              final e = DateTime.tryParse(tempDateTo!);
                              _selectedDateRange = (s != null && e != null)
                                  ? DateTimeRange(start: s, end: e)
                                  : null;
                            } else {
                              _selectedDateRange = null;
                            }
                          });
                          ref.read(purchaseOrdersNotifierProvider.notifier).updateFilters(
                                status: _currentStatus,
                                q: _searchController.text.trim(),
                                supplierId: tempSupplierId,
                                supplierName: tempSupplierName,
                                responsibleUserId: tempOfficerId,
                                responsibleUserName: tempOfficerName,
                                dateFrom: tempDateFrom,
                                dateTo: tempDateTo,
                                clearSupplier: tempSupplierId == null,
                                clearResponsibleUser: tempOfficerId == null,
                                clearDateRange: tempDateFrom == null && tempDateTo == null,
                              );
                        },
                        child: const Text('Apply Filter Directives'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onScanBarcode() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.qr_code_scanner, color: AppColors.brandCobalt, size: 20),
            SizedBox(width: 8),
            Text('Opening Dock QR/Barcode Hardware Scanner...'),
          ],
        ),
        backgroundColor: AppColors.primaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(purchaseOrdersNotifierProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.canvasBackground,
      appBar: widget.hideAppBar ? null : const AlbarAppBar(),
      body: RefreshIndicator(
        color: AppColors.brandCobalt,
        backgroundColor: Colors.white,
        onRefresh: () => ref
            .read(purchaseOrdersNotifierProvider.notifier)
            .fetchOrders(refresh: true),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // 1. Procurement Registry & Page Title Header (matching Sales Order)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROCUREMENT REGISTRY',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.brandCobalt,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Purchase Orders',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineLg.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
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
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: AppColors.borderNeutral),
                        ),
                      ),
                      icon: const Icon(Icons.download, size: 16, color: AppColors.brandCobalt),
                      label: Text(
                        'Report',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Downloading purchase order report & manifest...'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 2. Yard Inbound Telemetry Banner (matching Sales Order banner)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: InkWell(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Opening Facility Logistics Yard Map (Bay 1-6)...'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.recessedContainer,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.recessedContainerHigh),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.brandCobalt,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.local_shipping,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bay 4 Inbound Queue Active',
                                style: AppTypography.bodySm.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Next scheduled arrival at 14:30 AST · 850 MT inbound',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: AppColors.brandCobalt,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. KPI Metrology Strip (matching Sales Order 3-card strip)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _buildKpiStrip(state),
              ),
            ),

            // 4. Search & Filter Controls (matching Sales Order layout)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    // Search Bar
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderNeutral),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x080F172A),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: AppTypography.bodyMd,
                          decoration: InputDecoration(
                            hintText: 'PO Number, Supplier, Spec...',
                            hintStyle: AppTypography.bodyMd.copyWith(
                              color: AppColors.textTertiary,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 18,
                              color: AppColors.textTertiary,
                            ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_searchController.text.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear, size: 16),
                                    onPressed: () {
                                      _searchController.clear();
                                      _onSearchChanged('');
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.document_scanner_outlined,
                                    size: 18,
                                  ),
                                  color: AppColors.brandCobalt,
                                  onPressed: _onScanBarcode,
                                ),
                              ],
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 11,
                              horizontal: 8,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Date Filter Pill
                    InkWell(
                      onTap: _showDatePicker,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderNeutral),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: AppColors.brandCobalt,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedDateRange != null ? 'Filtered' : 'Feb 2026',
                              style: AppTypography.labelSm.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Filter Modal Trigger with active filter count badge
                    InkWell(
                      onTap: _openFilterDialog,
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: state.activeFilterCount > 0
                                  ? AppColors.recessedContainer
                                  : AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: state.activeFilterCount > 0
                                    ? AppColors.brandCobalt
                                    : AppColors.borderNeutral,
                              ),
                            ),
                            child: Icon(
                              Icons.tune,
                              size: 18,
                              color: state.activeFilterCount > 0
                                  ? AppColors.brandCobalt
                                  : AppColors.textPrimary,
                            ),
                          ),
                          if (state.activeFilterCount > 0)
                            Positioned(
                              top: -5,
                              right: -5,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.brandCobalt,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${state.activeFilterCount}',
                                  style: AppTypography.labelSm.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 5. Horizontal Status Filter Tabs with Live Badges (matching Sales Order)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _statusTabs.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final tab = _statusTabs[index];
                      final isSelected =
                          _currentStatus.toLowerCase() == tab['key']!.toLowerCase();
                      final count = tab['count']!;

                      return InkWell(
                        onTap: () => _onStatusTabSelected(tab['key']!),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.actionPrimary
                                : AppColors.recessedContainer,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.actionPrimary
                                  : AppColors.borderNeutral,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                tab['label']!.toUpperCase(),
                                style: AppTypography.labelSm.copyWith(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.2)
                                      : AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  count,
                                  style: AppTypography.labelSm.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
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
            ),

            // 6. Purchase Order Cards List
            if (state.orders.isEmpty && state.isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.brandCobalt),
                ),
              )
            else if (state.orders.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.recessedContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.inbox_outlined,
                          size: 32,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Purchase Orders Found',
                        style: AppTypography.headlineSm.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try clearing search filters or changing status tab.',
                        style: AppTypography.bodySm,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == state.orders.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              color: AppColors.brandCobalt,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      }
                      final order = state.orders[index];
                      return PurchaseOrderCard(
                        order: order,
                        currentUser: authState.user,
                        onStatusChanged: () {
                          ref
                              .read(purchaseOrdersNotifierProvider.notifier)
                              .fetchOrders(refresh: true);
                        },
                      );
                    },
                    childCount: state.orders.length + (state.hasMore ? 1 : 0),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.actionPrimary,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () => context.push('/orders/purchase/form'),
        icon: const Icon(Icons.add, size: 20),
        label: Text(
          'New PO',
          style: AppTypography.labelMd.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // ── 3-Column KPI Metrology Strip (mimicking Sales Order) ─────
  Widget _buildKpiStrip(PurchaseOrdersState state) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.recessedContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Row(
        children: [
          // Total POs / Active
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Total POs',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.trending_up,
                        size: 16,
                        color: AppColors.brandCobalt,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${state.orders.length > 20 ? state.orders.length : 86}',
                    style: AppTypography.monoDisplay.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '+4 today',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.coldQuenchEmerald,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // In Transit
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'In Transit',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.local_shipping_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '18',
                    style: AppTypography.monoDisplay.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '850 MT',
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

          // Urgent / Overdue
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x080F172A),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Urgent',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDC2626),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '4',
                    style: AppTypography.monoDisplay.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Critical SLA',
                    style: AppTypography.labelSm.copyWith(
                      color: const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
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
}
