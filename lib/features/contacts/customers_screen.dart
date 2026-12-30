import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'customer_provider.dart';
import 'widgets/customer_app_bar.dart';
import 'widgets/customer_header_bar.dart';
import 'widgets/customer_kpi_strip.dart';
import 'widgets/customer_search_bar.dart';
import 'widgets/customer_filter_chips.dart';
import 'widgets/customer_card.dart';
import 'widgets/customers_empty_state.dart';
import 'widgets/customer_tune_sheet.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSearch() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        110,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerState = ref.watch(customerProvider);
    final notifier = ref.read(customerProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF), // Canvas surface-bright
      body: Stack(
        children: [
          // Main Scrollable Area with Refresh Indicator
          RefreshIndicator(
            color: const Color(0xFF0051D5), // Precision Cobalt
            backgroundColor: Colors.white,
            edgeOffset: 80,
            onRefresh: () => notifier.loadCustomers(refresh: true),
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // Top spacer for sticky app bar
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 64 + MediaQuery.of(context).padding.top + 8,
                  ),
                ),

                // Page Header & Primary Action Button
                SliverToBoxAdapter(
                  child: CustomerHeaderBar(
                    onNewCustomerTap: () => context.go('/customers/form'),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 8),
                ),

                // 3-Column Metric KPI Strip
                SliverToBoxAdapter(
                  child: CustomerKpiStrip(
                    totalAccounts: customerState.totalAccounts,
                    activeOrders: customerState.activeOrdersTotal,
                    exposure: customerState.totalExposure,
                    facilityLimit: customerState.totalFacilityLimit,
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 12),
                ),

                // Search Input
                SliverToBoxAdapter(
                  child: CustomerSearchBar(
                    controller: _searchController,
                    onChanged: (val) => notifier.setSearchQuery(val),
                    onTuneTap: () => CustomerTuneSheet.show(context),
                    onClearTap: () => notifier.setSearchQuery(''),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 10),
                ),

                // Horizontally Scrollable Filter Chips
                SliverToBoxAdapter(
                  child: CustomerFilterChips(
                    activeFilter: customerState.activeFilter,
                    counts: customerState.counts,
                    onFilterSelected: (filter) => notifier.setFilter(filter),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 14),
                ),

                // Customer List or Empty State
                if (customerState.isLoading && !customerState.isRefreshing)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF0051D5),
                        ),
                      ),
                    ),
                  )
                else if (customerState.filteredCustomers.isEmpty)
                  SliverToBoxAdapter(
                    child: CustomersEmptyState(
                      onReset: () {
                        _searchController.clear();
                        notifier.resetFilters();
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final customer = customerState.filteredCustomers[index];
                          return CustomerCard(
                            customer: customer,
                            onTap: () => context.go('/customers/form?id=${customer.id}'),
                          );
                        },
                        childCount: customerState.filteredCustomers.length,
                      ),
                    ),
                  ),

                // Bottom padding for scroll clear
                const SliverToBoxAdapter(
                  child: SizedBox(height: 96),
                ),
              ],
            ),
          ),

          // Sticky Glassmorphic App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: CustomerAppBar(
              onSearchTap: _scrollToSearch,
              onAvatarTap: () => context.go('/more'),
            ),
          ),
        ],
      ),
    );
  }
}
