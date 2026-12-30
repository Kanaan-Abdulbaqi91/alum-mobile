import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum ConfirmationSeverity {
  standard,
  warning,
  danger,
  success,
}

class GlobalConfirmationResult {
  final bool confirmed;
  final String? input;

  const GlobalConfirmationResult({
    required this.confirmed,
    this.input,
  });
}

Future<GlobalConfirmationResult?> showGlobalConfirmationBottomSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? auditTag,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  ConfirmationSeverity severity = ConfirmationSeverity.standard,
  IconData? icon,
  bool requireInput = false,
  String? inputLabel,
  String? inputHint,
  String? initialInputValue,
  Future<void> Function(String? input)? onConfirmAsync,
}) {
  return showModalBottomSheet<GlobalConfirmationResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => GlobalConfirmationBottomSheet(
      title: title,
      message: message,
      auditTag: auditTag,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      severity: severity,
      icon: icon,
      requireInput: requireInput,
      inputLabel: inputLabel,
      inputHint: inputHint,
      initialInputValue: initialInputValue,
      onConfirmAsync: onConfirmAsync,
    ),
  );
}

class GlobalConfirmationBottomSheet extends StatefulWidget {
  final String title;
  final String message;
  final String? auditTag;
  final String confirmLabel;
  final String cancelLabel;
  final ConfirmationSeverity severity;
  final IconData? icon;
  final bool requireInput;
  final String? inputLabel;
  final String? inputHint;
  final String? initialInputValue;
  final Future<void> Function(String? input)? onConfirmAsync;

  const GlobalConfirmationBottomSheet({
    super.key,
    required this.title,
    required this.message,
    this.auditTag,
    this.confirmLabel = 'Confirm',
    this.cancelLabel = 'Cancel',
    this.severity = ConfirmationSeverity.standard,
    this.icon,
    this.requireInput = false,
    this.inputLabel,
    this.inputHint,
    this.initialInputValue,
    this.onConfirmAsync,
  });

  @override
  State<GlobalConfirmationBottomSheet> createState() =>
      _GlobalConfirmationBottomSheetState();
}

class _GlobalConfirmationBottomSheetState
    extends State<GlobalConfirmationBottomSheet> {
  late final TextEditingController _inputController;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _inputController =
        TextEditingController(text: widget.initialInputValue ?? '');
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  IconData get _effectiveIcon {
    if (widget.icon != null) return widget.icon!;
    switch (widget.severity) {
      case ConfirmationSeverity.danger:
        return Icons.report_problem_outlined;
      case ConfirmationSeverity.warning:
        return Icons.gavel_outlined;
      case ConfirmationSeverity.success:
        return Icons.task_alt_outlined;
      case ConfirmationSeverity.standard:
        return Icons.help_outline;
    }
  }

  Color get _iconBgColor {
    switch (widget.severity) {
      case ConfirmationSeverity.danger:
        return AppColors.statusCancelledContainer;
      case ConfirmationSeverity.warning:
        return AppColors.statusReviewContainer;
      case ConfirmationSeverity.success:
        return AppColors.statusCompletedContainer;
      case ConfirmationSeverity.standard:
        return AppColors.recessedContainerLow;
    }
  }

  Color get _iconBorderColor {
    switch (widget.severity) {
      case ConfirmationSeverity.danger:
        return AppColors.statusCancelledHairline;
      case ConfirmationSeverity.warning:
        return AppColors.statusReviewHairline;
      case ConfirmationSeverity.success:
        return AppColors.statusCompletedHairline;
      case ConfirmationSeverity.standard:
        return AppColors.borderNeutral;
    }
  }

  Color get _iconColor {
    switch (widget.severity) {
      case ConfirmationSeverity.danger:
        return AppColors.statusCancelledLabel;
      case ConfirmationSeverity.warning:
        return AppColors.statusReviewLabel;
      case ConfirmationSeverity.success:
        return AppColors.statusCompletedLabel;
      case ConfirmationSeverity.standard:
        return AppColors.brandCobalt;
    }
  }

  Color get _confirmBtnColor {
    switch (widget.severity) {
      case ConfirmationSeverity.danger:
        return const Color(0xFFDC2626);
      case ConfirmationSeverity.warning:
        return const Color(0xFFD97706);
      case ConfirmationSeverity.success:
        return const Color(0xFF059669);
      case ConfirmationSeverity.standard:
        return AppColors.actionPrimary;
    }
  }

  Future<void> _handleConfirm() async {
    if (widget.requireInput) {
      if (!_formKey.currentState!.validate()) return;
    }

    final inputValue = _inputController.text.trim();

    if (widget.onConfirmAsync != null) {
      setState(() => _isLoading = true);
      try {
        await widget.onConfirmAsync!(inputValue.isNotEmpty ? inputValue : null);
        if (mounted) {
          Navigator.of(context).pop(GlobalConfirmationResult(
            confirmed: true,
            input: inputValue.isNotEmpty ? inputValue : null,
          ));
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Operation failed: $e'),
              backgroundColor: AppColors.statusCancelledLabel,
            ),
          );
        }
      }
    } else {
      Navigator.of(context).pop(GlobalConfirmationResult(
        confirmed: true,
        input: inputValue.isNotEmpty ? inputValue : null,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 24,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderFocused,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),

              // Header Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.title,
                              style: AppTypography.headlineSm,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (widget.auditTag != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.recessedContainerLow,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.borderNeutral),
                              ),
                              child: Text(
                                widget.auditTag!,
                                style: AppTypography.labelSm.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      color: AppColors.textTertiary,
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: AppColors.borderNeutral),

              // Content Body
              Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon Block
                      Container(
                        width: 48,
                        height: 48,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: _iconBgColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _iconBorderColor),
                        ),
                        child: Icon(
                          _effectiveIcon,
                          color: _iconColor,
                          size: 26,
                        ),
                      ),

                      // Description
                      Text(
                        widget.message,
                        style: AppTypography.bodyMd.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),

                      // Text Field if input is requested
                      if (widget.requireInput || widget.inputLabel != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          widget.inputLabel ?? 'Reason / Remarks',
                          style: AppTypography.labelMd.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _inputController,
                          maxLines: 3,
                          autofocus: widget.requireInput,
                          validator: widget.requireInput
                              ? (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please enter a valid reason to proceed';
                                  }
                                  return null;
                                }
                              : null,
                          decoration: InputDecoration(
                            hintText: widget.inputHint ??
                                'Enter justification or notes...',
                            hintStyle: AppTypography.bodyMd.copyWith(
                              color: AppColors.textTertiary,
                            ),
                            filled: true,
                            fillColor: AppColors.recessedContainerLow,
                            contentPadding: const EdgeInsets.all(12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.borderNeutral,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.borderNeutral,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.brandCobalt,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // Audit Log Banner
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.recessedContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderNeutral),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              size: 16,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Audit log entry will be automatically generated upon confirmation.',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1, color: AppColors.borderNeutral),

              // Sticky Action Buttons
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _confirmBtnColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _isLoading ? null : _handleConfirm,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(_effectiveIcon, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.confirmLabel,
                                    style: AppTypography.headlineSm.copyWith(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                          side: const BorderSide(color: AppColors.borderNeutral),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(
                          widget.cancelLabel,
                          style: AppTypography.bodyMd.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
