import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/albar_page_layout.dart';
import '../../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../../data/models/tenant_models.dart';
import 'tenants_provider.dart';

class TenantsListScreen extends ConsumerStatefulWidget {
  const TenantsListScreen({super.key});

  @override
  ConsumerState<TenantsListScreen> createState() => _TenantsListScreenState();
}

class _TenantsListScreenState extends ConsumerState<TenantsListScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = 'all'; // all | active | suspended

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmToggle(TenantSummary tenant) async {
    final nextActive = !tenant.isActive;
    final res = await showGlobalConfirmationBottomSheet(
      context,
      title: nextActive ? 'Activate "${tenant.name}"?' : 'Suspend "${tenant.name}"?',
      message: nextActive
          ? 'Users in this organization will regain access immediately.'
          : 'All users in this workspace will be signed out and blocked until reactivated.',
      confirmLabel: nextActive ? 'Activate' : 'Suspend',
      cancelLabel: 'Cancel',
      severity: nextActive ? ConfirmationSeverity.warning : ConfirmationSeverity.danger,
      icon: nextActive ? Icons.check_circle_outline : Icons.block_rounded,
    );
    if (res?.confirmed != true || !mounted) return;

    try {
      await ref.read(tenantsListProvider.notifier).toggleActive(tenant.id, nextActive);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(nextActive ? 'Tenant activated.' : 'Tenant suspended.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppApiException.fromError(e).message),
            backgroundColor: AppColors.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenantsAsync = ref.watch(tenantsListProvider);

    return AlbarPageLayout(
      title: 'Tenants',
      moduleTag: 'SUPER ADMIN',
      scrollable: false,
      body: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(AppRoutes.tenantCreate),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_business_outlined),
          label: const Text('New Tenant'),
        ),
        body: tenantsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 48, color: AppColors.textMuted),
                  const SizedBox(height: 12),
                  Text(AppApiException.fromError(err).message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => ref.read(tenantsListProvider.notifier).refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (tenants) {
            final activeCount = tenants.where((t) => t.isActive).length;
            final suspendedCount = tenants.length - activeCount;

            final filtered = tenants.where((t) {
              if (_statusFilter == 'active' && !t.isActive) return false;
              if (_statusFilter == 'suspended' && t.isActive) return false;
              if (_query.isNotEmpty) {
                return t.name.toLowerCase().contains(_query) ||
                    t.slug.toLowerCase().contains(_query);
              }
              return true;
            }).toList();

            return RefreshIndicator(
              onRefresh: () => ref.read(tenantsListProvider.notifier).refresh(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                children: [
                  Row(
                    children: [
                      _KpiPill('Total', '${tenants.length}', AppColors.primary),
                      const SizedBox(width: 8),
                      _KpiPill('Active', '$activeCount', const Color(0xFF059669)),
                      const SizedBox(width: 8),
                      _KpiPill('Suspended', '$suspendedCount', AppColors.statusCancelledBorder),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search tenants by name or slug...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final opt in const [('all', 'All'), ('active', 'Active'), ('suspended', 'Suspended')])
                        ChoiceChip(
                          label: Text(opt.$2),
                          selected: _statusFilter == opt.$1,
                          onSelected: (_) => setState(() => _statusFilter = opt.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('No tenants match your filters.', style: TextStyle(color: AppColors.textMuted)),
                      ),
                    )
                  else
                    for (final tenant in filtered) ...[
                      Card(
                        elevation: 0,
                        color: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: tenant.isActive
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFFEF2F2),
                            foregroundColor: tenant.isActive
                                ? const Color(0xFF059669)
                                : const Color(0xFFDC2626),
                            child: const Icon(Icons.domain_rounded, size: 20),
                          ),
                          title: Text(tenant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${tenant.slug} · ${tenant.userCount} users · ${tenant.isActive ? "Active" : "Suspended"}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: tenant.isActive,
                                onChanged: (_) => _confirmToggle(tenant),
                              ),
                              const Icon(Icons.chevron_right, color: AppColors.textMuted),
                            ],
                          ),
                          onTap: () => context.push(AppRoutes.tenantDetail(tenant.id)),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _KpiPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _KpiPill(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
