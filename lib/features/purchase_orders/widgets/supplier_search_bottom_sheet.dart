import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/supplier.dart';
import '../../../data/repositories/supplier_repository.dart';
import '../../../data/mock/mock_data.dart';

class SupplierSearchBottomSheet extends ConsumerStatefulWidget {
  final Supplier? selectedSupplier;
  final ValueChanged<Supplier> onSupplierSelected;

  const SupplierSearchBottomSheet({
    super.key,
    this.selectedSupplier,
    required this.onSupplierSelected,
  });

  static Future<Supplier?> show(
    BuildContext context, {
    Supplier? selectedSupplier,
    required ValueChanged<Supplier> onSupplierSelected,
  }) {
    return showModalBottomSheet<Supplier>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SupplierSearchBottomSheet(
        selectedSupplier: selectedSupplier,
        onSupplierSelected: onSupplierSelected,
      ),
    );
  }

  @override
  ConsumerState<SupplierSearchBottomSheet> createState() =>
      _SupplierSearchBottomSheetState();
}

class _SupplierSearchBottomSheetState
    extends ConsumerState<SupplierSearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  List<Supplier> _suppliers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _suppliers = MockData.suppliers;
    _fetchSuppliers('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fetchSuppliers(query);
    });
  }

  Future<void> _fetchSuppliers(String query) async {
    setState(() => _isLoading = true);
    try {
      final repo = ref.read(supplierRepositoryProvider);
      final results = query.isEmpty
          ? await repo.getSuppliers()
          : await repo.searchSuppliers(query);
      if (mounted) {
        setState(() {
          _suppliers = results.isNotEmpty ? results : MockData.suppliers;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _suppliers = MockData.suppliers.where((s) {
            if (query.isEmpty) return true;
            return s.companyName.toLowerCase().contains(query.toLowerCase()) ||
                s.location.toLowerCase().contains(query.toLowerCase());
          }).toList();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.72,
      decoration: const BoxDecoration(
        color: AppColors.canvasBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Smelter / Supplier',
                      style: AppTypography.headlineSm,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Verified Tier 1 Commercial Extruders',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(context),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Search Box with 300ms Debounce
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outlineVariant, width: 0.8),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search supplier by name or location...',
                  hintStyle: AppTypography.bodySm.copyWith(
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            _fetchSuppliers('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.surfaceContainer),

          // List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.brandPrimary),
                  )
                : _suppliers.isEmpty
                    ? Center(
                        child: Text(
                          'No verified suppliers found',
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _suppliers.length,
                        separatorBuilder: (context, _) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final supplier = _suppliers[index];
                          final isSelected =
                              widget.selectedSupplier?.id == supplier.id;

                          return InkWell(
                            onTap: () {
                              widget.onSupplierSelected(supplier);
                              Navigator.pop(context, supplier);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.surfaceContainer
                                    : AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandPrimary
                                      : AppColors.outlineVariant.withValues(alpha: 0.5),
                                  width: isSelected ? 1.5 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.brandPrimary
                                          : AppColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.corporate_fare,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.brandPrimary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                supplier.companyName,
                                                style: AppTypography.bodyMd.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (supplier.isVerified) ...[
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.verified,
                                                color: AppColors.brandPrimary,
                                                size: 15,
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${supplier.location} · ${supplier.certificationsText.isNotEmpty ? supplier.certificationsText : "ISO 9001/14001"}',
                                          style: AppTypography.labelSm.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        if (supplier.tier != null) ...[
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceContainer,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              supplier.tier!,
                                              style: AppTypography.labelSm.copyWith(
                                                color: AppColors.brandPrimary,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: AppColors.brandPrimary,
                                      size: 22,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
