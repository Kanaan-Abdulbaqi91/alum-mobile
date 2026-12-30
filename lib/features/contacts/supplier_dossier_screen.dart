import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/api_error.dart';
import '../../core/providers/format_settings_provider.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/albar_page_layout.dart';
import '../../core/widgets/permission_gate.dart';
import '../../data/models/supplier.dart';
import '../../data/repositories/supplier_repository.dart';

final supplierDetailProvider = FutureProvider.autoDispose.family<Supplier, String>((ref, id) {
  return ref.watch(supplierRepositoryProvider).getSupplier(id);
});

final supplierOrdersProvider =
    FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, id) {
  return ref.watch(supplierRepositoryProvider).getSupplierOrders(id);
});

/// 3-tab Supplier Dossier matching Web SuppliersPage.tsx (Overview, PO History, Contracts & Certs).
class SupplierDossierScreen extends ConsumerWidget {
  final String supplierId;

  const SupplierDossierScreen({super.key, required this.supplierId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplierAsync = ref.watch(supplierDetailProvider(supplierId));
    final ordersAsync = ref.watch(supplierOrdersProvider(supplierId));

    return AlbarPageLayout(
      title: 'Supplier Dossier',
      moduleTag: 'PROCUREMENT',
      scrollable: false,
      body: supplierAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) {
          final apiErr = AppApiException.fromError(err);
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(apiErr.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(supplierDetailProvider(supplierId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },
        data: (supplier) {
          return DefaultTabController(
            length: 3,
            child: Column(
              children: [
                // Header Summary
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                            foregroundColor: AppColors.primary,
                            child: Text(
                              supplier.initials,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  supplier.companyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${supplier.categoryLabel} · ${supplier.location}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          PermissionGate(
                            permission: 'suppliers:update',
                            child: IconButton(
                              tooltip: 'Edit Supplier',
                              onPressed: () => context.push(
                                AppRoutes.supplierForm(id: supplier.id),
                              ),
                              icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                            ),
                          ),
                          PermissionGate(
                            permission: 'purchase_orders:create',
                            child: ElevatedButton.icon(
                              onPressed: () => context.push(
                                AppRoutes.purchaseOrderNew(supplierId: supplier.id),
                              ),
                              icon: const Icon(Icons.add_shopping_cart, size: 16),
                              label: const Text('New PO'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textMuted,
                        indicatorColor: AppColors.primary,
                        tabs: [
                          Tab(text: 'Overview'),
                          Tab(text: 'PO History'),
                          Tab(text: 'Contracts'),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _OverviewTab(supplier: supplier),
                      _OrdersHistoryTab(
                        ordersAsync: ordersAsync,
                        onRetry: () => ref.invalidate(supplierOrdersProvider(supplierId)),
                      ),
                      _ContractsTab(supplier: supplier),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  final Supplier supplier;
  const _OverviewTab({required this.supplier});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatSettings = ref.watch(formatSettingsProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'PRIMARY LIAISON & CONTACTS',
          rows: [
            ('Contact Person', supplier.contactPerson.isNotEmpty ? supplier.contactPerson : '—'),
            ('Job Title', supplier.jobTitle.isNotEmpty ? supplier.jobTitle : '—'),
            ('Email', supplier.email.isNotEmpty ? supplier.email : '—'),
            ('Phone', supplier.phoneNumber.isNotEmpty ? supplier.phoneNumber : '—'),
            ('WhatsApp', supplier.whatsappNumber.isNotEmpty ? supplier.whatsappNumber : '—'),
            ('Location', supplier.location.isNotEmpty ? supplier.location : '—'),
          ],
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'COMMERCIAL TERMS & LOGISTICS',
          rows: [
            ('Status', supplier.lifecycleStatus),
            ('Qualification Tier', supplier.qualificationTier),
            ('Payment Terms', supplier.paymentTerms),
            ('Credit Limit', formatSettings.formatCurrency(supplier.creditLimit)),
            ('Standard Lead Time', supplier.leadTimeDisplay),
            ('Offloading Gate', supplier.offloadingGate),
          ],
        ),
      ],
    );
  }
}

class _OrdersHistoryTab extends StatelessWidget {
  final AsyncValue<List<Map<String, dynamic>>> ordersAsync;
  final VoidCallback onRetry;
  const _OrdersHistoryTab({required this.ordersAsync, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ordersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppApiException.fromError(err).message),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
      data: (orders) {
        if (orders.isEmpty) {
          return const Center(
            child: Text(
              'No purchase orders recorded for this supplier yet.',
              style: TextStyle(color: AppColors.textMuted),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, idx) {
            final po = orders[idx];
            final poId = po['id']?.toString() ?? '';
            final poNum = (po['po_number'] ?? po['poNumber'] ?? po['code'] ?? 'PO').toString();
            final status = (po['status'] ?? 'draft').toString().toUpperCase();
            final count = po['item_count'] ?? po['itemsCount'] ?? 0;

            return Card(
              elevation: 0,
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              child: ListTile(
                title: Text(poNum, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Items: $count · Status: $status'),
                trailing: const Icon(Icons.chevron_right),
                onTap: poId.isNotEmpty
                    ? () => context.push(AppRoutes.purchaseOrderDetail(poId))
                    : null,
              ),
            );
          },
        );
      },
    );
  }
}

class _ContractsTab extends StatelessWidget {
  final Supplier supplier;
  const _ContractsTab({required this.supplier});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          title: 'COMPLIANCE & REGISTRATION',
          rows: [
            ('Tax / VAT ID', supplier.taxId.isNotEmpty ? supplier.taxId : '—'),
            ('CR Number', supplier.crNumber.isNotEmpty ? supplier.crNumber : '—'),
            ('Verified Vendor', supplier.isVerified ? 'Yes' : 'Pending'),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CERTIFICATIONS & QUALITY STANDARDS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 10),
                if (supplier.certifications.isEmpty)
                  const Text('No certifications listed.', style: TextStyle(color: AppColors.textMuted))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final cert in supplier.certifications)
                        Chip(
                          label: Text(cert, style: const TextStyle(fontSize: 12)),
                          backgroundColor: AppColors.canvasLight,
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;
  const _SectionCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 10),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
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
