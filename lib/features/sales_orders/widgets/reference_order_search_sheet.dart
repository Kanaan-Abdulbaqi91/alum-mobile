import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/sales_order.dart';
import '../../../data/repositories/sales_order_repository.dart';

/// Debounced autocomplete bottom sheet for selecting or clearing a Reference Sales Order.
class ReferenceOrderSearchSheet extends ConsumerStatefulWidget {
  final String? excludeOrderId;
  final String? currentReferenceNumber;
  final VoidCallback? onClear;

  const ReferenceOrderSearchSheet({
    super.key,
    this.excludeOrderId,
    this.currentReferenceNumber,
    this.onClear,
  });

  static Future<SalesOrderReference?> show(
    BuildContext context, {
    String? excludeOrderId,
    String? currentReferenceNumber,
    VoidCallback? onClear,
  }) {
    return showModalBottomSheet<SalesOrderReference>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReferenceOrderSearchSheet(
        excludeOrderId: excludeOrderId,
        currentReferenceNumber: currentReferenceNumber,
        onClear: onClear,
      ),
    );
  }

  @override
  ConsumerState<ReferenceOrderSearchSheet> createState() =>
      _ReferenceOrderSearchSheetState();
}

class _ReferenceOrderSearchSheetState
    extends ConsumerState<ReferenceOrderSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  List<SalesOrderReference> _results = const [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _runSearch('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _runSearch(q.trim());
    });
  }

  Future<void> _runSearch(String query) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await ref.read(salesOrderRepositoryProvider).searchOrders(
            query,
            excludeId: widget.excludeOrderId,
            limit: 20,
          );
      if (!mounted) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to search orders';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderNeutral,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                const Icon(Icons.link, color: AppColors.brandCobalt, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Link Reference Sales Order',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headlineSm,
                  ),
                ),
                if (widget.currentReferenceNumber != null &&
                    widget.currentReferenceNumber!.isNotEmpty &&
                    widget.onClear != null)
                  TextButton(
                    onPressed: () {
                      widget.onClear!.call();
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        color: AppColors.errorRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onQueryChanged,
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'Search by SO number or customer...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _runSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.recessedContainerLow,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.borderNeutral),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.borderNeutral),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.borderNeutral),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.brandCobalt,
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              style: AppTypography.bodySm
                                  .copyWith(color: AppColors.errorRed),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () =>
                                  _runSearch(_searchController.text.trim()),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Text(
                              'No matching sales orders found',
                              style: AppTypography.bodySm
                                  .copyWith(color: AppColors.textSecondary),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: _results.length,
                            separatorBuilder: (_, __) => const Divider(
                              height: 1,
                              color: AppColors.borderNeutral,
                            ),
                            itemBuilder: (context, index) {
                              final refOrder = _results[index];
                              final statusStyle = refOrder.status != null
                                  ? AppColors.getStatusStyle(refOrder.status!)
                                  : null;
                              return ListTile(
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.recessedContainerLow,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 18,
                                    color: AppColors.brandCobalt,
                                  ),
                                ),
                                title: Text(
                                  refOrder.orderNumber.isNotEmpty
                                      ? refOrder.orderNumber
                                      : refOrder.id,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelMd.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: refOrder.customerName != null &&
                                        refOrder.customerName!.isNotEmpty
                                    ? Text(
                                        refOrder.customerName!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      )
                                    : null,
                                trailing: statusStyle != null
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusStyle.container,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                              color: statusStyle.border),
                                        ),
                                        child: Text(
                                          statusStyle.label.toUpperCase(),
                                          style: AppTypography.labelSm.copyWith(
                                            color: statusStyle.text,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      )
                                    : null,
                                onTap: () => Navigator.of(context).pop(refOrder),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
