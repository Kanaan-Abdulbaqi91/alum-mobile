import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/albar_page_layout.dart';
import '../../data/models/alert_item.dart';
import 'presentation/providers/alerts_provider.dart';
import 'presentation/widgets/action_toast_banner.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchToggle() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        ref.read(alertsProvider.notifier).setSearchQuery('');
      }
    });
  }

  void _openQuickPoCritical() {
    HapticFeedback.mediumImpact();
    context.push('/orders/purchase/form?fromAlerts=critical');
  }

  void _openBulkReorderAll() {
    HapticFeedback.mediumImpact();
    context.push('/orders/purchase/form?fromAlerts=all');
  }

  void _openSingleItemReorder(AlertItem alert) {
    HapticFeedback.mediumImpact();
    final deficit = alert.deficit;
    context.push(
      '/orders/purchase/form?itemId=${Uri.encodeComponent(alert.id)}&qty=$deficit',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(alertsProvider);
    final notifier = ref.read(alertsProvider.notifier);
    final locale = ref.watch(localeProvider);
    final langCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? locale.languageCode;

    return AlbarPageLayout(
      brandTitle: 'Alum Pro',
      onSearchTap: _handleSearchToggle,
      scrollable: false,
      backgroundColor: AppColors.canvasLight,
      body: Stack(
        children: [
          RefreshIndicator(
            color: AppColors.stitchSecondary,
            backgroundColor: AppColors.surfaceContainerLowest,
            onRefresh: () => notifier.syncTelemetry(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // Header Section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'INVENTORY REPLENISHMENT',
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
                                'Low Stock Alerts',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.headlineLg.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Refresh alerts',
                          onPressed: state.isSyncing
                              ? null
                              : () => notifier.syncTelemetry(),
                          icon: state.isSyncing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.brandCobalt,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded,
                                  color: AppColors.brandCobalt),
                        ),
                      ],
                    ),
                  ),
                ),

                // Expandable Search Bar
                if (_isSearchVisible)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.onSurface),
                        onChanged: (val) => notifier.setSearchQuery(val),
                        decoration: InputDecoration(
                          hintText: 'Search by item name, code, location...',
                          hintStyle: AppTypography.bodySm
                              .copyWith(color: AppColors.outline),
                          prefixIcon: const Icon(Icons.search,
                              size: 20, color: AppColors.outline),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    notifier.setSearchQuery('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surfaceContainerLowest,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: AppColors.outlineVariant
                                    .withValues(alpha: 0.5)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                                color: AppColors.outlineVariant
                                    .withValues(alpha: 0.5)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                                color: AppColors.stitchSecondary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Filter Pills Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill(
                            label: 'All (${state.totalCount})',
                            selected: state.selectedFilter == AlertsFilter.all,
                            onTap: () => notifier.setFilter(AlertsFilter.all),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: 'Critical (${state.criticalCount})',
                            selected:
                                state.selectedFilter == AlertsFilter.critical,
                            accentColor: AppColors.industrialRose,
                            onTap: () =>
                                notifier.setFilter(AlertsFilter.critical),
                          ),
                          const SizedBox(width: 8),
                          _buildFilterPill(
                            label: 'Warning (${state.warningCount})',
                            selected:
                                state.selectedFilter == AlertsFilter.warning,
                            accentColor: AppColors.forgeAmber,
                            onTap: () =>
                                notifier.setFilter(AlertsFilter.warning),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 6)),

                // Content
                if (state.isLoading && state.alerts.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.brandCobalt),
                    ),
                  )
                else if (state.filteredAlerts.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 32),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderNeutral),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.verified_outlined,
                              size: 40,
                              color: AppColors.coldQuenchEmerald,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'All Stock Levels Healthy',
                              style: AppTypography.headlineSm.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.errorMessage ??
                                  'No low-stock items match your current filter.',
                              textAlign: TextAlign.center,
                              style: AppTypography.bodySm
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final alert = state.filteredAlerts[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildAlertCard(alert, langCode),
                          );
                        },
                        childCount: state.filteredAlerts.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 110)),
              ],
            ),
          ),

          // Toast Banner
          ActionToastBanner(
            message: state.toastMessage,
            onDismiss: () => notifier.dismissToast(),
          ),

          // Sticky Reorder Action Footer
          if (state.totalCount > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildReorderFooter(state),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterPill({
    required String label,
    required bool selected,
    Color accentColor = AppColors.actionPrimary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? accentColor : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accentColor : AppColors.borderNeutral,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildAlertCard(AlertItem alert, String langCode) {
    final isCrit = alert.isCritical;
    final accentColor =
        isCrit ? AppColors.industrialRose : AppColors.forgeAmber;
    final badgeBg = isCrit ? AppColors.roseBg : AppColors.amberBg;
    final badgeBorder = isCrit ? AppColors.roseBorder : AppColors.amberBorder;
    final badgeText = isCrit ? AppColors.roseText : AppColors.amberText;
    final deficit = alert.deficit;
    final displayName = alert.localizedName(langCode);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderNeutral),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row: Severity Badge + Item Code + Deficit Badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: badgeBorder),
                          ),
                          child: Text(
                            isCrit ? 'CRITICAL' : 'WARNING',
                            style: AppTypography.labelSm.copyWith(
                              color: badgeText,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              alert.itemCode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.recessedContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              'Deficit: $deficit',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.brandCobalt,
                                fontWeight: FontWeight.w700,
                                fontSize: 10.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Item Name
                    Text(
                      displayName,
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Location & System
                    Text(
                      '${alert.location} · ${alert.system}',
                      style: AppTypography.bodySm
                          .copyWith(color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),

                    // Stock Metrics Strip
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildMetricChip(
                          'On Hand: ${alert.quantity.toInt()}',
                          color: accentColor,
                        ),
                        _buildMetricChip(
                          'Min: ${alert.threshold.toInt()}',
                        ),
                        if (alert.reservedQuantity != null &&
                            alert.reservedQuantity! > 0)
                          _buildMetricChip(
                            'Reserved: ${alert.reservedQuantity!.toInt()}',
                          ),
                        if (alert.metricWeight != null &&
                            alert.metricWeight! > 0)
                          _buildMetricChip(
                            '${alert.metricWeight!.toStringAsFixed(2)} kg/m',
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Single Item Reorder CTA
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.actionPrimary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _openSingleItemReorder(alert),
                        icon: const Icon(Icons.add_shopping_cart_rounded,
                            size: 16),
                        label: Text(
                          'Reorder Item (+$deficit)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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

  Widget _buildMetricChip(String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderNeutral),
      ),
      child: Text(
        text,
        style: AppTypography.labelSm.copyWith(
          color: color ?? AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildReorderFooter(AlertsState state) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.canvasLight.withValues(alpha: 0.94),
            border: Border(
              top: BorderSide(
                color: AppColors.outlineVariant.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  if (state.criticalCount > 0) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openQuickPoCritical,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.industrialRose,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 17),
                        label: Text(
                          'Quick PO (${state.criticalCount})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openBulkReorderAll,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.actionPrimary,
                        side: const BorderSide(color: AppColors.actionPrimary),
                        backgroundColor: AppColors.surfaceContainerLowest,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.playlist_add_rounded, size: 18),
                      label: Text(
                        'Bulk Reorder (${state.totalCount})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.actionPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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
