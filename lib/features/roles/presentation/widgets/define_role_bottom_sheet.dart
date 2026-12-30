import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../models/security_role.dart';

class DefineRoleBottomSheet extends StatefulWidget {
  final Future<void> Function({
    required String name,
    required RoleDepartment department,
    required SecurityClassification classification,
    required bool readTelemetry,
    required bool writeLogs,
    required bool lineOverride,
    required bool administer,
  }) onDeploy;

  const DefineRoleBottomSheet({
    super.key,
    required this.onDeploy,
  });

  static Future<void> show(
    BuildContext context, {
    required Future<void> Function({
      required String name,
      required RoleDepartment department,
      required SecurityClassification classification,
      required bool readTelemetry,
      required bool writeLogs,
      required bool lineOverride,
      required bool administer,
    }) onDeploy,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (_) => DefineRoleBottomSheet(onDeploy: onDeploy),
    );
  }

  @override
  State<DefineRoleBottomSheet> createState() => _DefineRoleBottomSheetState();
}

class _DefineRoleBottomSheetState extends State<DefineRoleBottomSheet> {
  final TextEditingController _nameController = TextEditingController();
  RoleDepartment _selectedDepartment = RoleDepartment.operations;
  SecurityClassification _selectedClassification = SecurityClassification.high;

  bool _readTelemetry = true;
  bool _writeLogs = true;
  bool _lineOverride = false;
  bool _administer = false;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleDeploy() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    await widget.onDeploy(
      name: name,
      department: _selectedDepartment,
      classification: _selectedClassification,
      readTelemetry: _readTelemetry,
      writeLogs: _writeLogs,
      lineOverride: _lineOverride,
      administer: _administer,
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest, // #FFFFFF
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: bottomInset + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Center handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),

            // Header Row: Category, Title & Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SECURITY PROVISIONING',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.05,
                          color: AppColors.electricCobalt,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Define New Role',
                        style: AppTypography.headlineMd.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDEDF4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Field 1: Role Name
            Text(
              'ROLE NAME',
              style: AppTypography.labelSm.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
              decoration: InputDecoration(
                hintText: 'e.g. Anodizing Plant Technician',
                hintStyle: AppTypography.bodyMd.copyWith(
                  color: AppColors.outline,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: const Color(0xFFF3F3FA),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.electricCobalt, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Field 2: Department / Module Dropdown
            Text(
              'DEPARTMENT / MODULE',
              style: AppTypography.labelSm.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RoleDepartment>(
                  value: _selectedDepartment,
                  isExpanded: true,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                  items: RoleDepartment.values.map((dept) {
                    return DropdownMenuItem<RoleDepartment>(
                      value: dept,
                      child: Text(dept.title),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedDepartment = val;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Field 3: Security Classification (3-segment buttons)
            Text(
              'SECURITY CLASSIFICATION',
              style: AppTypography.labelSm.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: SecurityClassification.values.map((c) {
                final isSelected = _selectedClassification == c;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedClassification = c;
                        });
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.electricCobalt : const Color(0xFFEDEDF4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          c.label,
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Field 4: Initial Module Rights (2x2 checkboxes)
            Text(
              'INITIAL MODULE RIGHTS',
              style: AppTypography.labelSm.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildCheckboxTile(
                        label: 'Read Telemetry',
                        value: _readTelemetry,
                        onChanged: (v) => setState(() => _readTelemetry = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCheckboxTile(
                        label: 'Write Logs',
                        value: _writeLogs,
                        onChanged: (v) => setState(() => _writeLogs = v ?? false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildCheckboxTile(
                        label: 'Line Override',
                        value: _lineOverride,
                        onChanged: (v) => setState(() => _lineOverride = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildCheckboxTile(
                        label: 'Administer',
                        value: _administer,
                        onChanged: (v) => setState(() => _administer = v ?? false),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Modal Action Buttons (Footer Row)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEDF4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTypography.labelMd.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: _isSubmitting ? null : _handleDeploy,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.stitchPrimaryBlack,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        _isSubmitting ? 'Enforcing...' : 'Deploy Policy',
                        style: AppTypography.labelMd.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3FA),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.electricCobalt,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: AppTypography.bodySm.copyWith(
                  fontSize: 12,
                  color: AppColors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
