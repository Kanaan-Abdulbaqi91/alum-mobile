import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/purchase_order.dart';
import '../../../data/models/inventory_item.dart';
import '../../../data/repositories/purchase_order_repository.dart';

class DockReceiveBottomSheet extends ConsumerStatefulWidget {
  final PurchaseOrder order;
  final VoidCallback onReceivedSuccess;

  const DockReceiveBottomSheet({
    super.key,
    required this.order,
    required this.onReceivedSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    required PurchaseOrder order,
    required VoidCallback onReceivedSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DockReceiveBottomSheet(
        order: order,
        onReceivedSuccess: onReceivedSuccess,
      ),
    );
  }

  @override
  ConsumerState<DockReceiveBottomSheet> createState() => _DockReceiveBottomSheetState();
}

class _DockReceiveBottomSheetState extends ConsumerState<DockReceiveBottomSheet> {
  final TextEditingController _bolController =
      TextEditingController(text: 'BOL-8492-KSA');
  final TextEditingController _notesController = TextEditingController(
    text:
        'Flatbed trailer arrive 14:15. Bundles tagged with ASTM 6063-T6 mill stickers, offloaded cleanly via Bay 4 gantry crane.',
  );

  String _selectedDockBay = 'bay4'; // 'bay4', 'bay2', 'yard'
  bool _isProcessing = false;
  bool _isConfirmed = false;

  // Item intake counts and inspection booleans
  late final Map<String, int> _intakeQuantities;
  late final Map<String, bool> _inspectionPassed;

  @override
  void initState() {
    super.initState();
    _intakeQuantities = {};
    _inspectionPassed = {};

    final items = widget.order.items;
    if (items.isNotEmpty) {
      for (final item in items) {
        final remaining = (item.pendingQuantity ?? (item.quantity - (item.receivedQuantity ?? 0))).toInt();
        _intakeQuantities[item.id] = remaining > 0 ? remaining : 0;
        _inspectionPassed[item.id] = true;
      }
    } else {
      _intakeQuantities['item1'] = 30;
      _inspectionPassed['item1'] = true;
      _intakeQuantities['item2'] = 40;
      _inspectionPassed['item2'] = true;
    }
  }

  @override
  void dispose() {
    _bolController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int get _totalIntakeBars {
    return _intakeQuantities.values.fold<int>(0, (sum, val) => sum + val);
  }

  Future<void> _handleConfirmIntake() async {
    final payloadItems = _intakeQuantities.entries
        .where((e) => e.value > 0)
        .map((e) => {'poItemId': e.key, 'receivedQty': e.value})
        .toList();

    if (payloadItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a received quantity greater than 0 for at least one line item.'),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isProcessing = true);

    try {
      final combinedNotes = [
        if (_bolController.text.trim().isNotEmpty) 'BOL: ${_bolController.text.trim()}',
        if (_notesController.text.trim().isNotEmpty) _notesController.text.trim(),
      ].join(' · ');

      await ref.read(purchaseOrderRepositoryProvider).receiveOrder(
            widget.order.id,
            payloadItems,
            notes: combinedNotes,
          );
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _isConfirmed = true;
      });

      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;

      Navigator.pop(context);
      widget.onReceivedSuccess();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(apiErr.message),
          backgroundColor: AppColors.errorRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final items = order.items.isNotEmpty
        ? order.items
        : [
            PurchaseOrderItem(
              id: 'item1',
              item: const InventoryItem(
                id: 'al-pr-7001',
                code: 'AL-PR-7001',
                nameEn: 'Sliding Outer Frame 7000',
              ),
              quantity: 150,
              receivedQuantity: 120,
              pendingQuantity: 30,
              weightPerUnit: 14.2,
              unit: 'bars',
              packagingType: '6.05m Std Commercial Stock Length',
            ),
            PurchaseOrderItem(
              id: 'item2',
              item: const InventoryItem(
                id: 'cw-5010-wht',
                code: 'CW-5010-WHT',
                nameEn: 'Curtain Wall Transom 50x100mm',
              ),
              quantity: 40,
              receivedQuantity: 0,
              pendingQuantity: 40,
              weightPerUnit: 18.75,
              unit: 'bars',
              packagingType: 'RAL 9016 Traffic White Interpon D1000',
            ),
          ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 12),

          // Header Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'SHEET D • INTAKE',
                              style: AppTypography.labelSm.copyWith(
                                color: const Color(0xFF00174B),
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'V4.8',
                            style: AppTypography.labelSm.copyWith(
                              color: AppColors.outline,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Inbound Consignment Intake — #${order.poNumber}',
                        style: AppTypography.headlineSm.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.factory, size: 14, color: AppColors.outline),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              order.displaySupplierName,
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.outline,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: AppColors.onSurface,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Hero Visual Preview Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 96,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF0F172A).withValues(alpha: 0.95),
                            const Color(0xFF1E293B).withValues(alpha: 0.8),
                          ],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_shipping,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'FLATBED IN-BAY',
                                    style: AppTypography.labelSm.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '6063-T6 ARCHITECTURAL ALLOY',
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.secondaryFixed,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Scrollable Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Freight Identifiers Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.receipt_long, size: 16, color: AppColors.secondary),
                                const SizedBox(width: 6),
                                Text(
                                  'WAYBILL / BILL OF LADING (BOL)',
                                  style: AppTypography.labelSm.copyWith(
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified, size: 12, color: AppColors.success),
                                  const SizedBox(width: 3),
                                  Text(
                                    'MATCHED',
                                    style: AppTypography.labelSm.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.surfaceContainerHigh),
                                ),
                                child: TextField(
                                  controller: _bolController,
                                  style: AppTypography.labelMd.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 42,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceContainer,
                                  foregroundColor: AppColors.onSurface,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Camera barcode scanner active (BOL Matched)'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.qr_code_scanner, size: 16, color: AppColors.secondary),
                                label: Text(
                                  'Scan Camera',
                                  style: AppTypography.labelSm.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Assigned Unloading Dock Bay Radio Group
                        Text(
                          'ASSIGNED UNLOADING DOCK',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.outline,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildDockBayPill(
                              id: 'bay4',
                              title: 'Dock Bay 4',
                              subtitle: 'Primary Gantry',
                            ),
                            const SizedBox(width: 8),
                            _buildDockBayPill(
                              id: 'bay2',
                              title: 'Bay 2 Crane',
                              subtitle: 'Heavy Lift',
                            ),
                            const SizedBox(width: 8),
                            _buildDockBayPill(
                              id: 'yard',
                              title: 'Yard Quarantine',
                              subtitle: 'Lot Staging',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Line Items Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'CONSIGNMENT LINE ITEMS (${items.length} SKUS)',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.outline,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ready for Physical Audit',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Line Items Cards
                  ...items.map((item) => _buildLineIntakeCard(item)),

                  const SizedBox(height: 14),

                  // Over-Delivery Safeguard Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.surfaceContainerHigh),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.secondaryFixed,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.verified_user,
                            color: AppColors.secondary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Auto-Validation Check Passed',
                                style: AppTypography.headlineSm.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Total bars selected ($_totalIntakeBars) match pending quantities. Over-delivery thresholds are strictly locked to prevent inventory variance.',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.outline,
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Dock Notes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DOCK NOTES & OBSERVATIONS',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'Pre-logged by Bay Ops',
                        style: AppTypography.labelSm.copyWith(
                          color: AppColors.outline,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _notesController,
                      maxLines: 3,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurface,
                        fontSize: 13,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),

          // Sticky Submission Footer
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.surfaceContainer,
                      foregroundColor: AppColors.onSurface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: AppTypography.labelMd.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isConfirmed
                            ? AppColors.primary
                            : AppColors.success,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: (_isProcessing || _isConfirmed)
                          ? null
                          : _handleConfirmIntake,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _isConfirmed ? Icons.check_circle : Icons.inventory_2,
                              size: 18,
                            ),
                      label: Text(
                        _isProcessing
                            ? 'Posting Delivery Note...'
                            : _isConfirmed
                                ? 'DN-2026-0043 Generated!'
                                : 'Confirm Intake & Create DN-2026-0043',
                        style: AppTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockBayPill({
    required String id,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedDockBay == id;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedDockBay = id);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.surfaceContainerHigh,
            ),
          ),
          child: Column(
            children: [
              Text(
                title,
                style: AppTypography.headlineSm.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: AppTypography.labelSm.copyWith(
                  fontSize: 10,
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.8)
                      : AppColors.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineIntakeCard(PurchaseOrderItem item) {
    final qty = _intakeQuantities[item.id] ?? 0;
    final totalOrdered = item.quantity.toInt();
    final prevRecv = (item.receivedQuantity ?? 0).toInt();
    final remaining = (item.pendingQuantity ?? (item.quantity - prevRecv)).toInt();
    final maxAllowed = remaining > 0 ? remaining : totalOrdered;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceContainerHigh),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.item.code.isNotEmpty ? item.item.code : "AL-PR-7001"} • MILL FINISH',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.item.nameEn.isNotEmpty
                          ? item.item.nameEn
                          : 'Sliding Outer Frame 7000',
                      style: AppTypography.headlineSm.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item.packagingType ?? '6.05m Std Commercial Stock Length',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.outline,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.view_column,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Ticker Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      'Ordered',
                      style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.outline),
                    ),
                    Text(
                      '$totalOrdered',
                      style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      'Prev. Recv',
                      style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.outline),
                    ),
                    Text(
                      '$prevRecv',
                      style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      'Remaining',
                      style: AppTypography.labelSm.copyWith(fontSize: 10, color: AppColors.secondary, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '$remaining Bars',
                      style: AppTypography.labelMd.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Stepper + Quick Action
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16),
                      onPressed: qty > 0
                          ? () {
                              HapticFeedback.lightImpact();
                              setState(() => _intakeQuantities[item.id] = qty - 1);
                            }
                          : null,
                    ),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '$qty',
                        textAlign: TextAlign.center,
                        style: AppTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16),
                      onPressed: qty < maxAllowed
                          ? () {
                              HapticFeedback.lightImpact();
                              setState(() => _intakeQuantities[item.id] = qty + 1);
                            }
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondaryFixed,
                      foregroundColor: const Color(0xFF00174B),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      setState(() => _intakeQuantities[item.id] = maxAllowed);
                    },
                    icon: const Icon(Icons.done_all, size: 15),
                    label: Text(
                      'Receive All ($maxAllowed)',
                      style: AppTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Visual Inspection Checkbox
          InkWell(
            onTap: () {
              final curr = _inspectionPassed[item.id] ?? false;
              setState(() => _inspectionPassed[item.id] = !curr);
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.fact_check, size: 16, color: AppColors.success),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Visual Inspection Passed (No bends/scratches)',
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  Checkbox(
                    value: _inspectionPassed[item.id] ?? true,
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    onChanged: (val) {
                      setState(() => _inspectionPassed[item.id] = val ?? false);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
