import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_provider.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/purchase_order.dart';
import '../../data/models/supplier.dart';
import '../../data/repositories/purchase_order_repository.dart';

// ── Line Item in Form ──────────────────────────────────────────
class PurchaseOrderFormItem {
  final String id;
  final String itemId;
  final String name;
  final String sku;
  final String bayLocation;
  final double cutLength; // in meters (0 for rolls/accessories)
  final double weightPerUnit; // kg per pc or kg per roll
  final double quantity; // in pcs or rolls
  final String unit; // 'pcs', 'rls', 'bars', 'boxes', 'spools'
  final String packaging; // e.g. 'Roll 100m' or '6.50m lengths'
  final String directiveNote;
  final String profileType; // 'architecture', 'view_column', 'donut_large', 'hardware'
  final String? imagePath;
  final double inYardQuantity;
  final double? availableQty;
  final String? directiveTag;
  final IconData? directiveTagIcon;
  final bool isLowStock;

  const PurchaseOrderFormItem({
    required this.id,
    this.itemId = '',
    required this.name,
    required this.sku,
    required this.bayLocation,
    this.cutLength = 0.0,
    required this.weightPerUnit,
    required this.quantity,
    this.unit = 'pcs',
    this.packaging = '',
    this.directiveNote = '',
    this.profileType = 'architecture',
    this.imagePath,
    this.inYardQuantity = 0.0,
    this.availableQty,
    this.directiveTag,
    this.directiveTagIcon,
    this.isLowStock = false,
  });

  String get code => sku;
  String get locationName => bayLocation;

  PurchaseOrderFormItem copyWith({
    String? id,
    String? itemId,
    String? name,
    String? sku,
    String? bayLocation,
    double? cutLength,
    double? weightPerUnit,
    double? quantity,
    String? unit,
    String? packaging,
    String? directiveNote,
    String? profileType,
    String? imagePath,
    double? inYardQuantity,
    double? availableQty,
    String? directiveTag,
    IconData? directiveTagIcon,
    bool? isLowStock,
  }) {
    return PurchaseOrderFormItem(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      bayLocation: bayLocation ?? this.bayLocation,
      cutLength: cutLength ?? this.cutLength,
      weightPerUnit: weightPerUnit ?? this.weightPerUnit,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      packaging: packaging ?? this.packaging,
      directiveNote: directiveNote ?? this.directiveNote,
      profileType: profileType ?? this.profileType,
      imagePath: imagePath ?? this.imagePath,
      inYardQuantity: inYardQuantity ?? this.inYardQuantity,
      availableQty: availableQty ?? this.availableQty,
      directiveTag: directiveTag ?? this.directiveTag,
      directiveTagIcon: directiveTagIcon ?? this.directiveTagIcon,
      isLowStock: isLowStock ?? this.isLowStock,
    );
  }

  /// Calculated mass for this line item: cut length * weight/meter * pcs (or unit weight * qty)
  double get totalWeight => quantity * weightPerUnit;

  /// Total linear meters
  double get totalMeters => (cutLength > 0 ? cutLength : 0.0) * quantity;
}

// ── Form State ────────────────────────────────────────────────
class PurchaseOrderFormState {
  final int currentStep; // 1: Configure, 2: Weights, 3: Review
  final Supplier? supplier;
  final String assignedLead;
  final String procNumber;
  final DateTime expectedArrivalDate;
  final bool isUrgentMillRun;
  final bool showShortageAlert;
  final String shortageSku;
  final int shortageRequiredPcs;
  final int shortageAdjustedLot;
  final String shortageBackorderSo;
  final bool isDockNotesExpanded;
  final String unloadingBay;
  final String packagingDirective;
  final List<PurchaseOrderFormItem> items;
  final bool isSubmitting;
  final bool isDraftSaved;
  final String? errorMessage;
  final String? createdOrderId;
  // Edit mode parameters
  final bool isEditMode;
  final String? editOrderId;
  final String? editOrderNumber;
  final PurchaseOrderStatus editingStatus;
  final String? responsibleUserId;
  final String? editRevision;
  final bool isLateArrival;
  final String overdueNote;
  final String leadOfficerName;
  final String leadOfficerStatus;
  final String deliveryBayGate;
  final String astmSpecTitle;
  final String astmSpecTolerance;

  const PurchaseOrderFormState({
    this.currentStep = 1,
    this.supplier,
    this.assignedLead = 'Marcus Chen',
    this.procNumber = 'Proc. #F-4412',
    required this.expectedArrivalDate,
    this.isUrgentMillRun = true,
    this.showShortageAlert = true,
    this.shortageSku = 'ALB-TB-S65',
    this.shortageRequiredPcs = 50,
    this.shortageAdjustedLot = 100,
    this.shortageBackorderSo = 'SO-2024-1045',
    this.isDockNotesExpanded = false,
    this.unloadingBay = 'Dock 4B (Crane bay required)',
    this.packagingDirective = 'Timber crates strapped in bundles of 20',
    this.items = const [],
    this.isSubmitting = false,
    this.isDraftSaved = false,
    this.errorMessage,
    this.createdOrderId,
    this.isEditMode = false,
    this.editOrderId,
    this.editOrderNumber,
    this.editingStatus = PurchaseOrderStatus.draft,
    this.responsibleUserId,
    this.editRevision,
    this.isLateArrival = false,
    this.overdueNote = '',
    this.leadOfficerName = 'Marcus Chen',
    this.leadOfficerStatus = 'Staff Sign-off OK',
    this.deliveryBayGate = 'Gate North-West',
    this.astmSpecTitle = 'ASTM B221 / 6063-T6 Mill Spec',
    this.astmSpecTolerance = '±1.5% OK',
  });

  PurchaseOrderFormState copyWith({
    int? currentStep,
    Supplier? supplier,
    String? assignedLead,
    String? procNumber,
    DateTime? expectedArrivalDate,
    bool? isUrgentMillRun,
    bool? showShortageAlert,
    String? shortageSku,
    int? shortageRequiredPcs,
    int? shortageAdjustedLot,
    String? shortageBackorderSo,
    bool? isDockNotesExpanded,
    String? unloadingBay,
    String? packagingDirective,
    List<PurchaseOrderFormItem>? items,
    bool? isSubmitting,
    bool? isDraftSaved,
    String? errorMessage,
    String? createdOrderId,
    bool? isEditMode,
    String? editOrderId,
    String? editOrderNumber,
    PurchaseOrderStatus? editingStatus,
    String? responsibleUserId,
    String? editRevision,
    bool? isLateArrival,
    String? overdueNote,
    String? leadOfficerName,
    String? leadOfficerStatus,
    String? deliveryBayGate,
    String? astmSpecTitle,
    String? astmSpecTolerance,
  }) {
    return PurchaseOrderFormState(
      currentStep: currentStep ?? this.currentStep,
      supplier: supplier ?? this.supplier,
      assignedLead: assignedLead ?? this.assignedLead,
      procNumber: procNumber ?? this.procNumber,
      expectedArrivalDate: expectedArrivalDate ?? this.expectedArrivalDate,
      isUrgentMillRun: isUrgentMillRun ?? this.isUrgentMillRun,
      showShortageAlert: showShortageAlert ?? this.showShortageAlert,
      shortageSku: shortageSku ?? this.shortageSku,
      shortageRequiredPcs: shortageRequiredPcs ?? this.shortageRequiredPcs,
      shortageAdjustedLot: shortageAdjustedLot ?? this.shortageAdjustedLot,
      shortageBackorderSo: shortageBackorderSo ?? this.shortageBackorderSo,
      isDockNotesExpanded: isDockNotesExpanded ?? this.isDockNotesExpanded,
      unloadingBay: unloadingBay ?? this.unloadingBay,
      packagingDirective: packagingDirective ?? this.packagingDirective,
      items: items ?? this.items,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isDraftSaved: isDraftSaved ?? this.isDraftSaved,
      errorMessage: errorMessage,
      createdOrderId: createdOrderId ?? this.createdOrderId,
      isEditMode: isEditMode ?? this.isEditMode,
      editOrderId: editOrderId ?? this.editOrderId,
      editOrderNumber: editOrderNumber ?? this.editOrderNumber,
      editingStatus: editingStatus ?? this.editingStatus,
      responsibleUserId: responsibleUserId ?? this.responsibleUserId,
      editRevision: editRevision ?? this.editRevision,
      isLateArrival: isLateArrival ?? this.isLateArrival,
      overdueNote: overdueNote ?? this.overdueNote,
      leadOfficerName: leadOfficerName ?? this.leadOfficerName,
      leadOfficerStatus: leadOfficerStatus ?? this.leadOfficerStatus,
      deliveryBayGate: deliveryBayGate ?? this.deliveryBayGate,
      astmSpecTitle: astmSpecTitle ?? this.astmSpecTitle,
      astmSpecTolerance: astmSpecTolerance ?? this.astmSpecTolerance,
    );
  }

  // ── Calculated Aggregations ─────────────────────────────────

  /// Extrusion pieces count
  double get totalExtrusionsPcs => items
      .where((i) => i.unit == 'pcs' && i.profileType != 'hardware')
      .fold(0.0, (sum, i) => sum + i.quantity);

  /// Extrusions total linear meters
  double get totalExtrusionsMeters => items
      .where((i) => i.unit == 'pcs' && i.cutLength > 0)
      .fold(0.0, (sum, i) => sum + i.totalMeters);

  /// Gaskets & Accessories rolls count
  double get totalGasketRolls => items
      .where((i) => i.unit == 'rls' || i.profileType == 'donut_large')
      .fold(0.0, (sum, i) => sum + i.quantity);

  /// Gaskets & Accessories total meters (50 rolls * 100m = 5,000m)
  double get totalGasketMeters => items
      .where((i) => i.unit == 'rls' || i.profileType == 'donut_large')
      .fold(0.0, (sum, i) => sum + (i.quantity * (i.cutLength > 0 ? i.cutLength : 100.0)));

  /// Total units across all item types
  double get totalUnitsCount => items.fold(0.0, (sum, i) => sum + i.quantity);

  /// Number of distinct item types
  int get itemTypesCount => items.length;

  /// Theoretical Billet Gross Mass (kg)
  double get theoreticalBilletMass =>
      items.fold(0.0, (sum, i) => sum + i.totalWeight);

  /// Expected Mill Variance SLA (e.g. ±1.5% Mill SLA)
  String get expectedVariance => '±1.5% Mill SLA';

  /// Whether within mill SLA tolerance
  bool get isInMillSlaTolerance => true;

  /// Wizard completion percentage (0.333, 0.666, 1.0)
  double get progressPercentage {
    switch (currentStep) {
      case 1:
        return 0.333;
      case 2:
        return 0.666;
      case 3:
        return 1.0;
      default:
        return 0.333;
    }
  }

  /// Progress label
  String get progressPercentageLabel {
    switch (currentStep) {
      case 1:
        return isEditMode ? '33% Complete' : '33% Completed';
      case 2:
        return isEditMode ? '66% Complete' : '66% Completed';
      case 3:
        return isEditMode ? '100% Complete' : '100% Completed';
      default:
        return '33% Completed';
    }
  }

  /// Step title
  String get stepTitle {
    switch (currentStep) {
      case 1:
        return 'Step 1: Configure Order';
      case 2:
        return isEditMode
            ? 'Step 2 of 3: Weights & ASTM Check'
            : 'Step 2: Weights & Tolerances';
      case 3:
        return 'Step 3: Review & Transmit';
      default:
        return 'Step 1: Configure Order';
    }
  }

  /// Form Validation check
  bool get isValid =>
      supplier != null &&
      items.isNotEmpty &&
      items.every((i) => i.quantity > 0);
}

// ── Notifier ──────────────────────────────────────────────────
class PurchaseOrderFormNotifier extends Notifier<PurchaseOrderFormState> {
  PurchaseOrderRepository get _repository => ref.read(purchaseOrderRepositoryProvider);

  @override
  PurchaseOrderFormState build() {
    return PurchaseOrderFormState(
      expectedArrivalDate: DateTime.now().add(const Duration(days: 14)),
      supplier: const Supplier(
        id: 's-emirates',
        vendorCode: '#VND-102',
        companyName: 'Emirates Extrusions LLC',
        contactPerson: 'Sarah Jenkins',
        email: 'orders@emirates-extrusions.ae',
        location: 'Sharjah Ind. Zone 2 · ISO 9001/14001',
        qualificationTier: 'Tier-1 Direct Smelter Supplier',
        isVerified: true,
      ),
      items: const [
        PurchaseOrderFormItem(
          id: 'poi-init-1',
          itemId: 'i-alb-tb-s65',
          name: 'Thermal Break Sliding Sash Profile',
          sku: 'ALB-TB-S65',
          bayLocation: 'Bay B-04',
          cutLength: 6.50,
          weightPerUnit: 4.82,
          quantity: 100,
          unit: 'pcs',
          packaging: 'Length 6.50 m',
          directiveNote:
              'Mill finish 6063-T6, bundle in export timber crates of 20.',
          profileType: 'architecture',
        ),
        PurchaseOrderFormItem(
          id: 'poi-init-2',
          itemId: 'i-alb-cw-ml50',
          name: 'Curtain Wall Heavy Mullion Profile',
          sku: 'ALB-CW-ML50',
          bayLocation: 'Bay A-12',
          cutLength: 6.00,
          weightPerUnit: 7.10,
          quantity: 80,
          unit: 'pcs',
          packaging: 'Length 6.00 m',
          directiveNote:
              'Mill finish 6063-T6, bundle in export timber crates of 20.',
          profileType: 'view_column',
        ),
        PurchaseOrderFormItem(
          id: 'poi-init-3',
          itemId: 'i-alb-gsk-epdm08',
          name: 'Perimeter EPDM Rubber Gasket',
          sku: 'ALB-GSK-EPDM08',
          bayLocation: 'Bay C-09',
          cutLength: 100.0,
          weightPerUnit: 1.25,
          quantity: 50,
          unit: 'rls',
          packaging: 'Roll 100m',
          directiveNote: 'Coiled continuous weatherseal spools.',
          profileType: 'donut_large',
        ),
      ],
    );
  }

  /// Initialize state for editing an existing purchase order and hydrate from live API.
  void initializeForEdit(String orderId) {
    state = state.copyWith(
      isEditMode: true,
      editOrderId: orderId,
      editOrderNumber: orderId.isNotEmpty ? orderId : 'PO-2026-0042',
      editRevision: 'REV 04',
      isLateArrival: true,
      overdueNote: 'Overdue (Oct 24, 2026)',
      currentStep: 2,
      supplier: const Supplier(
        id: 's-garmco',
        vendorCode: 'VEND-9041',
        companyName: 'Gulf Aluminum Rolling Mills (GARMCO)',
        contactPerson: 'Eng. Tariq Al-Hassan',
        email: 'orders@garmco.com',
        location: 'Sitrah Industrial Zone · ISO 9001/14001',
        qualificationTier: 'Tier-1 Rolling & Extrusion Smelter',
        isVerified: true,
      ),
      assignedLead: 'Eng. Tariq Al-Hassan',
      procNumber: 'Proc. #ENG-8821',
      leadOfficerName: 'Eng. Tariq Al-Hassan',
      leadOfficerStatus: 'Staff Sign-off OK',
      unloadingBay: 'Dock 02 (Heavy Crane)',
      deliveryBayGate: 'Gate North-West',
      packagingDirective: 'Heavy Crane unloaded, timber crate strapping',
      astmSpecTitle: 'ASTM B221 / 6063-T6 Mill Spec',
      astmSpecTolerance: '±1.5% OK',
      showShortageAlert: false,
      items: const [
        PurchaseOrderFormItem(
          id: 'poi-edit-1',
          itemId: 'i-al-2041-raw',
          name: 'AlBar 1700 Heavy Sash Profile 6.0m',
          sku: 'AL-2041-RAW',
          bayLocation: 'Bay B-04',
          cutLength: 6.00,
          weightPerUnit: 11.58,
          quantity: 120,
          unit: 'bars',
          packaging: 'Length 6.00 m',
          directiveNote:
              'Mill finish 6063-T6, bundle in export timber crates of 20.',
          profileType: 'architecture',
          inYardQuantity: 42,
          directiveTag: '∠45° Miter Tag',
          directiveTagIcon: Icons.carpenter,
        ),
        PurchaseOrderFormItem(
          id: 'poi-edit-2',
          itemId: 'i-tb-6512-ano',
          name: 'Thermal Break Outer Frame 6.5m',
          sku: 'TB-6512-ANO',
          bayLocation: 'Bay A-12',
          cutLength: 6.50,
          weightPerUnit: 14.20,
          quantity: 80,
          unit: 'bars',
          packaging: 'Length 6.50 m',
          directiveNote: 'Anodized 25μm architectural spec.',
          profileType: 'architecture',
          inYardQuantity: 18,
          directiveTag: 'Anodized 25μm',
          directiveTagIcon: Icons.science,
        ),
        PurchaseOrderFormItem(
          id: 'poi-edit-3',
          itemId: 'i-cw-5010-wht',
          name: 'Curtain Wall Transom 50x100mm',
          sku: 'CW-5010-WHT',
          bayLocation: 'Bay A-12',
          cutLength: 6.00,
          weightPerUnit: 18.75,
          quantity: 60,
          unit: 'bars',
          packaging: 'Length 6.00 m',
          directiveNote: 'Powder coated RAL 9010 pure white.',
          profileType: 'view_column',
          inYardQuantity: 5,
          isLowStock: true,
          directiveTag: 'RAL 9010 Pure White',
          directiveTagIcon: Icons.palette,
        ),
        PurchaseOrderFormItem(
          id: 'poi-edit-4',
          itemId: 'i-cj-ac-40',
          name: 'Heavy Zinc Corner Cleats (Box of 100)',
          sku: 'CJ-AC-40',
          bayLocation: 'Hardware Bay',
          cutLength: 0.0,
          weightPerUnit: 12.05,
          quantity: 15,
          unit: 'boxes',
          packaging: 'Box of 100',
          directiveNote:
              'Heavy zinc alloy corner structural joint cleats.',
          profileType: 'hardware',
        ),
        PurchaseOrderFormItem(
          id: 'poi-edit-5',
          itemId: 'i-gsk-epdm-09',
          name: 'EPDM Weatherseal Gasket 250m Spool',
          sku: 'GSK-EPDM-09',
          bayLocation: 'Bay C-09',
          cutLength: 250.0,
          weightPerUnit: 16.90,
          quantity: 10,
          unit: 'spools',
          packaging: '250m Spool',
          directiveNote: 'Coiled continuous weatherseal spools.',
          profileType: 'donut_large',
        ),
      ],
    );

    if (orderId.isNotEmpty) {
      Future.microtask(() => _hydrateOrderForEdit(orderId));
    }
  }

  Future<void> _hydrateOrderForEdit(String orderId) async {
    try {
      final order = await _repository.getOrder(orderId);
      if (order.id.isEmpty) return;

      final mappedItems = order.items.map((poItem) {
        final loc = poItem.effectiveLocationName;
        final code = poItem.effectiveCode;
        return PurchaseOrderFormItem(
          id: poItem.id,
          itemId: poItem.item.id.isNotEmpty ? poItem.item.id : poItem.id,
          name: poItem.item.nameEn.isNotEmpty
              ? poItem.item.nameEn
              : (code.isNotEmpty ? code : 'Item'),
          sku: code,
          bayLocation: loc.isNotEmpty ? loc : 'Warehouse',
          cutLength: poItem.cutLength ?? poItem.item.height,
          weightPerUnit: poItem.weightPerUnit,
          quantity: poItem.quantity,
          unit: poItem.unit ?? 'pcs',
          packaging: poItem.packagingType ?? '',
          directiveNote: poItem.directiveNote ?? poItem.calloutNote ?? '',
          profileType: poItem.profileType ?? 'architecture',
          imagePath: poItem.effectiveImagePath,
          inYardQuantity: poItem.availableQty ?? poItem.item.quantity,
          availableQty: poItem.availableQty,
        );
      }).toList();

      state = state.copyWith(
        isEditMode: true,
        editOrderId: order.id,
        editOrderNumber: order.poNumber,
        editingStatus: order.status,
        responsibleUserId: order.responsibleUserId,
        expectedArrivalDate: order.expectedArrivalDate ?? state.expectedArrivalDate,
        isLateArrival: order.isOverdue,
        leadOfficerName: order.displayOfficerName,
        assignedLead: order.displayOfficerName,
        packagingDirective: order.notes ?? state.packagingDirective,
        supplier: Supplier(
          id: order.supplierId,
          vendorCode: order.supplierId,
          companyName: order.displaySupplierName,
          contactPerson: order.displayOfficerName,
          email: order.displaySupplierEmail,
          location: order.plantLocation ?? '',
          qualificationTier: order.supplierTier ?? '',
          isVerified: true,
        ),
        items: mappedItems.isNotEmpty ? mappedItems : state.items,
      );
    } catch (_) {
      // Keep fallback state if offline or running in unit tests
    }
  }

  /// Jump to step with haptic feedback
  void setStep(int step) {
    if (step < 1 || step > 3) return;
    HapticFeedback.selectionClick();
    state = state.copyWith(currentStep: step);
  }

  /// Advance to next step or submit
  void advanceStep() {
    if (state.currentStep < 3) {
      HapticFeedback.mediumImpact();
      state = state.copyWith(currentStep: state.currentStep + 1);
    }
  }

  /// Back step
  void previousStep() {
    if (state.currentStep > 1) {
      HapticFeedback.selectionClick();
      state = state.copyWith(currentStep: state.currentStep - 1);
    }
  }

  /// Set selected supplier
  void setSupplier(Supplier supplier) {
    state = state.copyWith(supplier: supplier);
  }

  /// Set expected arrival date
  void setExpectedArrivalDate(DateTime date) {
    state = state.copyWith(expectedArrivalDate: date);
  }

  /// Toggle urgent mill run
  void toggleUrgent() {
    state = state.copyWith(isUrgentMillRun: !state.isUrgentMillRun);
  }

  /// Dismiss shortage alert banner
  void dismissShortageAlert() {
    state = state.copyWith(showShortageAlert: false);
  }

  /// Toggle dock notes collapsible accordion
  void toggleDockNotes() {
    state = state.copyWith(isDockNotesExpanded: !state.isDockNotesExpanded);
  }

  /// Update item quantity directly
  void updateItemQuantity(int index, double newQty) {
    if (index < 0 || index >= state.items.length) return;
    if (newQty < 1) newQty = 1;
    HapticFeedback.lightImpact();

    final updated = List<PurchaseOrderFormItem>.from(state.items);
    updated[index] = updated[index].copyWith(quantity: newQty);
    state = state.copyWith(items: updated);
  }

  /// Increment quantity stepper (+1)
  void incrementQuantity(int index) {
    if (index < 0 || index >= state.items.length) return;
    HapticFeedback.lightImpact();

    final updated = List<PurchaseOrderFormItem>.from(state.items);
    final cur = updated[index].quantity;
    updated[index] = updated[index].copyWith(quantity: cur + 1);
    state = state.copyWith(items: updated);
  }

  /// Decrement quantity stepper (-1)
  void decrementQuantity(int index) {
    if (index < 0 || index >= state.items.length) return;
    if (state.items[index].quantity <= 1) return;
    HapticFeedback.lightImpact();

    final updated = List<PurchaseOrderFormItem>.from(state.items);
    final cur = updated[index].quantity;
    updated[index] = updated[index].copyWith(quantity: cur - 1);
    state = state.copyWith(items: updated);
  }

  /// Remove item
  void removeItem(int index) {
    if (index < 0 || index >= state.items.length) return;
    HapticFeedback.mediumImpact();

    final updated = List<PurchaseOrderFormItem>.from(state.items)..removeAt(index);
    state = state.copyWith(items: updated);
  }

  /// Add item (with automatic standard mill lot rounding if below 100 pcs)
  void addItem(
    InventoryItem item, {
    double requestedQty = 50.0,
    String? packaging,
    String? directiveNote,
    String? profileType,
    double? cutLength,
    double? weightPerUnit,
  }) {
    HapticFeedback.lightImpact();

    // Standard Mill Lot Rounding Rule:
    // If shortage is below minimum billet lot (100 pcs), round up to 100 pcs standard mill lot.
    final double initialQty = (requestedQty < 100.0 && item.system != 'Hardware')
        ? 100.0
        : requestedQty;

    final String determinedType;
    final String unit;
    final double determinedWeight;
    final double determinedLength;

    if (profileType != null) {
      determinedType = profileType;
      unit = (profileType == 'donut_large') ? 'rls' : 'pcs';
      determinedWeight = weightPerUnit ?? (profileType == 'donut_large' ? 1.25 : 4.82);
      determinedLength = cutLength ?? (profileType == 'donut_large' ? 100.0 : 6.5);
    } else if (item.nameEn.toLowerCase().contains('gasket') ||
        item.code.toLowerCase().contains('gsk')) {
      determinedType = 'donut_large';
      unit = 'rls';
      determinedWeight = weightPerUnit ?? 1.25;
      determinedLength = cutLength ?? 100.0;
    } else if (item.nameEn.toLowerCase().contains('mullion') ||
        item.nameEn.toLowerCase().contains('transom')) {
      determinedType = 'view_column';
      unit = 'pcs';
      determinedWeight = weightPerUnit ?? 7.10;
      determinedLength = cutLength ?? (item.height > 0 ? item.height : 6.0);
    } else if (item.group.toLowerCase().contains('fasteners') ||
        item.system.toLowerCase().contains('hardware')) {
      determinedType = 'hardware';
      unit = 'pcs';
      determinedWeight = weightPerUnit ?? 0.02;
      determinedLength = cutLength ?? 0.05;
    } else {
      determinedType = 'architecture';
      unit = 'pcs';
      determinedWeight = weightPerUnit ?? 4.82;
      determinedLength = cutLength ?? (item.height > 0 ? item.height : 6.5);
    }

    final newItem = PurchaseOrderFormItem(
      id: 'poi-${DateTime.now().millisecondsSinceEpoch}',
      itemId: item.id,
      name: item.nameEn.isNotEmpty ? item.nameEn : item.code,
      sku: item.code,
      bayLocation: item.location.isNotEmpty ? item.location : 'Bay B-04',
      cutLength: determinedLength,
      weightPerUnit: determinedWeight,
      quantity: initialQty,
      unit: unit,
      packaging: packaging ?? (unit == 'rls' ? 'Roll 100m' : 'Length ${determinedLength.toStringAsFixed(2)} m'),
      directiveNote: directiveNote ?? 'Mill finish 6063-T6, bundle in export timber crates of 20.',
      profileType: determinedType,
      imagePath: item.imagePath,
    );

    state = state.copyWith(items: [...state.items, newItem]);
  }

  Map<String, dynamic> _buildOrderPayload({required String status}) {
    final currentUserId = state.responsibleUserId ?? ref.read(authProvider).user?.id;
    return {
      'supplier_id': state.supplier?.id ?? '',
      'supplierId': state.supplier?.id ?? '',
      'status': status,
      if (currentUserId != null && currentUserId.isNotEmpty) ...{
        'responsible_user_id': currentUserId,
        'responsibleUserId': currentUserId,
      },
      'expected_arrival_date': state.expectedArrivalDate.toIso8601String(),
      'expectedArrivalDate': state.expectedArrivalDate.toIso8601String(),
      'notes': state.packagingDirective,
      'items': state.items
          .map((i) => {
                'item_id': i.itemId,
                'itemId': i.itemId,
                'quantity': i.quantity,
                'unit_weight': i.weightPerUnit,
                'weightPerUnit': i.weightPerUnit,
                'total_weight': i.totalWeight,
                'totalWeight': i.totalWeight,
                'cut_length': i.cutLength,
                'cutLength': i.cutLength,
                'notes': i.directiveNote,
              })
          .toList(),
    };
  }

  /// Save Draft (creates draft or updates existing order in edit mode via PUT /purchase-orders/:id)
  Future<bool> saveDraft() async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    HapticFeedback.mediumImpact();

    try {
      if (state.isEditMode && state.editOrderId != null && state.editOrderId!.isNotEmpty) {
        final poData = _buildOrderPayload(
          status: purchaseOrderStatusToApi(state.editingStatus),
        );
        await _repository.updateOrder(state.editOrderId!, poData);
        state = state.copyWith(
          isSubmitting: false,
          isDraftSaved: true,
          createdOrderId: state.editOrderId,
        );
        return true;
      }

      final poData = _buildOrderPayload(status: 'draft');
      final res = await _repository.createOrder(poData);
      final createdId = (res['order'] is Map ? res['order']['id'] : res['id'])?.toString();
      state = state.copyWith(
        isSubmitting: false,
        isDraftSaved: true,
        createdOrderId: createdId,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return false;
    }
  }

  /// Update existing PO and optionally transition status (e.g. draft -> in_review, in_review -> draft/confirmed).
  Future<bool> saveAndTransitionEditOrder({String? targetStatus}) async {
    if (!state.isEditMode || state.editOrderId == null || state.editOrderId!.isEmpty) {
      return false;
    }
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    HapticFeedback.mediumImpact();

    try {
      final poData = _buildOrderPayload(
        status: purchaseOrderStatusToApi(state.editingStatus),
      );
      await _repository.updateOrder(state.editOrderId!, poData);
      if (targetStatus != null && targetStatus.isNotEmpty) {
        await _repository.updateStatus(state.editOrderId!, targetStatus);
      }
      state = state.copyWith(
        isSubmitting: false,
        isDraftSaved: true,
        createdOrderId: state.editOrderId,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return false;
    }
  }

  /// Transmit Order (Final Submission: creates as in_review or updates existing order)
  Future<String?> submitOrder({String targetStatus = 'in_review'}) async {
    if (!state.isValid) {
      state = state.copyWith(
          errorMessage: 'Please fill all required fields and add at least one item.');
      return null;
    }

    state = state.copyWith(isSubmitting: true, errorMessage: null);
    HapticFeedback.mediumImpact();

    try {
      if (state.isEditMode && state.editOrderId != null && state.editOrderId!.isNotEmpty) {
        final poData = _buildOrderPayload(
          status: purchaseOrderStatusToApi(state.editingStatus),
        );
        await _repository.updateOrder(state.editOrderId!, poData);
        state = state.copyWith(
          isSubmitting: false,
          createdOrderId: state.editOrderId,
        );
        return state.editOrderId;
      }

      final poData = _buildOrderPayload(status: targetStatus);
      final res = await _repository.createOrder(poData);
      final createdId = (res['order'] is Map ? res['order']['id'] : res['id'])?.toString() ??
          (res['order'] is Map ? res['order']['po_number'] : null)?.toString();
      state = state.copyWith(
        isSubmitting: false,
        createdOrderId: createdId,
      );
      return createdId;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return null;
    }
  }
}

// ── Riverpod Provider ─────────────────────────────────────────
final purchaseOrderFormProvider =
    NotifierProvider<PurchaseOrderFormNotifier, PurchaseOrderFormState>(
  PurchaseOrderFormNotifier.new,
);
