import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../data/models/item_model.dart';
import '../../data/models/lookup_models.dart';
import '../../data/repositories/inventory_repository.dart';
import '../providers/inventory_provider.dart';
import '../../theme/inventory_theme.dart';

/// AlBar Mobile - New Inventory Item Screen (NewItemScreen / ItemFormScreen)
/// Follows Stitch Design System (Precision Slate theme) from:
/// Screen Reference: projects/7683803046778881024/screens/6d9a6e0d5e444317813b401856a9ae64
class NewItemScreen extends ConsumerStatefulWidget {
  final ItemModel? item;

  const NewItemScreen({super.key, this.item});

  @override
  ConsumerState<NewItemScreen> createState() => _NewItemScreenState();
}

/// Alias for NewItemScreen as specified in the directive
typedef ItemFormScreen = NewItemScreen;

class _NewItemScreenState extends ConsumerState<NewItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Trilingual Name Controllers
  late TextEditingController _nameEnController;
  late TextEditingController _nameArController;
  late TextEditingController _nameHeController;

  // Physical Metrics Controllers
  late TextEditingController _weightController;
  late TextEditingController _lengthController;
  late TextEditingController _quantityController;
  late TextEditingController _lowStockController;

  // Manufacturer Cross-Reference Controllers (companyId -> controller)
  final Map<String, TextEditingController> _companyCodeControllers = {};

  // Lookup selections
  String? _selectedSystemId;
  String? _selectedLocationId;
  String? _selectedColorId;
  String? _selectedGroupId;

  // Lookup Data Lists
  List<SystemModel> _systems = [];
  List<LocationModel> _locations = [];
  List<ColorModel> _colors = [];
  List<GroupModel> _groups = [];
  List<CompanyModel> _companies = [];

  // CAD / Photo State
  XFile? _pickedImage;
  bool _isSampleCadLoaded = false;
  String? _existingImagePath;

  // UI State
  bool _isLoadingLookups = true;
  bool _isSaving = false;
  bool _isDirty = false;
  String? _errorMessage;

  // Real-time computed values
  double _computedTotalMeters = 0.0;
  double _computedTotalKg = 0.0;

  @override
  void initState() {
    super.initState();
    final item = widget.item;

    _nameEnController = TextEditingController(text: item?.nameEn ?? '');
    _nameArController = TextEditingController(text: item?.nameAr ?? '');
    _nameHeController = TextEditingController(text: item?.nameHe ?? '');

    _weightController = TextEditingController(
      text: item?.metricWeight != null ? item!.metricWeight!.toStringAsFixed(3) : '1.450',
    );
    _lengthController = TextEditingController(
      text: item?.height != null ? item!.height!.toStringAsFixed(2) : '6.00',
    );
    _quantityController = TextEditingController(
      text: item != null ? (item.quantity % 1 == 0 ? item.quantity.toInt().toString() : item.quantity.toString()) : '120',
    );
    _lowStockController = TextEditingController(
      text: item?.lowStockThreshold != null ? item!.lowStockThreshold!.toInt().toString() : '25',
    );

    _existingImagePath = item?.imagePath;
    _selectedSystemId = item?.system?.id;
    _selectedLocationId = item?.location?.id;
    _selectedColorId = item?.color?.id;
    _selectedGroupId = item?.group?.id;

    // Attach listeners for real-time recalculation and dirty state tracking
    _nameEnController.addListener(_markDirty);
    _nameArController.addListener(_markDirty);
    _nameHeController.addListener(_markDirty);
    _weightController.addListener(_recomputeMetrics);
    _lengthController.addListener(_recomputeMetrics);
    _quantityController.addListener(_recomputeMetrics);
    _lowStockController.addListener(_markDirty);

    _recomputeMetrics();
    _fetchLookups();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameEnController.dispose();
    _nameArController.dispose();
    _nameHeController.dispose();
    _weightController.dispose();
    _lengthController.dispose();
    _quantityController.dispose();
    _lowStockController.dispose();
    for (final controller in _companyCodeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  void _recomputeMetrics() {
    _markDirty();
    final qty = double.tryParse(_quantityController.text) ?? 0.0;
    final length = double.tryParse(_lengthController.text) ?? 0.0;
    final weight = double.tryParse(_weightController.text) ?? 0.0;

    final totalMeters = qty * length;
    final totalKg = totalMeters * weight;

    if (totalMeters != _computedTotalMeters || totalKg != _computedTotalKg) {
      setState(() {
        _computedTotalMeters = totalMeters;
        _computedTotalKg = totalKg;
      });
    }
  }

  Future<void> _fetchLookups() async {
    setState(() => _isLoadingLookups = true);
    final repo = ref.read(inventoryRepositoryProvider);

    try {
      final results = await Future.wait([
        repo.getSystems(),
        repo.getLocations(),
        repo.getColors(),
        repo.getGroups(),
        repo.getCompanies(),
      ]);

      if (!mounted) return;

      setState(() {
        _systems = results[0] as List<SystemModel>;
        _locations = results[1] as List<LocationModel>;
        _colors = results[2] as List<ColorModel>;
        _groups = results[3] as List<GroupModel>;
        _companies = results[4] as List<CompanyModel>;

        // Set default lookups if none selected
        _selectedSystemId ??= _systems.isNotEmpty ? _systems.first.id : null;
        _selectedLocationId ??= _locations.isNotEmpty ? _locations.first.id : null;
        _selectedColorId ??= _colors.isNotEmpty ? _colors.first.id : null;
        _selectedGroupId ??= _groups.isNotEmpty ? _groups.first.id : null;

        // Initialize company controllers strictly from existing item values (blank on create)
        for (final company in _companies) {
          String initialVal = '';
          if (widget.item != null && widget.item!.companyValues.isNotEmpty) {
            final prefix = company.name.length >= 3
                ? company.name.toLowerCase().substring(0, 3)
                : company.name.toLowerCase();
            for (final cv in widget.item!.companyValues) {
              if (prefix.isNotEmpty && cv.toLowerCase().contains(prefix)) {
                initialVal = cv;
                break;
              }
            }
          }
          if (initialVal.isEmpty &&
              widget.item != null &&
              company.id.toLowerCase().contains('klil') &&
              widget.item!.effectiveCode.isNotEmpty) {
            initialVal = widget.item!.effectiveCode;
          }
          _companyCodeControllers[company.id] = TextEditingController(text: initialVal)
            ..addListener(_markDirty);
        }

        _isLoadingLookups = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingLookups = false;
          _errorMessage = 'Failed to load lookup registries: $e';
        });
      }
    }
  }

  void _stepQuantity(int delta) {
    final current = int.tryParse(_quantityController.text) ?? 0;
    final next = (current + delta).clamp(0, 999999);
    _quantityController.text = next.toString();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (picked != null) {
        final fileSize = await File(picked.path).length();
        if (fileSize > 5 * 1024 * 1024) {
          if (mounted) {
            setState(() {
              _errorMessage = 'Image exceeds the 5 MB limit. Please choose a smaller file.';
            });
          }
          return;
        }
        setState(() {
          _pickedImage = picked;
          _isSampleCadLoaded = false;
          _isDirty = true;
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Image selection error: $e');
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Upload Extrusion Die / Cross-Section',
                style: InventoryTheme.headlineSm(color: const Color(0xFF0F172A)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Choose CAD drawing vector or photograph profile',
                style: InventoryTheme.bodySm(color: const Color(0xFF64748B)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.camera_alt_outlined, color: Color(0xFF0051D5)),
                ),
                title: const Text('Capture Die Photo (Camera)', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Direct field photo of die or extrusion cut face'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.photo_library_outlined, color: Color(0xFF334155)),
                ),
                title: const Text('Choose from Device (Gallery / Files)', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Select JPG, PNG, or CAD drawing image'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.architecture_outlined, color: Color(0xFF10B981)),
                ),
                title: const Text('Load Die #AL-7000 Sample', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('High-precision extrusion geometry benchmark'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _isSampleCadLoaded = true;
                    _pickedImage = null;
                    _isDirty = true;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _handleWillPop() async {
    if (!_isDirty) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B), size: 22),
            ),
            const SizedBox(width: 10),
            const Text('Discard Unsaved Item?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Text(
          'Any changes entered will be lost. Are you sure you want to discard this item and exit?',
          style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Editing', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    return discard ?? false;
  }

  Future<void> _saveItem() async {
    setState(() => _errorMessage = null);

    // Validation 1: At least one name in EN, AR, or HE required
    final en = _nameEnController.text.trim();
    final ar = _nameArController.text.trim();
    final he = _nameHeController.text.trim();

    if (en.isEmpty && ar.isEmpty && he.isEmpty) {
      setState(() {
        _errorMessage = 'At least one profile designation (English, Arabic, or Hebrew) is mandatory.';
      });
      _scrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      return;
    }

    // Validation 2: Form validation (numeric formats)
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _errorMessage = 'Please review and correct high-visibility errors marked in the form.';
      });
      return;
    }

    final qty = double.tryParse(_quantityController.text) ?? 0.0;
    if (qty < 0) {
      setState(() => _errorMessage = 'Stock quantity cannot be less than zero.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final repo = ref.read(inventoryRepositoryProvider);

      // Build companyValues array according to API contract
      final List<Map<String, String>> companyValuesList = [];
      for (final entry in _companyCodeControllers.entries) {
        final val = entry.value.text.trim();
        if (val.isNotEmpty) {
          companyValuesList.add({
            'companyId': entry.key,
            'value': val,
          });
        }
      }

      final isEdit = widget.item != null;
      final payload = <String, dynamic>{
        'nameEn': en.isNotEmpty ? en : null,
        'nameAr': ar.isNotEmpty ? ar : null,
        'nameHe': he.isNotEmpty ? he : null,
        'metricWeight': double.tryParse(_weightController.text) ?? 1.45,
        'height': double.tryParse(_lengthController.text) ?? 6.0,
        if (!isEdit) 'quantity': qty,
        'lowStockThreshold': double.tryParse(_lowStockController.text) ?? 25.0,
        'systemId': _selectedSystemId,
        'locationId': _selectedLocationId,
        'colorId': _selectedColorId,
        'groupId': _selectedGroupId,
        'companyValues': companyValuesList,
      };

      ItemModel savedItem;
      if (widget.item == null) {
        savedItem = await repo.createItem(payload);
      } else {
        savedItem = await repo.updateItem(widget.item!.id, payload);
      }

      // Step C: If an image or sample CAD was chosen, upload or attach
      if (_pickedImage != null) {
        await repo.uploadItemImage(
          savedItem.id,
          filePath: _pickedImage!.path,
          filename: _pickedImage!.name,
        );
      }

      // Invalidate and refresh inventory provider
      ref.read(inventoryProvider.notifier).refresh();
      ref.read(inventoryProvider.notifier).addItem(savedItem);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                widget.item == null ? 'Item successfully added to inventory' : 'Item successfully updated',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      Navigator.of(context).pop(savedItem);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _errorMessage = 'MES Item Registration Error: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.item != null;
    final activeSku = isEditMode ? widget.item!.effectiveCode : 'SKU-AUTO';

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _handleWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FF),
        appBar: _buildAppBar(isEditMode, activeSku),
        body: _isLoadingLookups
            ? _buildShimmerLoading()
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (_errorMessage != null) _buildErrorBanner(),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // SECTION 1: CAD / Die Upload
                            _buildSectionCadUpload(),
                            const SizedBox(height: 16),

                            // SECTION 2: Trilingual Names
                            _buildSectionTrilingualNames(),
                            const SizedBox(height: 16),

                            // SECTION 3: Taxonomy & Lookups
                            _buildSectionTaxonomyMatrix(),
                            const SizedBox(height: 16),

                            // SECTION 4: Manufacturer Catalog Cross-Reference
                            _buildSectionManufacturerCatalog(),
                            const SizedBox(height: 16),

                            // SECTION 5: Physical Metrics & Calculations
                            _buildSectionPhysicalMetrics(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        bottomNavigationBar: _buildStickyBottomActionBar(isEditMode),
      ),
    );
  }

  // APP BAR
  PreferredSizeWidget _buildAppBar(bool isEditMode, String sku) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF0F172A),
      surfaceTintColor: Colors.transparent,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: const Color(0xFFE2E8F0), height: 1),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
        tooltip: 'Back',
        onPressed: () async {
          final shouldPop = await _handleWillPop();
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  isEditMode ? 'Edit Inventory Item' : 'Add New Inventory Item',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InventoryTheme.headlineSm(color: const Color(0xFF0F172A), weight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: Text(
                  sku,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          Text(
            'Profile specs, extrusion metrics & catalog codes',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  // ERROR BANNER
  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEF2F2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _errorMessage = null),
            child: const Icon(Icons.close, size: 16, color: Color(0xFFB91C1C)),
          ),
        ],
      ),
    );
  }

  // SECTION 1: CAD / Die Cross Section Upload
  Widget _buildSectionCadUpload() {
    final hasImage = _pickedImage != null || _isSampleCadLoaded || (_existingImagePath != null && _existingImagePath!.isNotEmpty);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.architecture, size: 18, color: Color(0xFF0051D5)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'DIE CROSS-SECTION / CAD PHOTO',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'MAX 5MB',
                style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Dropzone Container
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
            ),
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      // Preview
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _isSampleCadLoaded
                            ? const _ExtrusionDieCadVisualizer()
                            : _pickedImage != null
                                ? Image.file(File(_pickedImage!.path), fit: BoxFit.contain)
                                : Image.network(
                                    _existingImagePath!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) => const _ExtrusionDieCadVisualizer(),
                                  ),
                      ),
                      // Top-right floating controls
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Row(
                          children: [
                            _buildCircleButton(
                              icon: Icons.cached_rounded,
                              tooltip: 'Replace',
                              onTap: _showImagePickerSheet,
                            ),
                            const SizedBox(width: 6),
                            _buildCircleButton(
                              icon: Icons.delete_outline_rounded,
                              tooltip: 'Remove',
                              color: const Color(0xFFDC2626),
                              onTap: () {
                                setState(() {
                                  _pickedImage = null;
                                  _isSampleCadLoaded = false;
                                  _existingImagePath = null;
                                  _isDirty = true;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : InkWell(
                    onTap: _showImagePickerSheet,
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                            boxShadow: const [
                              BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 2)),
                            ],
                          ),
                          child: const Icon(Icons.architecture, color: Color(0xFF0051D5), size: 22),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Upload Extrusion Die / Cross-Section',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Take photo, pick CAD drawing or image (Max 5MB)',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            'DWG / JPG / PNG / PDF',
                            style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF475569)),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          // Secondary Sample Button
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  _isSampleCadLoaded = true;
                  _pickedImage = null;
                  _isDirty = true;
                });
              },
              icon: const Icon(Icons.attachment, size: 15, color: Color(0xFF0051D5)),
              label: Text(
                'Load Die #AL-7000 Sample',
                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF0051D5)),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(48, 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECTION 2: Trilingual Profile Designations
  Widget _buildSectionTrilingualNames() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.translate, size: 18, color: Color(0xFF0051D5)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'TRILINGUAL PROFILE DESIGNATIONS',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'At least 1 required *',
                style: TextStyle(fontSize: 11, color: Color(0xFFEF4444), fontWeight: FontWeight.w500),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1. English Input (LTR)
          _buildFieldHeader(
            label: 'Name in English (LTR)',
            badgeText: 'EN',
            badgeBg: const Color(0xFFF1F5F9),
            badgeColor: const Color(0xFF475569),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameEnController,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
            decoration: _buildInputDecoration(
              hint: 'e.g. Sliding Sash Heavy Profile 7000',
              suffixIcon: const Icon(Icons.abc, size: 20, color: Color(0xFF94A3B8)),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Arabic Input (RTL)
          _buildFieldHeader(
            label: 'الاسم بالعربية (RTL)',
            badgeText: 'AR',
            badgeBg: const Color(0xFFECFDF5),
            badgeColor: const Color(0xFF065F46),
            isRtl: true,
          ),
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.rtl,
            child: TextFormField(
              controller: _nameArController,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.notoSansArabic(fontSize: 13, color: const Color(0xFF0F172A)),
              decoration: _buildInputDecoration(
                hint: 'مثال: بروفيل ضلفة سحاب مقوى 7000',
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text('ع', style: GoogleFonts.jetBrainsMono(fontSize: 13, color: const Color(0xFF94A3B8))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Hebrew Input (RTL)
          _buildFieldHeader(
            label: 'שם הפריט בעברית (RTL)',
            badgeText: 'HE',
            badgeBg: const Color(0xFFEEF2FF),
            badgeColor: const Color(0xFF3730A3),
            isRtl: true,
          ),
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.rtl,
            child: TextFormField(
              controller: _nameHeController,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.notoSansHebrew(fontSize: 13, color: const Color(0xFF0F172A)),
              decoration: _buildInputDecoration(
                hint: 'לדוגמה: פרופיל כנף הזזה 7000',
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text('עב', style: GoogleFonts.jetBrainsMono(fontSize: 12, color: const Color(0xFF94A3B8))),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SECTION 3: Taxonomy & Classification Matrix
  Widget _buildSectionTaxonomyMatrix() {
    final selectedSystem = _systems.firstWhere((s) => s.id == _selectedSystemId, orElse: () => SystemModel(id: '', name: 'Select System'));
    final selectedLocation = _locations.firstWhere((l) => l.id == _selectedLocationId, orElse: () => LocationModel(id: '', name: 'Select Bay'));
    final selectedColor = _colors.firstWhere((c) => c.id == _selectedColorId, orElse: () => ColorModel(id: '', name: 'Select Finish'));
    final selectedGroup = _groups.firstWhere((g) => g.id == _selectedGroupId, orElse: () => GroupModel(id: '', name: 'Select Group', unitOfMeasurement: 'Bar (m)'));

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.account_tree_outlined, size: 18, color: Color(0xFF0051D5)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'TAXONOMY & CLASSIFICATION MATRIX',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Lookups',
                style: TextStyle(fontSize: 11, color: Color(0xFF0051D5), fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 1. System / Series Family
          _buildLookupSelector(
            label: 'System / Series Family',
            icon: Icons.view_in_ar_outlined,
            value: selectedSystem.name,
            onTap: () => _showLookupPickerBottomSheet<SystemModel>(
              title: 'Select System / Series Family',
              items: _systems,
              selectedId: _selectedSystemId,
              getName: (s) => s.name,
              getId: (s) => s.id,
              onSelected: (s) => setState(() {
                _selectedSystemId = s.id;
                _isDirty = true;
              }),
            ),
          ),
          const SizedBox(height: 6),
          // Quick Chips for Systems
          _buildQuickChips(
            prefix: 'Popular:',
            items: _systems.take(4).toList(),
            selectedId: _selectedSystemId,
            getName: (s) => s.name,
            getId: (s) => s.id,
            onSelect: (s) => setState(() {
              _selectedSystemId = s.id;
              _isDirty = true;
            }),
          ),
          const SizedBox(height: 14),

          // 2. Storage Bay / Warehouse Location
          _buildLookupSelector(
            label: 'Storage Bay / Warehouse Location',
            icon: Icons.warehouse_outlined,
            value: selectedLocation.name,
            onTap: () => _showLookupPickerBottomSheet<LocationModel>(
              title: 'Select Storage Bay / Location',
              items: _locations,
              selectedId: _selectedLocationId,
              getName: (l) => l.name,
              getId: (l) => l.id,
              onSelected: (l) => setState(() {
                _selectedLocationId = l.id;
                _isDirty = true;
              }),
            ),
          ),
          const SizedBox(height: 6),
          // Quick Chips for Bays
          _buildQuickChips(
            prefix: 'Bays:',
            items: _locations.take(4).toList(),
            selectedId: _selectedLocationId,
            getName: (l) => l.name,
            getId: (l) => l.id,
            onSelect: (l) => setState(() {
              _selectedLocationId = l.id;
              _isDirty = true;
            }),
          ),
          const SizedBox(height: 14),

          // 3. Surface Coating / Finish Color
          _buildLookupSelector(
            label: 'Surface Coating / Finish Color',
            leadingWidget: _buildColorSwatchIndicator(selectedColor.name),
            icon: Icons.palette_outlined,
            value: selectedColor.name,
            onTap: () => _showLookupPickerBottomSheet<ColorModel>(
              title: 'Select Finish / Powder Coating',
              items: _colors,
              selectedId: _selectedColorId,
              getName: (c) => c.name,
              getId: (c) => c.id,
              onSelected: (c) => setState(() {
                _selectedColorId = c.id;
                _isDirty = true;
              }),
            ),
          ),
          const SizedBox(height: 6),
          // Quick Color Swatches
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _colors.take(4).map((c) {
              final isSelected = c.id == _selectedColorId;
              return InkWell(
                onTap: () => setState(() {
                  _selectedColorId = c.id;
                  _isDirty = true;
                }),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isSelected ? const Color(0xFF0051D5) : const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildColorSwatchCircle(c.name, size: 8),
                      const SizedBox(width: 5),
                      Text(
                        c.name,
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF0051D5) : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // 4. Group Classification
          _buildLookupSelector(
            label: 'Group Classification',
            icon: Icons.folder_open_outlined,
            value: selectedGroup.name,
            trailingBadge: selectedGroup.unitOfMeasurement != null
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      'Unit: ${selectedGroup.unitOfMeasurement}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0051D5),
                      ),
                    ),
                  )
                : null,
            onTap: () => _showLookupPickerBottomSheet<GroupModel>(
              title: 'Select Group Classification',
              items: _groups,
              selectedId: _selectedGroupId,
              getName: (g) => g.name,
              getId: (g) => g.id,
              onSelected: (g) => setState(() {
                _selectedGroupId = g.id;
                _isDirty = true;
              }),
            ),
          ),
          const SizedBox(height: 6),
          // Quick Chips for Groups
          _buildQuickChips(
            prefix: 'Groups:',
            items: _groups.take(3).toList(),
            selectedId: _selectedGroupId,
            getName: (g) => g.name,
            getId: (g) => g.id,
            onSelect: (g) => setState(() {
              _selectedGroupId = g.id;
              _isDirty = true;
            }),
          ),
        ],
      ),
    );
  }

  // SECTION 4: Manufacturer Catalog Cross-Reference
  Widget _buildSectionManufacturerCatalog() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.sync_alt, size: 18, color: Color(0xFF0F172A)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'MANUFACTURER CROSS-REFERENCE CODES',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tenant Sync: ${_companies.length}',
                style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grid/List of Supplier Cards
          Column(
            children: _companies.map((company) {
              final controller = _companyCodeControllers[company.id];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x04000000), blurRadius: 4, offset: Offset(0, 1)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            company.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            company.code ?? 'SYS-REF',
                            style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: controller,
                      style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        hintText: 'e.g. 7011-B',
                        hintStyle: GoogleFonts.jetBrainsMono(fontSize: 12, color: const Color(0xFF94A3B8)),
                        fillColor: const Color(0xFFF8FAFC),
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: Color(0xFF0051D5), width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Series catalogue reference code',
                      style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF94A3B8)),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // SECTION 5: Physical Metrics, Cut Length & Stock Controls
  Widget _buildSectionPhysicalMetrics() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.straighten, size: 18, color: Color(0xFF0051D5)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'PHYSICAL METRICS & STOCK CONTROLS',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Real-Time Balance',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Row 1: Weight per Unit & Bar Cut Length
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Weight
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Weight per Unit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155))),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      decoration: _buildInputDecoration(
                        hint: '0.000',
                        suffixText: 'kg/m',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 3),
                    Text('Nominal die density', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF94A3B8))),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Bar Cut Length
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bar Cut Length', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155))),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _lengthController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                      decoration: _buildInputDecoration(
                        hint: '6.00',
                        suffixText: 'm',
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 3),
                    Text('6,000 mm standard', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: const Color(0xFF94A3B8))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Row 2: Stock Quantity with Stepper Controls (Locked on Edit — requires manager approval)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Stock Quantity *',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.item != null ? 'Locked on Edit' : 'Bars / Units',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: widget.item != null ? const Color(0xFFB45309) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _quantityController,
                enabled: widget.item == null,
                keyboardType: const TextInputType.numberWithOptions(decimal: false),
                textInputAction: TextInputAction.next,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: widget.item != null ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                ),
                decoration: _buildInputDecoration(
                  hint: '0',
                  suffixIcon: widget.item != null
                      ? const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.lock_outline_rounded, size: 18, color: Color(0xFF64748B)),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildStepperButton(
                              icon: Icons.remove,
                              onTap: () => _stepQuantity(-1),
                            ),
                            _buildStepperButton(
                              icon: Icons.add,
                              onTap: () => _stepQuantity(1),
                            ),
                            const SizedBox(width: 4),
                          ],
                        ),
                ),
                validator: (v) {
                  if (widget.item != null) return null;
                  if (v == null || v.isEmpty) return 'Stock quantity is required';
                  final parsed = double.tryParse(v);
                  if (parsed == null || parsed < 0) return 'Must be >= 0';
                  return null;
                },
              ),
              if (widget.item != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Use Adjust Qty (manager approval required) to change stock.',
                  style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFB45309)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),

          // DYNAMIC REAL-TIME CALCULATION READOUT BANNER
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFFBBF7D0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.calculate_outlined, size: 16, color: Color(0xFF059669)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '= ${NumberFormat('#,##0.0').format(_computedTotalMeters)} m  /  ${NumberFormat('#,##0.0').format(_computedTotalKg)} kg total',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF065F46),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Row 3: Low Stock Alert Threshold
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Low Stock Alert Threshold',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.notifications_active_outlined, size: 15, color: Color(0xFFF59E0B)),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _lowStockController,
                keyboardType: const TextInputType.numberWithOptions(decimal: false),
                textInputAction: TextInputAction.done,
                style: GoogleFonts.jetBrainsMono(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A)),
                decoration: _buildInputDecoration(
                  hint: '25',
                  suffixText: 'Bars',
                  focusedBorderColor: const Color(0xFFF59E0B),
                ),
                validator: (v) {
                  if (v != null && v.isNotEmpty && double.tryParse(v) == null) {
                    return 'Invalid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 3),
              Text(
                'Triggers low stock reorder tag in inventory lists and mobile alerts',
                style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STICKY BOTTOM ACTION BAR
  Widget _buildStickyBottomActionBar(bool isEditMode) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(color: Color(0x06000000), blurRadius: 8, offset: Offset(0, -2)),
        ],
      ),
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.of(context).padding.bottom),
      child: Row(
        children: [
          // Cancel Button
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final shouldPop = await _handleWillPop();
                        if (shouldPop && mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF334155),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Save / Update Button
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0051D5), // Electric cobalt brand
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF94A3B8),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isSaving
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Saving to MES...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save_outlined, size: 19),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              isEditMode ? 'Update Item' : 'Save Item',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // REUSABLE FIELD HEADER WITH TRILINGUAL BADGES
  Widget _buildFieldHeader({
    required String label,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
    bool isRtl = false,
  }) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        badgeText,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: badgeColor,
        ),
      ),
    );

    final title = Flexible(
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: isRtl
          ? [badge, const SizedBox(width: 8), title]
          : [title, const SizedBox(width: 8), badge],
    );
  }

  // REUSABLE LOOKUP PICKER SELECTOR FIELD
  Widget _buildLookupSelector({
    required String label,
    required IconData icon,
    required String value,
    required VoidCallback onTap,
    Widget? leadingWidget,
    Widget? trailingBadge,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155))),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              children: [
                leadingWidget ?? Icon(icon, size: 18, color: const Color(0xFF64748B)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ?trailingBadge,
                const SizedBox(width: 4),
                const Icon(Icons.unfold_more_rounded, size: 18, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // REUSABLE QUICK CHIPS ROW
  Widget _buildQuickChips<T>({
    required String prefix,
    required List<T> items,
    required String? selectedId,
    required String Function(T) getName,
    required String Function(T) getId,
    required void Function(T) onSelect,
  }) {
    return Row(
      children: [
        Text(
          prefix,
          style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8), fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: items.map((item) {
                final id = getId(item);
                final isSelected = id == selectedId;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InkWell(
                    onTap: () => onSelect(item),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: isSelected ? const Color(0xFF0051D5) : const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        getName(item),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF0051D5) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // SEARCHABLE LOOKUP BOTTOM SHEET
  void _showLookupPickerBottomSheet<T>({
    required String title,
    required List<T> items,
    required String? selectedId,
    required String Function(T) getName,
    required String Function(T) getId,
    required void Function(T) onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        String filter = '';
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = items.where((i) {
              return getName(i).toLowerCase().contains(filter.toLowerCase());
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: InventoryTheme.headlineSm(color: const Color(0xFF0F172A))),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Search Box
                  TextField(
                    autofocus: true,
                    onChanged: (val) => setSheetState(() => filter = val),
                    decoration: InputDecoration(
                      hintText: 'Search or filter options...',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF0051D5), width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('No matches found', style: TextStyle(color: Color(0xFF94A3B8))))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (context, index) => const Divider(height: 1),
                            itemBuilder: (_, index) {
                              final item = filtered[index];
                              final isSelected = getId(item) == selectedId;
                              return ListTile(
                                dense: true,
                                title: Text(
                                  getName(item),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                    color: isSelected ? const Color(0xFF0051D5) : const Color(0xFF0F172A),
                                  ),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0051D5), size: 20)
                                    : null,
                                onTap: () {
                                  onSelected(item);
                                  Navigator.pop(ctx);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // STEPPER BUTTON (48x48 ergonomic touch target)
  Widget _buildStepperButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF334155)),
        ),
      ),
    );
  }

  // CIRCLE BUTTON FOR OVERLAYS
  Widget _buildCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 16, color: color ?? const Color(0xFF334155)),
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        onPressed: onTap,
      ),
    );
  }

  // COLOR SWATCH HELPERS
  Widget _buildColorSwatchIndicator(String colorName) {
    return _buildColorSwatchCircle(colorName, size: 14);
  }

  Widget _buildColorSwatchCircle(String colorName, {double size = 10}) {
    Color swatchColor = const Color(0xFFCBD5E1);
    final lower = colorName.toLowerCase();
    if (lower.contains('black') || lower.contains('9005')) {
      swatchColor = const Color(0xFF1E293B);
    } else if (lower.contains('white') || lower.contains('9016')) {
      swatchColor = Colors.white;
    } else if (lower.contains('blue')) {
      swatchColor = const Color(0xFF38BDF8);
    } else if (lower.contains('grey') || lower.contains('gray') || lower.contains('7016')) {
      swatchColor = const Color(0xFF475569);
    } else if (lower.contains('silver') || lower.contains('anodized') || lower.contains('mill')) {
      swatchColor = const Color(0xFFE2E8F0);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: swatchColor,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
    );
  }

  // INPUT DECORATION HELPER
  InputDecoration _buildInputDecoration({
    required String hint,
    Widget? suffixIcon,
    String? suffixText,
    Color? focusedBorderColor,
  }) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      hintText: hint,
      hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
      suffixIcon: suffixIcon,
      suffixText: suffixText,
      suffixStyle: GoogleFonts.jetBrainsMono(fontSize: 12, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
      fillColor: Colors.white,
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: focusedBorderColor ?? const Color(0xFF0051D5), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }

  // SHIMMER / LOADING SKELETON
  Widget _buildShimmerLoading() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          ),
          const SizedBox(height: 16),
          Container(
            height: 200,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          ),
        ],
      ),
    );
  }
}

/// CAD Visualizer Custom Vector Painter for Die #AL-7000 Extrusion Geometry
/// Renders an authentic cross-section schematic with dimension lines and chambers
class _ExtrusionDieCadVisualizer extends StatelessWidget {
  const _ExtrusionDieCadVisualizer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: CustomPaint(
        painter: _ExtrusionDiePainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ExtrusionDiePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Background CAD Grid
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Outer Die Boundary Dash
    final dashPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: 150, height: 110),
        const Radius.circular(6),
      ),
      dashPaint,
    );

    // Aluminum Extrusion Profile Solid Outline (H-Beam / Box Extrusion with Chambers)
    final profileFill = Paint()
      ..color = const Color(0xFFEFF6FF)
      ..style = PaintingStyle.fill;

    final profileStroke = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    // Profile outer perimeter
    final w = 120.0;
    final h = 80.0;
    final left = cx - w / 2;
    final top = cy - h / 2;

    path.moveTo(left, top);
    path.lineTo(left + w, top);
    path.lineTo(left + w, top + 25);
    path.lineTo(left + w - 15, top + 25);
    path.lineTo(left + w - 15, top + h - 25);
    path.lineTo(left + w, top + h - 25);
    path.lineTo(left + w, top + h);
    path.lineTo(left, top + h);
    path.lineTo(left, top + h - 25);
    path.lineTo(left + 15, top + h - 25);
    path.lineTo(left + 15, top + 25);
    path.lineTo(left, top + 25);
    path.close();

    canvas.drawPath(path, profileFill);
    canvas.drawPath(path, profileStroke);

    // Internal Hollow Chambers (Dual Chamber Extrusion)
    final chamberPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final chamberStroke = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final chamber1 = Rect.fromCenter(center: Offset(cx - 24, cy), width: 24, height: 36);
    final chamber2 = Rect.fromCenter(center: Offset(cx + 24, cy), width: 24, height: 36);

    canvas.drawRRect(RRect.fromRectAndRadius(chamber1, const Radius.circular(2)), chamberPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(chamber1, const Radius.circular(2)), chamberStroke);

    canvas.drawRRect(RRect.fromRectAndRadius(chamber2, const Radius.circular(2)), chamberPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(chamber2, const Radius.circular(2)), chamberStroke);

    // Screw Boss / Circular Holes
    final circlePaint = Paint()
      ..color = const Color(0xFF0051D5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx - 24, cy), 3, circlePaint);
    canvas.drawCircle(Offset(cx + 24, cy), 3, circlePaint);

    // Dimension Callout Line
    final dimPaint = Paint()
      ..color = const Color(0xFF0051D5)
      ..strokeWidth = 1.0;

    final dimY = top + h + 14;
    canvas.drawLine(Offset(left, dimY), Offset(left + w, dimY), dimPaint);
    canvas.drawLine(Offset(left, dimY - 4), Offset(left, dimY + 4), dimPaint);
    canvas.drawLine(Offset(left + w, dimY - 4), Offset(left + w, dimY + 4), dimPaint);

    // Dimension Label Text
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '65.0 mm · #AL-7000 DIE',
        style: TextStyle(
          color: Color(0xFF0051D5),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(canvas, Offset(cx - textPainter.width / 2, dimY + 4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
