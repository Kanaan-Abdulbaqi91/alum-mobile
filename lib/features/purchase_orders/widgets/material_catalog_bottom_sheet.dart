import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/inventory_item.dart';

class CatalogMaterialItem {
  final String id;
  final String code;
  final String name;
  final String category; // 'extrusion', 'gasket', 'hardware'
  final String alloy; // '6063-T6', 'EPDM', 'A2 Stainless'
  final double cutLength; // meters
  final double unitWeight; // kg/pc or kg/roll
  final String bayLocation;
  final String packaging;
  final String directiveNote;
  final String profileType; // 'architecture', 'view_column', 'donut_large', 'hardware'
  final double defaultQty;

  const CatalogMaterialItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.alloy,
    required this.cutLength,
    required this.unitWeight,
    required this.bayLocation,
    required this.packaging,
    required this.directiveNote,
    required this.profileType,
    required this.defaultQty,
  });

  InventoryItem toInventoryItem() {
    return InventoryItem(
      id: id,
      code: code,
      nameEn: name,
      location: bayLocation,
      group: category == 'extrusion'
          ? 'Structural Profiles'
          : (category == 'gasket' ? 'Weatherseals' : 'Hardware'),
      system: alloy,
      height: cutLength,
      quantity: defaultQty,
      lowStockThreshold: 20.0,
    );
  }
}

class MaterialCatalogBottomSheet extends StatefulWidget {
  final void Function(InventoryItem item, double defaultQty, String packaging, String directiveNote, String profileType)?
      onItemAdded;

  const MaterialCatalogBottomSheet({super.key, this.onItemAdded});

  static Future<void> show(
    BuildContext context, {
    required void Function(InventoryItem item, double defaultQty, String packaging, String directiveNote, String profileType)
        onItemAdded,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialCatalogBottomSheet(onItemAdded: onItemAdded),
    );
  }

  @override
  State<MaterialCatalogBottomSheet> createState() =>
      _MaterialCatalogBottomSheetState();
}

class _MaterialCatalogBottomSheetState extends State<MaterialCatalogBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = '';
  String _selectedCategory = 'all'; // 'all', 'extrusion', 'gasket', 'hardware'

  static const List<CatalogMaterialItem> _catalog = [
    CatalogMaterialItem(
      id: 'cat-tb-s65',
      code: 'ALB-TB-S65',
      name: 'Thermal Break Sliding Sash Profile',
      category: 'extrusion',
      alloy: '6063-T6',
      cutLength: 6.50,
      unitWeight: 4.82,
      bayLocation: 'Bay B-04',
      packaging: 'Length 6.50 m',
      directiveNote: 'Mill finish 6063-T6, bundle in export timber crates of 20.',
      profileType: 'architecture',
      defaultQty: 100.0,
    ),
    CatalogMaterialItem(
      id: 'cat-cw-ml50',
      code: 'ALB-CW-ML50',
      name: 'Curtain Wall Heavy Mullion Profile',
      category: 'extrusion',
      alloy: '6063-T6',
      cutLength: 6.00,
      unitWeight: 7.10,
      bayLocation: 'Bay A-12',
      packaging: 'Length 6.00 m',
      directiveNote: 'Mill finish 6063-T6, bundle in export timber crates of 20.',
      profileType: 'view_column',
      defaultQty: 80.0,
    ),
    CatalogMaterialItem(
      id: 'cat-cs-tr45',
      code: 'ALB-CS-TR45',
      name: 'Casement Outer Frame Transom',
      category: 'extrusion',
      alloy: '6063-T6',
      cutLength: 6.00,
      unitWeight: 3.45,
      bayLocation: 'Bay A-08',
      packaging: 'Length 6.00 m',
      directiveNote: 'Mill finish 6063-T6, protective film wrapped.',
      profileType: 'architecture',
      defaultQty: 60.0,
    ),
    CatalogMaterialItem(
      id: 'cat-sl-250',
      code: 'SL-250-TR',
      name: 'Sliding Track Heavy Duty 2.5m',
      category: 'extrusion',
      alloy: '6063-T6',
      cutLength: 6.50,
      unitWeight: 5.20,
      bayLocation: 'Bay B-01',
      packaging: 'Length 6.50 m',
      directiveNote: 'Anodized 15-micron clear surface finish.',
      profileType: 'architecture',
      defaultQty: 50.0,
    ),
    CatalogMaterialItem(
      id: 'cat-gsk-epdm',
      code: 'ALB-GSK-EPDM08',
      name: 'Perimeter EPDM Rubber Gasket',
      category: 'gasket',
      alloy: 'EPDM 70 ShA',
      cutLength: 100.0,
      unitWeight: 1.25,
      bayLocation: 'Bay C-09',
      packaging: 'Roll 100m',
      directiveNote: 'Coiled continuous weatherseal spools in sealed cartons.',
      profileType: 'donut_large',
      defaultQty: 50.0,
    ),
    CatalogMaterialItem(
      id: 'cat-gsk-wth12',
      code: 'ALB-GSK-WTH12',
      name: 'Acoustic Wedge Glazing Seal',
      category: 'gasket',
      alloy: 'EPDM Extruded',
      cutLength: 150.0,
      unitWeight: 2.10,
      bayLocation: 'Bay C-11',
      packaging: 'Roll 150m',
      directiveNote: 'UV-resistant silicone coated co-extrusion.',
      profileType: 'donut_large',
      defaultQty: 30.0,
    ),
    CatalogMaterialItem(
      id: 'cat-hdw-ssm6',
      code: 'ALB-HDW-SSM6',
      name: 'Heavy Structural M6 Anchor Bolts',
      category: 'hardware',
      alloy: 'AISI 316',
      cutLength: 0.08,
      unitWeight: 0.04,
      bayLocation: 'Bay D-02',
      packaging: 'Box of 500 pcs',
      directiveNote: 'Corrosion resistant passivated steel anchors.',
      profileType: 'hardware',
      defaultQty: 250.0,
    ),
    CatalogMaterialItem(
      id: 'cat-hdw-crn90',
      code: 'ALB-HDW-CRN90',
      name: 'Die-Cast Internal Corner Cleats',
      category: 'hardware',
      alloy: 'Zinc-Alloy GD',
      cutLength: 0.05,
      unitWeight: 0.15,
      bayLocation: 'Bay D-05',
      packaging: 'Box of 100 pcs',
      directiveNote: 'Precision CNC drilled 90-degree corner joins.',
      profileType: 'hardware',
      defaultQty: 100.0,
    ),
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = query.trim().toLowerCase();
      });
    });
  }

  List<CatalogMaterialItem> get _filteredItems {
    return _catalog.where((item) {
      final matchesCategory = _selectedCategory == 'all' || item.category == _selectedCategory;
      if (!matchesCategory) return false;

      if (_searchQuery.isEmpty) return true;
      return item.name.toLowerCase().contains(_searchQuery) ||
          item.code.toLowerCase().contains(_searchQuery) ||
          item.alloy.toLowerCase().contains(_searchQuery) ||
          item.bayLocation.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.canvasBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag Handle & Header
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineVariant,
                borderRadius: BorderRadius.circular(9999),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Material to Order',
                      style: AppTypography.headlineSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Select profiles, gaskets, or mill hardware',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.textSecondary,
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Close sheet',
                ),
              ],
            ),
          ),

          // Search Bar (Debounced 300ms)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.6)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: const InputDecoration(
                        hintText: 'Search SKU, profile name, alloy...',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                      child: const Icon(Icons.cancel, size: 16, color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ),

          // Segmented Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildCategoryChip('all', 'All Items'),
                const SizedBox(width: 6),
                _buildCategoryChip('extrusion', 'Extrusions (Profiles)'),
                const SizedBox(width: 6),
                _buildCategoryChip('gasket', 'Gaskets'),
                const SizedBox(width: 6),
                _buildCategoryChip('hardware', 'Hardware & Fasteners'),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.surfaceContainer),

          // Catalog Items List
          Expanded(
            child: _filteredItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 40, color: AppColors.textSecondary),
                        const SizedBox(height: 8),
                        Text('No materials match your query', style: AppTypography.bodyMd),
                        const SizedBox(height: 4),
                        Text('Try adjusting filters or search terms',
                            style: AppTypography.labelSm.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredItems.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      return _buildCatalogCard(item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String categoryId, String label) {
    final isSelected = _selectedCategory == categoryId;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedCategory = categoryId;
        });
      },
      borderRadius: BorderRadius.circular(9999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandDark : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(
            color: isSelected ? AppColors.brandDark : AppColors.outlineVariant.withValues(alpha: 0.6),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogCard(CatalogMaterialItem item) {
    IconData iconData;
    switch (item.profileType) {
      case 'architecture':
        iconData = Icons.architecture;
        break;
      case 'view_column':
        iconData = Icons.view_column;
        break;
      case 'donut_large':
        iconData = Icons.donut_large;
        break;
      default:
        iconData = Icons.hardware;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.4), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile cross-section container
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(iconData, color: AppColors.brandPrimary, size: 20),
              ),
              const SizedBox(width: 10),

              // Title, SKU & Specs
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppTypography.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          item.code,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.brandPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.alloy,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.bayLocation,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Dimensional Specs & Add Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      item.category == 'gasket'
                          ? 'Roll 100m'
                          : 'Cut: ${item.cutLength.toStringAsFixed(2)} m',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Mass: ${item.unitWeight.toStringAsFixed(2)} kg',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onItemAdded?.call(
                      item.toInventoryItem(),
                      item.defaultQty,
                      item.packaging,
                      item.directiveNote,
                      item.profileType,
                    );
                    Navigator.pop(context);
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 14),
                      const SizedBox(width: 4),
                      Text('+ Add to PO', style: AppTypography.labelSm.copyWith(color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
