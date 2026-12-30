import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_error.dart';
import '../../data/models/customer.dart';
import '../../data/models/inventory_item.dart';
import '../../data/models/sales_order.dart';
import '../../data/models/sales_order_payload.dart';
import '../../data/models/user.dart';
import '../../data/repositories/sales_order_repository.dart';

// ── Form item model ──────────────────────────────────────
class SalesOrderFormItem {
  final String itemId;
  final String itemLabel;
  final int quantity;
  final int requestedQuantity;
  final double? height;
  final double? unitWeight;
  final String? imagePath;
  final String? code;
  final String? locationName;
  final int? availableQty;
  final String? notes;
  final String? groupId;
  final String? groupName;

  const SalesOrderFormItem({
    this.itemId = '',
    this.itemLabel = '',
    this.quantity = 1,
    this.requestedQuantity = 1,
    this.height,
    this.unitWeight,
    this.imagePath,
    this.code,
    this.locationName,
    this.availableQty,
    this.notes,
    this.groupId,
    this.groupName,
  });

  SalesOrderFormItem copyWith({
    String? itemId,
    String? itemLabel,
    int? quantity,
    int? requestedQuantity,
    double? height,
    double? unitWeight,
    String? imagePath,
    String? code,
    String? locationName,
    int? availableQty,
    String? notes,
    String? groupId,
    String? groupName,
  }) {
    return SalesOrderFormItem(
      itemId: itemId ?? this.itemId,
      itemLabel: itemLabel ?? this.itemLabel,
      quantity: quantity ?? this.quantity,
      requestedQuantity: requestedQuantity ?? this.requestedQuantity,
      height: height ?? this.height,
      unitWeight: unitWeight ?? this.unitWeight,
      imagePath: imagePath ?? this.imagePath,
      code: code ?? this.code,
      locationName: locationName ?? this.locationName,
      availableQty: availableQty ?? this.availableQty,
      notes: notes ?? this.notes,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
    );
  }

  double get estimatedWeight {
    final effectiveHeight = height ?? 6.0;
    final effectiveUnitWeight = unitWeight ?? (effectiveHeight * 1.5);
    return quantity * effectiveUnitWeight;
  }
}

// ── Form state ───────────────────────────────────────────
class SalesOrderFormState {
  final Customer? customer;
  final User? preparer;
  final String orderNumber;
  final String notes;
  final bool isPainting;
  final String? colorId;
  final String colorName;
  final String colorHex;
  final bool isRush;
  final DateTime? targetDispatchDate;
  final String packagingDirectives;
  final int currentStep; // 1: Details, 2: Coating, 3: Review & Items
  final List<SalesOrderFormItem> items;
  final List<String?> stockErrors;
  final bool isSubmitting;
  final String? error;
  final bool isEditing;
  final String? editOrderId;
  final SalesOrderStatus? editingOrderStatus;
  final String? referenceOrderId;
  final String? referenceOrderNumber;
  final List<SalesOrderReference> referencedBy;

  const SalesOrderFormState({
    this.customer,
    this.preparer,
    this.orderNumber = '#SO-AUTO-NEW',
    this.notes = '',
    this.isPainting = false,
    this.colorId,
    this.colorName = 'RAL 7016 Anthracite Grey',
    this.colorHex = '#2B303A',
    this.isRush = false,
    this.targetDispatchDate,
    this.packagingDirectives = '',
    this.currentStep = 1,
    this.items = const [],
    this.stockErrors = const [],
    this.isSubmitting = false,
    this.error,
    this.isEditing = false,
    this.editOrderId,
    this.editingOrderStatus,
    this.referenceOrderId,
    this.referenceOrderNumber,
    this.referencedBy = const [],
  });

  bool get isLivePhaseEdit =>
      isEditing &&
      (editingOrderStatus == SalesOrderStatus.preparation ||
          editingOrderStatus == SalesOrderStatus.review);

  SalesOrderFormState copyWith({
    Customer? customer,
    User? preparer,
    String? orderNumber,
    String? notes,
    bool? isPainting,
    String? colorId,
    String? colorName,
    String? colorHex,
    bool? isRush,
    DateTime? targetDispatchDate,
    String? packagingDirectives,
    int? currentStep,
    List<SalesOrderFormItem>? items,
    List<String?>? stockErrors,
    bool? isSubmitting,
    String? error,
    bool? isEditing,
    String? editOrderId,
    SalesOrderStatus? editingOrderStatus,
    String? referenceOrderId,
    String? referenceOrderNumber,
    bool clearReferenceOrder = false,
    List<SalesOrderReference>? referencedBy,
  }) {
    return SalesOrderFormState(
      customer: customer ?? this.customer,
      preparer: preparer ?? this.preparer,
      orderNumber: orderNumber ?? this.orderNumber,
      notes: notes ?? this.notes,
      isPainting: isPainting ?? this.isPainting,
      colorId: colorId ?? this.colorId,
      colorName: colorName ?? this.colorName,
      colorHex: colorHex ?? this.colorHex,
      isRush: isRush ?? this.isRush,
      targetDispatchDate: targetDispatchDate ?? this.targetDispatchDate,
      packagingDirectives: packagingDirectives ?? this.packagingDirectives,
      currentStep: currentStep ?? this.currentStep,
      items: items ?? this.items,
      stockErrors: stockErrors ?? this.stockErrors,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
      isEditing: isEditing ?? this.isEditing,
      editOrderId: editOrderId ?? this.editOrderId,
      editingOrderStatus: editingOrderStatus ?? this.editingOrderStatus,
      referenceOrderId: clearReferenceOrder
          ? null
          : (referenceOrderId ?? this.referenceOrderId),
      referenceOrderNumber: clearReferenceOrder
          ? null
          : (referenceOrderNumber ?? this.referenceOrderNumber),
      referencedBy: referencedBy ?? this.referencedBy,
    );
  }

  double get totalExtrusionLength {
    return items.fold(0.0, (sum, i) => sum + (i.quantity * (i.height ?? 6.0)));
  }

  double get totalTheoreticalMass {
    return items.fold(0.0, (sum, i) => sum + i.estimatedWeight);
  }

  int get totalPieces {
    return items.fold(0, (sum, i) => sum + i.quantity);
  }

  int get profileLengths => items
      .where((i) =>
          !i.itemLabel.toLowerCase().contains('weatherseal') &&
          !i.itemLabel.toLowerCase().contains('gasket'))
      .fold(0, (sum, i) => sum + i.quantity);

  double get profileTotalMeters => items
      .where((i) =>
          !i.itemLabel.toLowerCase().contains('weatherseal') &&
          !i.itemLabel.toLowerCase().contains('gasket'))
      .fold(0.0, (sum, i) => sum + (i.quantity * (i.height ?? 6.0)));

  int get hardwareRolls => items
      .where((i) =>
          i.itemLabel.toLowerCase().contains('weatherseal') ||
          i.itemLabel.toLowerCase().contains('gasket'))
      .fold(0, (sum, i) => sum + i.quantity);

  double get hardwareTotalMeters => (hardwareRolls * 100.0);

  double get allocationPercentage {
    if (items.isEmpty) return 100.0;
    final totalOrdered = items.fold<int>(0, (sum, i) => sum + i.quantity);
    if (totalOrdered <= 0) return 100.0;
    final totalAllocated = items.fold<int>(0, (sum, i) {
      final avail = i.availableQty ?? i.quantity;
      return sum + (avail < i.quantity ? avail : i.quantity);
    });
    return (totalAllocated / totalOrdered) * 100.0;
  }

  int get backorderItemsCount => items
      .where((i) => (i.availableQty != null && i.quantity > i.availableQty!))
      .length;

  int get totalBackorderUnits => items.fold(
      0,
      (sum, i) =>
          sum +
          ((i.availableQty != null && i.quantity > i.availableQty!)
              ? (i.quantity - i.availableQty!)
              : 0));

  double get baseMetalCost =>
      totalTheoreticalMass > 0 ? totalTheoreticalMass * 29.94 : 0.0;
  double get coatingSurcharge =>
      isPainting && totalTheoreticalMass > 0 ? totalTheoreticalMass * 9.15 : 0.0;
  double get accessoryCost => items.any((i) =>
          i.itemLabel.toLowerCase().contains('weatherseal') ||
          i.itemLabel.toLowerCase().contains('gasket'))
      ? (hardwareRolls > 0 ? hardwareRolls * 40.0 : 2000.0)
      : 0.0;
  double get estimatedOrderTotal =>
      baseMetalCost + coatingSurcharge + accessoryCost;

  bool get canSubmit =>
      customer != null &&
      items.isNotEmpty &&
      items.every((i) => i.itemId.isNotEmpty && i.quantity >= 1) &&
      !isSubmitting;
}

// ── Notifier ────────────────────────────────────────
class SalesOrderFormNotifier extends Notifier<SalesOrderFormState> {
  @override
  SalesOrderFormState build() {
    return const SalesOrderFormState();
  }

  SalesOrderRepository get _repo => ref.read(salesOrderRepositoryProvider);

  void reset({User? currentUser}) {
    state = SalesOrderFormState(
      orderNumber: '#SO-AUTO-NEW',
      preparer: currentUser,
      targetDispatchDate: DateTime.now().add(const Duration(days: 14)),
      isPainting: false,
      isRush: false,
      packagingDirectives: '',
      items: const [],
      stockErrors: const [],
      isEditing: false,
      editOrderId: null,
      editingOrderStatus: null,
      referenceOrderId: null,
      referenceOrderNumber: null,
      referencedBy: const [],
    );
  }

  void setStep(int step) {
    state = state.copyWith(currentStep: step);
  }

  void setCustomer(Customer? customer) {
    state = state.copyWith(customer: customer);
  }

  void setPreparer(User? preparer) {
    state = state.copyWith(preparer: preparer);
  }

  void setOrderNumber(String value) {
    state = state.copyWith(orderNumber: value);
  }

  void setNotes(String value) {
    state = state.copyWith(notes: value);
  }

  void togglePainting(bool value) {
    state = state.copyWith(isPainting: value, colorId: value ? state.colorId : null);
  }

  void setColor(String? id, String name, String hex) {
    state = state.copyWith(colorId: id, colorName: name, colorHex: hex);
  }

  void setRush(bool value) {
    state = state.copyWith(isRush: value);
  }

  void setTargetDispatchDate(DateTime? date) {
    state = state.copyWith(targetDispatchDate: date);
  }

  void setPackagingDirectives(String value) {
    state = state.copyWith(packagingDirectives: value);
  }

  void setReferenceOrder(SalesOrderReference? reference) {
    if (reference == null) {
      state = state.copyWith(clearReferenceOrder: true);
    } else {
      state = state.copyWith(
        referenceOrderId: reference.id,
        referenceOrderNumber: reference.orderNumber,
      );
    }
  }

  // ── Item management ──────────────────────────────────
  void addEmptyItem() {
    state = state.copyWith(
      items: [...state.items, const SalesOrderFormItem()],
      stockErrors: [...state.stockErrors, null],
    );
  }

  void addItemWithDetails({
    required String itemId,
    required String itemLabel,
    required String code,
    required String locationName,
    required int availableQty,
    double height = 6.00,
    int quantity = 24,
    double unitWeight = 4.85,
    String? notes,
    String? imagePath,
    String? groupId,
    String? groupName,
  }) {
    final newItem = SalesOrderFormItem(
      itemId: itemId,
      itemLabel: itemLabel,
      code: code,
      locationName: locationName,
      availableQty: availableQty,
      height: height,
      quantity: quantity,
      requestedQuantity: quantity,
      unitWeight: unitWeight,
      notes: notes,
      imagePath: imagePath,
      groupId: groupId,
      groupName: groupName,
    );
    state = state.copyWith(
      items: [...state.items, newItem],
      stockErrors: [...state.stockErrors, null],
    );
  }

  void removeItem(int index) {
    if (index >= 0 && index < state.items.length) {
      final items = List<SalesOrderFormItem>.from(state.items)..removeAt(index);
      final errors = List<String?>.from(state.stockErrors)..removeAt(index);
      state = state.copyWith(items: items, stockErrors: errors);
    }
  }

  void selectItem(int index, InventoryItem inventoryItem, String displayName) {
    final items = List<SalesOrderFormItem>.from(state.items);
    items[index] = items[index].copyWith(
      itemId: inventoryItem.id,
      itemLabel: displayName,
      imagePath: inventoryItem.imagePath,
      code: inventoryItem.code,
      locationName: inventoryItem.location,
      availableQty: inventoryItem.availableQty.toInt(),
      height: inventoryItem.height > 0 ? inventoryItem.height : 6.00,
      groupName: inventoryItem.group.trim().isNotEmpty
          ? inventoryItem.group.trim()
          : null,
    );
    final errors = List<String?>.from(state.stockErrors);
    errors[index] = null;
    state = state.copyWith(items: items, stockErrors: errors);
  }

  void updateQuantity(int index, int qty) {
    if (index < 0 || index >= state.items.length) return;
    final items = List<SalesOrderFormItem>.from(state.items);
    final current = items[index];
    final nextQty = qty > 0 ? qty : 1;
    items[index] = current.copyWith(
      quantity: nextQty,
      requestedQuantity: nextQty,
    );
    state = state.copyWith(items: items);
  }

  void updateHeight(int index, double? height) {
    if (index < 0 || index >= state.items.length) return;
    final items = List<SalesOrderFormItem>.from(state.items);
    items[index] = items[index].copyWith(height: height);
    state = state.copyWith(items: items);
  }

  void updateItemNotes(int index, String notes) {
    if (index < 0 || index >= state.items.length) return;
    final items = List<SalesOrderFormItem>.from(state.items);
    items[index] = items[index].copyWith(notes: notes);
    state = state.copyWith(items: items);
  }

  void loadExistingOrder(SalesOrder order) {
    final isActiveStatus = order.status == SalesOrderStatus.preparation ||
        order.status == SalesOrderStatus.review;

    final formItems = order.items.map((i) {
      final qty = i.quantity.toInt();
      final reqQty = (i.requestedQuantity ?? i.quantity).toInt();
      final baseAvailable =
          i.itemAvailableQty?.toInt() ?? i.item.availableQty.toInt();
      final effectiveAvailable =
          isActiveStatus ? (baseAvailable + qty) : baseAvailable;

      return SalesOrderFormItem(
        itemId: i.item.id,
        itemLabel: i.item.nameEn.isNotEmpty ? i.item.nameEn : i.item.code,
        quantity: qty,
        requestedQuantity: reqQty,
        height: i.height,
        unitWeight: i.unitWeight,
        imagePath: i.item.imagePath,
        code: i.item.code,
        locationName: i.item.location,
        availableQty: effectiveAvailable,
        notes: i.notes,
        groupId: i.groupId,
        groupName: i.effectiveGroupName,
      );
    }).toList();

    state = SalesOrderFormState(
      customer: Customer(
        id: order.customerId,
        firstName: order.customerName ?? '',
        lastName: '',
        email: '',
        location: order.customerLocation ?? '',
      ),
      orderNumber: order.orderNumber,
      notes: order.notes ?? '',
      isPainting: order.isPainting,
      colorId: order.colorId,
      colorName: order.color ?? 'RAL 7016 Anthracite Grey',
      colorHex: order.colorHex ?? '#2B303A',
      items: formItems,
      stockErrors: List.filled(formItems.length, null),
      isEditing: true,
      editOrderId: order.id,
      editingOrderStatus: order.status,
      referenceOrderId: order.referenceOrderId,
      referenceOrderNumber: order.referenceOrderNumber,
      referencedBy: order.referencedBy,
    );
  }

  // ── Submit Order ────────────────────────────────────
  Future<String?> submitOrder({bool asDraft = false}) async {
    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final customerId = state.customer?.id ?? '';
      final preparerId = state.preparer?.id ?? '';

      final payload = SalesOrderPayload(
        customerId: customerId,
        preparerId: preparerId,
        orderNumber: state.orderNumber.isNotEmpty &&
                state.orderNumber != '#SO-AUTO-NEW'
            ? state.orderNumber
            : null,
        notes: state.notes,
        isPainting: state.isPainting,
        colorId: state.isPainting ? state.colorId : null,
        referenceOrderId: state.referenceOrderId,
        items: state.items
            .map((i) => SalesOrderItemPayload(
                  itemId: i.itemId,
                  quantity: i.quantity,
                  requestedQuantity: i.requestedQuantity,
                  height: i.height,
                  notes: i.notes,
                ))
            .toList(),
      );

      String orderId;
      if (state.isEditing && state.editOrderId != null) {
        await _repo.updateOrder(state.editOrderId!, payload);
        orderId = state.editOrderId!;
      } else {
        orderId = await _repo.createOrder(payload);
      }

      // Skip status transition when editing an active preparation/review order
      if (!asDraft && !state.isLivePhaseEdit) {
        await _repo.updateStatus(orderId, 'preparation');
      }

      state = state.copyWith(isSubmitting: false);
      return orderId;
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      state = state.copyWith(isSubmitting: false, error: apiErr.message);
      return null;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ── Provider ─────────────────────────────────────────────
final salesOrderFormProvider =
    NotifierProvider<SalesOrderFormNotifier, SalesOrderFormState>(() {
  return SalesOrderFormNotifier();
});
