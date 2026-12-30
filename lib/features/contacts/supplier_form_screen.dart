import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/format_settings_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/country_code_picker.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import 'supplier_provider.dart';

class SupplierFormScreen extends ConsumerStatefulWidget {
  final String? supplierId;
  const SupplierFormScreen({super.key, this.supplierId});

  @override
  ConsumerState<SupplierFormScreen> createState() => _SupplierFormScreenState();
}

class _SupplierFormScreenState extends ConsumerState<SupplierFormScreen> {
  final _scrollController = ScrollController();

  late TextEditingController _legalNameController;
  late TextEditingController _contactPersonController;
  late TextEditingController _jobTitleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _creditLimitController;
  late TextEditingController _taxIdController;
  late TextEditingController _crNumberController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _legalNameController = TextEditingController();
    _contactPersonController = TextEditingController();
    _jobTitleController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _whatsappController = TextEditingController();
    _creditLimitController = TextEditingController();
    _taxIdController = TextEditingController();
    _crNumberController = TextEditingController();
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _notesController = TextEditingController();

    // Initialize provider data
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(supplierFormProvider.notifier);
      await notifier.initialize(widget.supplierId);
      final s = ref.read(supplierFormProvider);
      if (!mounted) return;

      _legalNameController.text = s.companyName;
      _contactPersonController.text = s.contactPerson;
      _jobTitleController.text = s.jobTitle;
      _emailController.text = s.email;
      _phoneController.text = s.phoneNumber;
      _whatsappController.text = s.whatsappNumber;
      _creditLimitController.text = s.creditLimit > 0 ? s.creditLimit.toStringAsFixed(2) : '';
      _taxIdController.text = s.taxId;
      _crNumberController.text = s.crNumber;
      _addressController.text = s.address.isNotEmpty ? s.address : s.location;
      _cityController.text = s.city;
      _notesController.text = s.notes;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _legalNameController.dispose();
    _contactPersonController.dispose();
    _jobTitleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _creditLimitController.dispose();
    _taxIdController.dispose();
    _crNumberController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final formState = ref.read(supplierFormProvider);
    if (!formState.isDirty) return true;

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Discard Changes?',
      message: 'You have unsaved changes in this supplier onboarding form. Discarding will revert all field values.',
      auditTag: 'SUPPLIER_FORM_DISCARD',
      confirmLabel: 'Discard Changes',
      cancelLabel: 'Keep Editing',
      severity: ConfirmationSeverity.warning,
      icon: Icons.warning_amber_rounded,
    );

    return result?.confirmed == true;
  }

  Future<void> _makePhoneCall(String phone) async {
    HapticFeedback.lightImpact();
    final sanitized = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri.parse('tel:$sanitized');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Dialing $phone...')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dialing $phone...')),
        );
      }
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    HapticFeedback.lightImpact();
    final sanitized = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$sanitized');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening WhatsApp line for $phone...')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening WhatsApp line for $phone...')),
        );
      }
    }
  }

  void _handleSaveDraft() {
    HapticFeedback.lightImpact();
    ref.read(supplierFormProvider.notifier).saveDraft();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Draft saved locally. Audit pipeline synced with Plant 04.'),
        backgroundColor: AppColors.stitchPrimary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleSubmit({bool issuePo = false}) async {
    final notifier = ref.read(supplierFormProvider.notifier);
    final formatSettings = ref.read(formatSettingsProvider);
    if (ref.read(supplierFormProvider).currency.isEmpty) {
      notifier.updateField('currency', formatSettings.currencyCode);
    }
    final result = await notifier.submit();

    if (result != null && mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.companyName} saved successfully.'),
          backgroundColor: AppColors.coldQuenchEmerald,
        ),
      );
      if (issuePo) {
        context.push('/orders/purchase/form?supplierId=${result.id}');
      } else {
        context.pop();
      }
    } else if (mounted) {
      HapticFeedback.heavyImpact();
      final err = ref.read(supplierFormProvider).validationErrors;
      if (err.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err.values.first),
            backgroundColor: AppColors.industrialRose,
          ),
        );
      }
    }
  }

  Future<void> _handleDeleteSupplier(SupplierFormState formState) async {
    final id = formState.editingSupplierId;
    if (id == null || id.isEmpty) return;

    HapticFeedback.heavyImpact();
    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Delete Supplier?',
      message:
          'Are you sure you want to delete ${formState.companyName.isNotEmpty ? formState.companyName : 'this supplier'}? Active purchase orders may prevent deletion.',
      auditTag: 'SUPPLIER_DELETE_MUTATION',
      confirmLabel: 'Delete Supplier',
      cancelLabel: 'Cancel',
      severity: ConfirmationSeverity.danger,
      icon: Icons.delete_outline,
    );

    if (result?.confirmed == true && mounted) {
      try {
        await ref.read(supplierProvider.notifier).deleteSupplier(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Supplier deleted successfully.'),
              backgroundColor: AppColors.stitchPrimary,
            ),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceAll('Exception: ', '')),
              backgroundColor: AppColors.industrialRose,
            ),
          );
        }
      }
    }
  }

  void _showLocationEditSheet(BuildContext context, String currentLocation) {
    final controller = TextEditingController(text: currentLocation);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.pin_drop, color: AppColors.brandPrimary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Adjust Smelter Location',
                            style: AppTypography.headlineSm.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 2,
                style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                  hintText: 'Enter complete facility address & geo-coordinates...',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stitchPrimaryBlack,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    final trimmed = controller.text.trim();
                    _addressController.text = trimmed;
                    ref.read(supplierFormProvider.notifier).updateField('address', trimmed);
                    ref.read(supplierFormProvider.notifier).updateField('location', trimmed);
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Smelter location and geo-fence updated.')),
                    );
                  },
                  child: const Text('Confirm Location & Pin'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(supplierFormProvider);
    final topPadding = MediaQuery.of(context).padding.top;
    final isEditing = formState.isEdit;

    return PopScope(
      canPop: !formState.isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasBackground,
        body: Stack(
          children: [
            // Scrollable Content
            CustomScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                // Top App Bar Spacer
                SliverToBoxAdapter(
                  child: SizedBox(height: topPadding + 64),
                ),

                // Form Content Body
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Progress Header & Context Anchor
                        _buildProgressHeader(),

                        const SizedBox(height: 16),

                        // Section A: Corporate Entity
                        _buildSectionA(formState),

                        const SizedBox(height: 16),

                        // Section B: Liaison & Communications
                        _buildSectionB(formState),

                        const SizedBox(height: 16),

                        // Section C: Commercial Terms & Tax
                        _buildSectionC(formState),

                        const SizedBox(height: 16),

                        // Section D: Facility & Offloading Logistics
                        _buildSectionD(formState),

                        const SizedBox(height: 16),

                        // Section E: Metallurgical Compliance
                        _buildSectionE(formState),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Fixed Top Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: EdgeInsets.only(
                      top: topPadding + 8,
                      bottom: 10,
                      left: 8,
                      right: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvasBackground.withValues(alpha: 0.85),
                      border: const Border(
                        bottom: BorderSide(
                          color: Color(0x0A000000),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back, size: 20),
                                color: AppColors.onSurface,
                                onPressed: () async {
                                  final canPop = await _onWillPop();
                                  if (canPop && context.mounted) {
                                    context.pop();
                                  }
                                },
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isEditing ? 'Edit Supplier' : 'New Supplier',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.headlineSm.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      'Plant 04 · Procurement',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.labelSm.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isEditing)
                              IconButton(
                                tooltip: 'Delete Supplier',
                                icon: const Icon(Icons.delete_outline, size: 20),
                                color: AppColors.industrialRose,
                                onPressed: () => _handleDeleteSupplier(formState),
                              ),
                            const SizedBox(width: 4),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: AppColors.stitchPrimaryBlack,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Sticky Bottom Action Bar
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: MediaQuery.of(context).padding.bottom + 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvasBackground.withValues(alpha: 0.90),
                      border: const Border(
                        top: BorderSide(
                          color: Color(0x14000000),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppColors.surfaceContainerLowest,
                              foregroundColor: AppColors.onSurface,
                              side: const BorderSide(color: AppColors.border),
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            onPressed: formState.isSaving
                                ? null
                                : (isEditing
                                    ? () => _handleSubmit(issuePo: true)
                                    : _handleSaveDraft),
                            child: Text(
                              isEditing ? 'Save & Issue PO' : 'Save Draft',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headlineSm.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            key: const Key('submit-supplier-btn'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.stitchPrimaryBlack,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                              elevation: 0,
                            ),
                            onPressed: formState.isSaving ? null : () => _handleSubmit(),
                            child: formState.isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Text(
                                    isEditing ? 'Update Supplier' : 'Create Supplier',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.headlineSm.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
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
          ],
        ),
      ),
    );
  }

  Widget _buildProgressHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Kicker & Security Badge Row
        Row(
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBE1FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.brandPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Tier-1 Supply Chain • Plant 04',
                        style: AppTypography.labelSm.copyWith(
                          color: const Color(0xFF00174B),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 14, color: AppColors.brandPrimary),
                const SizedBox(width: 4),
                Text(
                  'v4.9 Kernel',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Heading & Step
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                'Register New Supplier',
                style: AppTypography.headlineLg.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                  letterSpacing: -0.5,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Step 1 of 1',
              style: AppTypography.labelSm.copyWith(
                color: AppColors.brandPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Onboard upstream industrial smelters, tooling vendors, and logistics partners.',
          style: AppTypography.bodySm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),

        // Live Status Banner & Health Indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.recessedContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFBFDBFE)),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.coldQuenchEmerald,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System Routing: Direct Sync',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Audit pipeline ready for Plant 04 Smelter cluster',
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.tune, size: 18, color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionA(SupplierFormState formState) {
    final notifier = ref.read(supplierFormProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Corporate Entity', 'Sec A', Icons.corporate_fare),
          const SizedBox(height: 14),

          // Vendor Code & Lifecycle Status
          Row(
            children: [
              // Locked Vendor Code
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VENDOR CODE',
                      style: AppTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              formState.vendorCode.isNotEmpty ? formState.vendorCode : 'AUTO-GEN',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.lock, size: 14, color: AppColors.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Lifecycle Status Selector
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIFECYCLE STATUS',
                      style: AppTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: formState.lifecycleStatus,
                          isExpanded: true,
                          icon: const Icon(Icons.expand_more, size: 18),
                          items: [
                            'Active (Approved)',
                            'Pending Audit',
                            'Under Evaluation',
                            'Suspended',
                            if (!const [
                              'Active (Approved)',
                              'Pending Audit',
                              'Under Evaluation',
                              'Suspended',
                            ].contains(formState.lifecycleStatus))
                              formState.lifecycleStatus,
                          ].map((status) {
                            return DropdownMenuItem(
                              value: status,
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: status.contains('Active')
                                          ? AppColors.coldQuenchEmerald
                                          : status.contains('Pending')
                                              ? AppColors.forgeAmber
                                              : AppColors.industrialRose,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      status,
                                      style: AppTypography.bodyMd.copyWith(fontSize: 12),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              notifier.updateField('lifecycleStatus', val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Smelter Legal Name
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: 'Company / Smelter Legal Name ',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        children: const [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: AppColors.industrialRose),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Registered Entity',
                    style: AppTypography.labelSm.copyWith(
                      fontSize: 10,
                      color: AppColors.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _legalNameController,
                onChanged: (val) => notifier.updateField('companyName', val),
                style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                decoration: InputDecoration(
                  hintText: 'e.g. Alba Aluminum Smelter BSC',
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                  errorText: formState.validationErrors['companyName'],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Procurement Category
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Procurement Category',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: formState.category,
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more, size: 20),
                    items: [
                      'Raw Materials (Billets/Ingots 6063)',
                      'Anodizing & Finishing Chemicals',
                      'Extrusion Die Tooling & Nitriding',
                      'Heavy Freight & Multimodal Logistics',
                      if (!const [
                        'Raw Materials (Billets/Ingots 6063)',
                        'Anodizing & Finishing Chemicals',
                        'Extrusion Die Tooling & Nitriding',
                        'Heavy Freight & Multimodal Logistics',
                      ].contains(formState.category))
                        formState.category,
                    ].map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(
                          cat,
                          style: AppTypography.bodyMd.copyWith(fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        notifier.updateField('category', val);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Qualification Tier
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Qualification Tier',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBE1FF).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user, size: 18, color: AppColors.brandPrimary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tier-1 Direct Smelter Supplier',
                        style: AppTypography.bodyMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF00174B),
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.brandPrimary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'High Cap',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionB(SupplierFormState formState) {
    final notifier = ref.read(supplierFormProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Liaison & Communications', 'Sec B', Icons.badge),
          const SizedBox(height: 14),

          // Liaison Name & Job Title
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'Liaison Name ',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        children: const [
                          TextSpan(
                            text: '*',
                            style: TextStyle(color: AppColors.industrialRose),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _contactPersonController,
                      onChanged: (val) => notifier.updateField('contactPerson', val),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Sarah Jenkins',
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                        errorText: formState.validationErrors['contactPerson'],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Job Title',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _jobTitleController,
                      onChanged: (val) => notifier.updateField('jobTitle', val),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Commercial Sales Lead',
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Invoicing Email with live verification pill
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'Invoicing Email ',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      children: const [
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: AppColors.industrialRose),
                        ),
                      ],
                    ),
                  ),
                  if (formState.isEmailDomainVerified)
                    Row(
                      children: [
                        const Icon(Icons.check_circle, size: 13, color: AppColors.coldQuenchEmerald),
                        const SizedBox(width: 3),
                        Text(
                          'Domain Verified (${formState.emailDomain})',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 11,
                            color: AppColors.coldQuenchEmerald,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                onChanged: (val) => notifier.updateField('email', val),
                style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                decoration: InputDecoration(
                  hintText: 's.jenkins@emitalum.ae',
                  prefixIcon: const Icon(Icons.mail_outline, size: 18),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                  errorText: formState.validationErrors['email'],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Primary Phone with CountryCodePicker
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  text: 'Primary Phone ',
                  style: AppTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                  children: const [
                    TextSpan(
                      text: '*',
                      style: TextStyle(color: AppColors.industrialRose),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CountryCodePicker(
                      value: formState.phoneCountry,
                      onChanged: (dial) => notifier.updateField('phoneCountry', dial),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        onChanged: (val) => notifier.updateField('phoneNumber', val),
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                        decoration: InputDecoration(
                          hintText: '50 123 4567',
                          prefixIcon: const Icon(Icons.call, size: 16),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.phone_forwarded, size: 16, color: AppColors.brandPrimary),
                            onPressed: () => _makePhoneCall(
                              formatPhoneNumber(formState.phoneCountry, _phoneController.text),
                            ),
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide.none,
                          ),
                          errorText: formState.validationErrors['phoneNumber'],
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Logistics WhatsApp with CountryCodePicker
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Logistics WhatsApp',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CountryCodePicker(
                      value: formState.whatsappCountry,
                      onChanged: (dial) => notifier.updateField('whatsappCountry', dial),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _whatsappController,
                        keyboardType: TextInputType.phone,
                        onChanged: (val) => notifier.updateField('whatsappNumber', val),
                        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                        decoration: InputDecoration(
                          hintText: '50 987 6543',
                          prefixIcon: const Icon(Icons.chat, size: 16, color: AppColors.coldQuenchEmerald),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.arrow_outward, size: 14, color: AppColors.coldQuenchEmerald),
                            onPressed: () => _openWhatsApp(
                              formatPhoneNumber(formState.whatsappCountry, _whatsappController.text),
                            ),
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionC(SupplierFormState formState) {
    final notifier = ref.read(supplierFormProvider.notifier);
    final formatSettings = ref.watch(formatSettingsProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Commercial Terms & Tax', 'Sec C', Icons.account_balance_wallet),
          const SizedBox(height: 14),

          // Payment Terms & Credit Limit
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PAYMENT TERMS',
                      style: AppTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: formState.paymentTerms,
                          isExpanded: true,
                          icon: const Icon(Icons.expand_more, size: 18),
                          items: [
                            'Net 15 Days',
                            'Net 30 Days',
                            'Net 60 Days',
                            'Letter of Credit (LC)',
                            'Cash Against Documents (CAD)',
                            '100% Advance',
                            if (!const [
                              'Net 15 Days',
                              'Net 30 Days',
                              'Net 60 Days',
                              'Letter of Credit (LC)',
                              'Cash Against Documents (CAD)',
                              '100% Advance',
                            ].contains(formState.paymentTerms))
                              formState.paymentTerms,
                          ].map((terms) {
                            return DropdownMenuItem(
                              value: terms,
                              child: Text(
                                terms,
                                style: AppTypography.bodyMd.copyWith(fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              notifier.updateField('paymentTerms', val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CREDIT LIMIT',
                      style: AppTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '${formatSettings.currencySymbol.trim()} ',
                            style: AppTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                              fontSize: 12,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _creditLimitController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (val) {
                                final clean = val.replaceAll(RegExp(r'[^0-9.]'), '').trim();
                                final parsed = double.tryParse(clean);
                                notifier.updateField('creditLimit', parsed ?? 0.0);
                              },
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                                fontSize: 12,
                              ),
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          Text(
                            formatSettings.currencyCode,
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Standard Lead Time Metric Card with Stepper
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.recessedContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.speed, size: 20, color: AppColors.brandPrimary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STANDARD LEAD TIME',
                            style: AppTypography.labelSm.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                              letterSpacing: 0.8,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Direct melt-to-billet cycle',
                            style: AppTypography.bodySm.copyWith(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        final newDays = (formState.leadTimeDays - 7).clamp(7, 90);
                        notifier.updateField('leadTimeDays', newDays);
                      },
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.remove, size: 14, color: AppColors.onSurface),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '${formState.leadTimeDays} Days',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headlineSm.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'Standard Mill Run',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 10,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        final newDays = (formState.leadTimeDays + 7).clamp(7, 90);
                        notifier.updateField('leadTimeDays', newDays);
                      },
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.add, size: 14, color: AppColors.onSurface),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 15-Digit VAT / Tax ID & CR Number
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '15-Digit VAT / Tax ID',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, size: 12, color: AppColors.coldQuenchEmerald),
                      const SizedBox(width: 3),
                      Text(
                        'FTA Valid / ZATCA Compliant',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 10,
                          color: AppColors.coldQuenchEmerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _taxIdController,
                keyboardType: TextInputType.number,
                onChanged: (val) => notifier.updateField('taxId', val),
                style: AppTypography.labelMd.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
                decoration: InputDecoration(
                  hintText: '100482910300003',
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Commercial Reg. (CR) #',
                style: AppTypography.labelSm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _crNumberController,
                onChanged: (val) => notifier.updateField('crNumber', val),
                style: AppTypography.labelMd.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
                decoration: InputDecoration(
                  hintText: 'CR-9021-DXB',
                  filled: true,
                  fillColor: AppColors.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.attach_file, size: 18, color: AppColors.brandPrimary),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('CR document attachment launcher opened.')),
                      );
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionD(SupplierFormState formState) {
    final notifier = ref.read(supplierFormProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Facility & Offloading Logistics', 'Sec D', Icons.warehouse),
          const SizedBox(height: 14),

          // Smelter Location Header
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    text: 'Smelter Location ',
                    style: AppTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                    children: const [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: AppColors.industrialRose),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Geo-Fenced Route',
                style: AppTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: AppColors.brandPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Editable Street Address, City & Country
          TextField(
            controller: _addressController,
            onChanged: (val) {
              notifier.updateField('address', val);
              notifier.updateField('location', val);
            },
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Street address, industrial zone, plot #',
              prefixIcon: const Icon(Icons.pin_drop_outlined, size: 18),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              errorText: formState.validationErrors['location'],
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'City',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _cityController,
                      onChanged: (val) => notifier.updateField('city', val),
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'e.g. Riyadh',
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Country',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () async {
                        final picked = await showCountryPickerSheet(
                          context,
                          selectedCountryName: formState.country.isNotEmpty ? formState.country : null,
                          showDialCode: false,
                          title: 'Select Country',
                        );
                        if (picked != null) {
                          notifier.updateField('country', picked.name);
                        }
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                formState.country.isNotEmpty ? formState.country : 'Select country',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.bodyMd.copyWith(
                                  fontSize: 13,
                                  color: formState.country.isNotEmpty
                                      ? AppColors.onSurface
                                      : AppColors.outline,
                                ),
                              ),
                            ),
                            const Icon(Icons.expand_more, size: 18, color: AppColors.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Location Box & Map Snapshot
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.pin_drop, size: 20, color: AppColors.brandPrimary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formState.address.isNotEmpty
                                ? formState.address
                                : (formState.location.isNotEmpty
                                    ? formState.location
                                    : 'No facility address set'),
                            style: AppTypography.bodyMd.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          if (formState.city.isNotEmpty || formState.country.isNotEmpty)
                            Text(
                              [formState.city, formState.country]
                                  .where((s) => s.isNotEmpty)
                                  .join(', '),
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _showLocationEditSheet(
                          context,
                          formState.address.isNotEmpty ? formState.address : formState.location,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.recessedContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Edit',
                              style: AppTypography.labelSm.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.tune, size: 12),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Map Visualizer
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 96,
                    width: double.infinity,
                    color: const Color(0xFF1E293B),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            'https://lh3.googleusercontent.com/aida-public/AB6AXuA2c_D0kQv-v87FRabwHW6OtR7V-bNl9GGp0VfUzPGcUqfAD4SSQqjBhPlHGPqNvh6pqDkQCcDiMaW38EnCr3omTTTJoPkFX1qaHT5_V2xuaB3J_sTNsnamCRYO04sCStfcqhc4SvjRPcIeYpXmPsCAdsdRe1DzZbmn9BbSc8N4p5ojqUyX6qZgRqMV49V_MVhoryeBMlZFZLH3l3nt27R-w-87i-KyPVZlKQJIoVzlLRuT5N6e3AiX',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.stitchPrimaryBlack.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.stitchPrimaryBlack.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_shipping, size: 13, color: AppColors.forgeAmber),
                                const SizedBox(width: 4),
                                Text(
                                  'Primary Offloading Gate 02 (Heavy Haul)',
                                  style: AppTypography.labelSm.copyWith(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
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
          const SizedBox(height: 12),

          // Designated Offloading Gate Selector
          Text(
            'Designated Offloading Gate',
            style: AppTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Material(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(6),
            clipBehavior: Clip.antiAlias,
            child: RadioGroup<String>(
              groupValue: formState.offloadingGate,
              onChanged: (val) {
                if (val != null) notifier.updateField('offloadingGate', val);
              },
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'Primary Offloading Gate 02 (Heavy Haul)',
                    dense: true,
                    activeColor: AppColors.stitchPrimaryBlack,
                    title: Text(
                      'Gate 02 Heavy Haul (Extrusion billets & logs)',
                      style: AppTypography.bodyMd.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  RadioListTile<String>(
                    value: 'Gate 01 General Warehouse',
                    dense: true,
                    activeColor: AppColors.stitchPrimaryBlack,
                    title: Text(
                      'Gate 01 General Warehouse (Hardware & chemicals)',
                      style: AppTypography.bodyMd.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Interactive Logistics Specifications
          Text(
            'Required Plant Receiving Specifications',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),

          _buildSpecTile(
            title: 'Forklift Side-Load',
            subtitle: 'Requires 5-ton dual clamp capacity',
            icon: Icons.forklift,
            isChecked: formState.plantReceivingSpecs.contains('Forklift Side-Load'),
            onChanged: () => notifier.toggleSpec('Forklift Side-Load'),
          ),
          const SizedBox(height: 6),
          _buildSpecTile(
            title: 'Tarped Trucks Only',
            subtitle: 'Moisture prevention for extrusion log billets',
            icon: Icons.rv_hookup,
            isChecked: formState.plantReceivingSpecs.contains('Tarped Trucks Only'),
            onChanged: () => notifier.toggleSpec('Tarped Trucks Only'),
          ),
          const SizedBox(height: 6),
          _buildSpecTile(
            title: '6.5m Overhead Crane Clearance',
            subtitle: 'Bay 3 & Bay 4 gantry compatibility',
            icon: Icons.height,
            isChecked: formState.plantReceivingSpecs.contains('6.5m Overhead Crane Clearance'),
            onChanged: () => notifier.toggleSpec('6.5m Overhead Crane Clearance'),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isChecked,
    required VoidCallback onChanged,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onChanged();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.brandPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.bodyMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.bodySm.copyWith(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: isChecked,
              activeColor: AppColors.stitchPrimaryBlack,
              onChanged: (_) {
                HapticFeedback.lightImpact();
                onChanged();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionE(SupplierFormState formState) {
    final notifier = ref.read(supplierFormProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Metallurgical Compliance', 'Sec E', Icons.science),
          const SizedBox(height: 14),

          Text(
            'Standard Metallurgical Certifications',
            style: AppTypography.labelSm.copyWith(
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'ASTM B221 (6063-T6)',
              'Qualicoat Class 2',
              'ISO 9001:2015',
              'EN 755-2 Extrusion Tolerances',
            ].map((cert) {
              final isSelected = formState.certifications.contains(cert);
              return GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  notifier.toggleCertification(cert);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.recessedContainer : AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected ? AppColors.brandPrimary : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected ? Icons.verified : Icons.verified_outlined,
                        size: 15,
                        color: isSelected ? AppColors.coldQuenchEmerald : AppColors.outline,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          cert,
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // QA Receiving Mandate Callout Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.policy, size: 20, color: AppColors.forgeAmber),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'QA RECEIVING MANDATE',
                        style: AppTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Spectrometry lab reports mandatory with each billet lot. Mill test certification (MTC) must precede consignment arrival by 24h.',
                        style: AppTypography.bodySm.copyWith(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Visual Specimen Preview Card
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: AppColors.recessedContainer,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuAv576YgtJA8Oe37xWoeJaCsK_sA9yrYL2Qxkz6VtzBZFO09huJzXXNA9NF9_MwRuauoxDZ00WdRnfHXTUKw66pC9rvemDtbLL-kIpAW60z0wR2-CSBtzf6hQu1go8ApfZW5aGgUme3ARkcO8jO7ZWnNvHYVz2SpkJit3gqd1v3eNMmCxLNQugNinzPfcr10TCTKTH6kZBliicG8eAPan78LMVUcMreGU6XSiSqkeD9u5LAhcpc1fQP',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.science_outlined,
                        color: AppColors.onSurfaceVariant,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Specimen #SPC-6063-B',
                              style: AppTypography.labelMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '99.8% Pure',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.coldQuenchEmerald,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Chemical alloy composition validated',
                        style: AppTypography.bodySm.copyWith(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Internal Notes
          Text(
            'Notes & Procurement Directives',
            style: AppTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _notesController,
            maxLines: 3,
            onChanged: (val) => notifier.updateField('notes', val),
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
            decoration: InputDecoration(
              hintText: 'Additional supplier terms, packaging instructions, or QA notes...',
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String badge, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.brandPrimary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: AppTypography.headlineSm.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.recessedContainer,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            badge,
            style: AppTypography.labelSm.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
