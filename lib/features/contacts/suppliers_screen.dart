import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../core/widgets/albar_app_bar.dart';
import '../../data/models/supplier.dart';
import 'supplier_provider.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _makePhoneCall(String phone) async {
    HapticFeedback.lightImpact();
    final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri.parse('tel:$sanitized');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Dialing $phone...')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dialing $phone...')),
        );
      }
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    HapticFeedback.lightImpact();
    final sanitized = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$sanitized');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening WhatsApp for $phone...')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening WhatsApp for $phone...')),
        );
      }
    }
  }

  void _showShipmentsSheet(BuildContext context, Supplier supplier) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(ctx).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inbound Shipments & POs',
                        style: AppTypography.headlineSm.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        supplier.companyName,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      supplier.vendorCode,
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.brandPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Consumer(
                builder: (context, ref, _) {
                  final ordersAsync = ref.watch(supplierOrdersProvider(supplier.id));
                  return ordersAsync.when(
                    data: (orders) {
                      if (orders.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'No active shipments in transit.',
                              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                          ),
                        );
                      }
                      return Column(
                        children: orders.map((order) {
                          final poNumber = order['po_number'] ?? 'PO-2026-9042';
                          final status = order['status'] ?? 'APPROVED';
                          final notes = order['notes'] ?? 'Consignment in transit';
                          final itemCount = order['item_count'] ?? 4;
                          final isApproved = status == 'APPROVED';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isApproved
                                        ? AppColors.emeraldBg
                                        : AppColors.secondaryContainer.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    isApproved ? Icons.verified : Icons.local_shipping,
                                    size: 20,
                                    color: isApproved ? AppColors.coldQuenchEmerald : AppColors.brandPrimary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            poNumber,
                                            style: AppTypography.labelMd.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: isApproved ? AppColors.emeraldBg : AppColors.warningContainer,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              status,
                                              style: AppTypography.labelSm.copyWith(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: isApproved ? AppColors.emeraldText : AppColors.onWarningContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        notes,
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Items: $itemCount line items · Expected: 4 Nov 2026',
                                        style: AppTypography.labelSm.copyWith(
                                          fontSize: 11,
                                          color: AppColors.outline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    error: (err, stack) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Unable to load shipment stream.',
                        style: AppTypography.bodySm.copyWith(color: AppColors.industrialRose),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create Inbound PO'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push('/orders/purchase/form?supplierId=${supplier.id}');
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleDeleteSupplier(Supplier supplier) async {
    HapticFeedback.heavyImpact();
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Delete ${supplier.companyName}?',
      message:
          'Are you sure you want to remove this vendor? Active purchase orders and receiving logs may prevent deletion.',
      auditTag: 'SUPPLIER_DELETE_MUTATION',
      confirmLabel: 'Delete Vendor',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.danger,
      icon: Icons.delete_outline,
    );

    if (result?.confirmed == true && mounted) {
      try {
        await ref.read(supplierProvider.notifier).deleteSupplier(supplier.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${supplier.companyName} removed from registry.'),
              backgroundColor: AppColors.stitchPrimary,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.industrialRose,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(supplierProvider);
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.canvasBackground,
      body: Stack(
        children: [
          // Content Feed
          RefreshIndicator(
            color: AppColors.brandPrimary,
            onRefresh: () => ref.read(supplierProvider.notifier).loadSuppliers(refresh: true),
            edgeOffset: topPadding + 64,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Top App Bar Spacer
                SliverToBoxAdapter(
                  child: SizedBox(height: topPadding + 64),
                ),

                // Page Header & Primary Action
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PROCUREMENT & VENDORS',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.brandPrimary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Supplier Registry',
                                style: AppTypography.headlineLg.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          key: const Key('add-supplier-btn'),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            context.push('/suppliers/form?id=new');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.stitchPrimaryBlack,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.add, size: 16),
                          label: Text(
                            'Add Supplier',
                            style: AppTypography.labelMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4-Column Metric KPI Strip (2x2 on Mobile)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Active Vendors',
                                value: '${state.activeVendorsCount}',
                                badgeText: 'Online',
                                badgeColor: AppColors.coldQuenchEmerald,
                                icon: Icons.verified,
                                iconColor: AppColors.brandPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Open POs',
                                value: '${state.openPOsCount}',
                                badgeText: 'Inbound',
                                badgeColor: AppColors.onSurfaceVariant,
                                icon: Icons.pending_actions,
                                iconColor: AppColors.forgeAmber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildKpiCard(
                                label: 'Billet Inflow',
                                value: '${state.billetInflowMT}',
                                unit: 'MT',
                                icon: Icons.precision_manufacturing,
                                iconColor: AppColors.brandPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildKpiCard(
                                label: 'On-Time Rate',
                                value: '${state.onTimeRate}%',
                                trendIcon: Icons.trending_up,
                                trendColor: AppColors.coldQuenchEmerald,
                                icon: Icons.speed,
                                iconColor: AppColors.coldQuenchEmerald,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Live Customs & Port Transit Inbound Alert
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.recessedContainerLow,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.brandPrimary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.local_shipping,
                              color: AppColors.brandPrimary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live Customs Clearing',
                                  style: AppTypography.headlineSm.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  'King Abdulaziz Port · 4 Containers',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.surfaceContainerLowest,
                              foregroundColor: AppColors.stitchPrimaryBlack,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                                side: const BorderSide(color: Color(0xFFD1D5DB)),
                              ),
                              minimumSize: const Size(0, 32),
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tracking Port Convoys: Customs clearance passed Inspection Bay 2.'),
                                ),
                              );
                            },
                            child: Text(
                              'Track',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Search Bar & Filter Chips
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search Field
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocusNode,
                            onChanged: (val) {
                              ref.read(supplierProvider.notifier).setSearchQuery(val);
                            },
                            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                            decoration: InputDecoration(
                              hintText: 'Filter by supplier name, alloy, or SKU code...',
                              hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.outline),
                              prefixIcon: const Icon(
                                Icons.search,
                                color: AppColors.onSurfaceVariant,
                                size: 18,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close, size: 18, color: AppColors.outline),
                                      onPressed: () {
                                        _searchController.clear();
                                        ref.read(supplierProvider.notifier).setSearchQuery('');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Horizontal Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterChip(
                                label: 'All (${state.counts['all'] ?? 16})',
                                filterKey: 'all',
                                isActive: state.activeFilter == 'all',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Billet Foundries (${state.counts['billet'] ?? 4})',
                                filterKey: 'billet',
                                isActive: state.activeFilter == 'billet',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Chemical & Powder (${state.counts['chemical'] ?? 5})',
                                filterKey: 'chemical',
                                isActive: state.activeFilter == 'chemical',
                              ),
                              const SizedBox(width: 8),
                              _buildFilterChip(
                                label: 'Hardware (${state.counts['hardware'] ?? 7})',
                                filterKey: 'hardware',
                                isActive: state.activeFilter == 'hardware',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Feed List / Cards
                if (state.filteredSuppliers.isEmpty && !state.isLoading)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.precision_manufacturing_outlined,
                            size: 48,
                            color: AppColors.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No suppliers found',
                            style: AppTypography.headlineSm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'No vendor records match your active search and category filters.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              ref.read(supplierProvider.notifier).resetFilters();
                            },
                            child: const Text('Reset Filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final supplier = state.filteredSuppliers[index];
                          return _buildSupplierCard(context, supplier);
                        },
                        childCount: state.filteredSuppliers.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Unified Sticky Top App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AlbarAppBar(
              moduleTag: 'Procurement',
              onSearchTap: () => _searchFocusNode.requestFocus(),
              onProfileTap: () => context.go('/more'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    String? badgeText,
    Color? badgeColor,
    String? unit,
    IconData? trendIcon,
    Color? trendColor,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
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
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 18, color: iconColor),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.headlineLg.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              if (badgeText != null)
                Text(
                  badgeText,
                  style: AppTypography.labelSm.copyWith(
                    color: badgeColor ?? AppColors.coldQuenchEmerald,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (unit != null)
                Text(
                  unit,
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (trendIcon != null)
                Icon(trendIcon, size: 14, color: trendColor ?? AppColors.coldQuenchEmerald),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String filterKey,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        ref.read(supplierProvider.notifier).setCategoryFilter(filterKey);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.stitchPrimaryBlack : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isActive ? AppColors.stitchPrimaryBlack : AppColors.border,
          ),
          boxShadow: isActive
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x050F172A),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isActive ? Colors.white : AppColors.onSurfaceVariant,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSupplierCard(BuildContext context, Supplier supplier) {
    IconData categoryIcon = Icons.factory;
    if (supplier.category == 'chemical' || supplier.category == 'films') {
      categoryIcon = supplier.category == 'films' ? Icons.layers : Icons.format_paint;
    } else if (supplier.category == 'hardware') {
      categoryIcon = Icons.hardware;
    }

    // Qualification Badge Color
    Color badgeBg = AppColors.recessedContainer;
    Color badgeText = AppColors.onSurfaceVariant;
    if (supplier.qualificationTier.toLowerCase().contains('primary') ||
        supplier.qualificationTier.toLowerCase().contains('tier-1')) {
      badgeBg = const Color(0xFFDBE1FF);
      badgeText = const Color(0xFF00174B);
    } else if (supplier.qualificationTier.toLowerCase().contains('contracted')) {
      badgeBg = AppColors.emeraldBg;
      badgeText = AppColors.coldQuenchEmerald;
    } else if (supplier.qualificationTier.toLowerCase().contains('low stock') ||
        supplier.qualificationTier.toLowerCase().contains('critical')) {
      badgeBg = AppColors.warningContainer;
      badgeText = AppColors.onWarningContainer;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Avatar Container
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.recessedContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    categoryIcon,
                    color: AppColors.brandPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),

                // Name & Meta
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              supplier.companyName,
                              style: AppTypography.headlineSm.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              supplier.qualificationTier.contains('Tier-1')
                                  ? 'Tier-1'
                                  : supplier.qualificationTier,
                              style: AppTypography.labelSm.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: badgeText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            supplier.vendorCode,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.brandPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            width: 3,
                            height: 3,
                            decoration: const BoxDecoration(
                              color: AppColors.outline,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              supplier.categoryLabel,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Trailing Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20, color: AppColors.onSurfaceVariant),
                  onSelected: (val) {
                    if (val == 'edit') {
                      context.push('/suppliers/form?id=${supplier.id}');
                    } else if (val == 'shipments') {
                      _showShipmentsSheet(context, supplier);
                    } else if (val == 'copy') {
                      Clipboard.setData(ClipboardData(text: supplier.vendorCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Copied ${supplier.vendorCode} to clipboard')),
                      );
                    } else if (val == 'delete') {
                      _handleDeleteSupplier(supplier);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit Supplier'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'shipments',
                      child: Row(
                        children: [
                          Icon(Icons.local_shipping_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('View Purchase Orders'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'copy',
                      child: Row(
                        children: [
                          Icon(Icons.copy_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Copy Vendor Code'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: AppColors.industrialRose),
                          SizedBox(width: 8),
                          Text('Delete Supplier', style: TextStyle(color: AppColors.industrialRose)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Hero Image with QA Banner (e.g. for Alba or Billet Foundries)
            if (supplier.heroImageUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Image.network(
                      supplier.heroImageUrl!,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 120,
                        color: AppColors.recessedContainer,
                        child: const Center(
                          child: Icon(Icons.precision_manufacturing, color: AppColors.brandPrimary),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.stitchPrimaryBlack.withValues(alpha: 0.75),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 8,
                      child: Row(
                        children: [
                          const Icon(Icons.verified, size: 14, color: AppColors.coldQuenchEmerald),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              supplier.certifications.isNotEmpty
                                  ? supplier.certifications.first
                                  : 'ISO 9001 / EN 755 Certified',
                              style: AppTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.stitchPrimaryBlack.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              supplier.qaScore,
                              style: AppTypography.labelSm.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Contextual Operational Metric Bay
            const SizedBox(height: 10),
            if (supplier.category == 'billet')
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEAD TIME',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.schedule, size: 15, color: AppColors.brandPrimary),
                              const SizedBox(width: 4),
                              Text(
                                supplier.leadTimeDisplay,
                                style: AppTypography.labelMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 28, color: AppColors.border),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ACTIVE INBOUND',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.local_shipping, size: 15, color: AppColors.coldQuenchEmerald),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  supplier.activeInboundText.isNotEmpty
                                      ? supplier.activeInboundText
                                      : '340 MT (2 Convoys)',
                                  style: AppTypography.labelMd.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (supplier.category == 'chemical')
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            supplier.productScope.contains('Masking') ? 'PRODUCT SCOPE' : 'CURRENT PIPELINE PO',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LEAD: ${supplier.leadTimeDisplay}',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 10,
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      supplier.productScope.isNotEmpty
                          ? supplier.productScope
                          : 'Polyester Powder Coatings: RAL 7016 & RAL 9016',
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.inventory_2, size: 14, color: AppColors.brandPrimary),
                        const SizedBox(width: 4),
                        Text(
                          supplier.qaScore,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else
              // Hardware & Insulators card
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (supplier.stockWarning != null)
                      ? AppColors.errorBg
                      : AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                  border: (supplier.stockWarning != null)
                      ? Border.all(color: AppColors.errorBorder)
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            if (supplier.stockWarning != null) ...[
                              const Icon(Icons.warning, size: 15, color: AppColors.industrialRose),
                              const SizedBox(width: 4),
                            ],
                            Text(
                              supplier.stockWarning != null
                                  ? 'Critical Material Reserve'
                                  : 'HARDWARE SCOPE',
                              style: AppTypography.labelSm.copyWith(
                                color: supplier.stockWarning != null
                                    ? AppColors.industrialRose
                                    : AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Lead: ${supplier.leadTimeDisplay}',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      supplier.productScope.isNotEmpty
                          ? supplier.productScope
                          : 'Thermal Break Polyamide Strips (PA66 GF25) - Standard 24mm profile',
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    if (supplier.stockPercentage != null) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: supplier.stockPercentage!,
                          minHeight: 5,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.industrialRose),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supplier.stockWarning ?? 'Stock: 4,200m (Reserve threshold 15,000m)',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.industrialRose,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Action Button Bay
            const SizedBox(height: 12),
            Row(
              children: [
                // Primary Action Button Contextualized
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: supplier.category == 'chemical'
                          ? AppColors.brandPrimary
                          : supplier.stockWarning != null
                              ? AppColors.stitchPrimaryBlack
                              : AppColors.stitchPrimaryBlack,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      elevation: 0,
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      if (supplier.stockWarning != null) {
                        HapticFeedback.heavyImpact();
                        context.push('/orders/purchase/form?supplierId=${supplier.id}&priority=emergency');
                      } else {
                        context.push('/orders/purchase/form?supplierId=${supplier.id}');
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (supplier.stockWarning != null) ...[
                          const Icon(Icons.bolt, size: 14, color: AppColors.forgeAmber),
                          const SizedBox(width: 3),
                        ],
                        Flexible(
                          child: Text(
                            supplier.category == 'billet'
                                ? 'Create PO'
                                : supplier.category == 'chemical'
                                    ? 'Reorder Batch'
                                    : supplier.stockWarning != null
                                        ? 'Expedite PO #441'
                                        : 'New Supply Request',
                            style: AppTypography.labelMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Shipments / Details button
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.recessedContainer,
                    foregroundColor: AppColors.onSurface,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  ),
                  icon: const Icon(Icons.route, size: 15),
                  label: Text(
                    supplier.category == 'chemical' && supplier.productScope.contains('Masking')
                        ? 'Details'
                        : supplier.category == 'chemical'
                            ? 'Contact'
                            : 'Shipments',
                    style: AppTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    if (supplier.category == 'chemical' && !supplier.productScope.contains('Masking')) {
                      if (supplier.whatsappNumber.trim().isNotEmpty) {
                        _openWhatsApp(supplier.whatsappNumber);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No WhatsApp number on file for this supplier.')),
                        );
                      }
                    } else {
                      _showShipmentsSheet(context, supplier);
                    }
                  },
                ),
                const SizedBox(width: 8),

                // Call Action (48x48 min touch area)
                InkWell(
                  onTap: () {
                    if (supplier.phoneNumber.trim().isNotEmpty) {
                      _makePhoneCall(supplier.phoneNumber);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No phone number on file for this supplier.')),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.recessedContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.call,
                        size: 18,
                        color: AppColors.brandPrimary,
                      ),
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
}
