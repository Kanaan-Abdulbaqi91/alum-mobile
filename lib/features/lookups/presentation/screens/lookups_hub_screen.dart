import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/rbac.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/albar_page_layout.dart';
import '../../data/lookup_presets.dart';
import '../../data/models/lookup_item.dart';
import '../providers/lookups_provider.dart';

class LookupsHubScreen extends ConsumerWidget {
  const LookupsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    final countsAsync = ref.watch(lookupCountsProvider);
    final readableTables = LookupTable.values
        .where((t) => rbac.can('${t.permissionPrefix}:read'))
        .toList();

    return AlbarPageLayout(
      title: 'Master Data & Lookups',
      moduleTag: 'REGISTRIES',
      scrollable: false,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(lookupCountsProvider);
          await ref.read(lookupCountsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Manage tenant-wide aluminum systems, warehouse bays, RAL finishes, item groups, and manufacturer catalogs.',
              style: TextStyle(fontSize: 13.5, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 16),
            for (final table in readableTables) ...[
              _LookupHubCard(
                table: table,
                count: countsAsync.value?[table],
                isLoading: countsAsync.isLoading && !countsAsync.hasValue,
                onTap: () => context.push(AppRoutes.lookupTable(table.apiSegment)),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _LookupHubCard extends StatelessWidget {
  final LookupTable table;
  final int? count;
  final bool isLoading;
  final VoidCallback onTap;

  const _LookupHubCard({
    required this.table,
    required this.count,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(table.icon, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      table.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      table.subtitle,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                    ),
                    if (table.isColor) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final preset in kRalColorPresets.take(5))
                            Container(
                              width: 14,
                              height: 14,
                              margin: const EdgeInsetsDirectional.only(end: 4),
                              decoration: BoxDecoration(
                                color: preset.color,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.slate300, width: 0.8),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.canvasLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '${count ?? 0}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.text,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
