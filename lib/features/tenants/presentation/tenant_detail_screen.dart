import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/albar_page_layout.dart';
import '../../../data/models/tenant_models.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/tenant_repository.dart';
import 'tenants_provider.dart';

/// 4-tab Super Admin Tenant Detail screen: Overview, Users, Invitations, Settings & Feature Flags.
class TenantDetailScreen extends ConsumerWidget {
  final String tenantId;

  const TenantDetailScreen({super.key, required this.tenantId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundleAsync = ref.watch(tenantDetailProvider(tenantId));

    return AlbarPageLayout(
      title: 'Tenant Details',
      moduleTag: 'SUPER ADMIN',
      scrollable: false,
      body: bundleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppApiException.fromError(err).message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.invalidate(tenantDetailProvider(tenantId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (bundle) {
          return DefaultTabController(
            length: 4,
            child: Column(
              children: [
                Container(
                  color: AppColors.white,
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          bundle.tenant.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${bundle.tenant.slug} · ${bundle.tenant.isActive ? "Active" : "Suspended"}',
                        ),
                      ),
                      const TabBar(
                        isScrollable: true,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.textMuted,
                        tabs: [
                          Tab(text: 'Overview'),
                          Tab(text: 'Users'),
                          Tab(text: 'Invitations'),
                          Tab(text: 'Settings & Flags'),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _OverviewTab(bundle: bundle),
                      _UsersTab(tenantId: tenantId, bundle: bundle),
                      _InvitationsTab(tenantId: tenantId, bundle: bundle),
                      _SettingsFlagsTab(tenantId: tenantId, bundle: bundle),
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

class _OverviewTab extends StatelessWidget {
  final TenantDetailBundle bundle;
  const _OverviewTab({required this.bundle});

  @override
  Widget build(BuildContext context) {
    final t = bundle.tenant;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
              children: [
                _Row('Tenant Name', t.name),
                _Row('Schema Slug', t.slug),
                _Row('Status', t.isActive ? 'Active' : 'Suspended'),
                _Row('Total Users', '${bundle.users.length}'),
                _Row('Pending Invitations', '${bundle.invitations.where((i) => i.status == InvitationStatus.pending).length}'),
                _Row('Enabled Feature Flags', '${bundle.features.where((f) => f.isEnabled).length} / ${bundle.features.length}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UsersTab extends ConsumerWidget {
  final String tenantId;
  final TenantDetailBundle bundle;
  const _UsersTab({required this.tenantId, required this.bundle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bundle.users.isEmpty) {
      return const Center(child: Text('No users in this tenant.', style: TextStyle(color: AppColors.textMuted)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bundle.users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final u = bundle.users[idx];
        return Card(
          elevation: 0,
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          child: SwitchListTile(
            title: Text(u.name.isNotEmpty ? u.name : u.email, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${u.email} · ${u.displayRole}'),
            value: u.isActive,
            onChanged: (next) async {
              try {
                await ref.read(tenantRepositoryProvider).updateTenantUser(tenantId, u.id, isActive: next);
                ref.invalidate(tenantDetailProvider(tenantId));
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppApiException.fromError(e).message)),
                  );
                }
              }
            },
          ),
        );
      },
    );
  }
}

class _InvitationsTab extends ConsumerWidget {
  final String tenantId;
  final TenantDetailBundle bundle;
  const _InvitationsTab({required this.tenantId, required this.bundle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (bundle.invitations.isEmpty) {
      return const Center(child: Text('No invitations found.', style: TextStyle(color: AppColors.textMuted)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bundle.invitations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final inv = bundle.invitations[idx];
        return Card(
          elevation: 0,
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ListTile(
            title: Text(inv.email, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${inv.role.displayLabel} · ${inv.status.name.toUpperCase()}'),
            trailing: inv.status == InvitationStatus.pending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Resend',
                        icon: const Icon(Icons.send_outlined, size: 20),
                        onPressed: () async {
                          await ref.read(tenantRepositoryProvider).resendInvitation(tenantId, inv.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invitation resent.')),
                            );
                          }
                        },
                      ),
                      IconButton(
                        tooltip: 'Revoke',
                        icon: const Icon(Icons.delete_outline, color: AppColors.statusCancelledBorder, size: 20),
                        onPressed: () async {
                          await ref.read(tenantRepositoryProvider).revokeInvitation(tenantId, inv.id);
                          ref.invalidate(tenantDetailProvider(tenantId));
                        },
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }
}

class _SettingsFlagsTab extends ConsumerWidget {
  final String tenantId;
  final TenantDetailBundle bundle;
  const _SettingsFlagsTab({required this.tenantId, required this.bundle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'TENANT FEATURE FLAGS',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textMuted, letterSpacing: 0.7),
        ),
        const SizedBox(height: 8),
        for (final flag in bundle.features)
          Card(
            elevation: 0,
            color: AppColors.white,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: SwitchListTile(
              title: Text(flag.displayLabel, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(flag.featureKey, style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5)),
              value: flag.isEnabled,
              onChanged: (next) async {
                try {
                  await ref.read(tenantRepositoryProvider).setTenantFeature(tenantId, flag.featureKey, next);
                  ref.invalidate(tenantDetailProvider(tenantId));
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppApiException.fromError(e).message)),
                    );
                  }
                }
              },
            ),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}
