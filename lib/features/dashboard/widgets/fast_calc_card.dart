import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class FastCalcCard extends StatefulWidget {
  final double weight;
  final double density;
  final double estimatedRunMm;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<double> onDensityChanged;
  final VoidCallback onOpenFullCalculator;

  const FastCalcCard({
    super.key,
    required this.weight,
    required this.density,
    required this.estimatedRunMm,
    required this.onWeightChanged,
    required this.onDensityChanged,
    required this.onOpenFullCalculator,
  });

  @override
  State<FastCalcCard> createState() => _FastCalcCardState();
}

class _FastCalcCardState extends State<FastCalcCard> {
  late TextEditingController _weightController;
  late TextEditingController _densityController;

  final List<Map<String, dynamic>> _alloys = [
    {'name': '6063', 'density': 2.70, 'desc': 'Architectural'},
    {'name': '6061', 'density': 2.70, 'desc': 'Structural'},
    {'name': '7075', 'density': 2.81, 'desc': 'Aerospace'},
    {'name': '2024', 'density': 2.78, 'desc': 'High Strength'},
  ];

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController(text: widget.weight.toStringAsFixed(0));
    _densityController = TextEditingController(text: widget.density.toStringAsFixed(2));
  }

  @override
  void didUpdateWidget(covariant FastCalcCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weight != widget.weight &&
        double.tryParse(_weightController.text) != widget.weight) {
      _weightController.text = widget.weight.toStringAsFixed(0);
    }
    if (oldWidget.density != widget.density &&
        double.tryParse(_densityController.text) != widget.density) {
      _densityController.text = widget.density.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _densityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final numFormat = NumberFormat('#,##0.0');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: DashboardStyle.cardDecoration(
          background: AppColors.surfaceContainerLowest,
          radius: 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: Calculator Icon + Formula Badge
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calculate_outlined,
                    color: AppColors.stitchSecondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FastCalc · Aluminum Run Estimator',
                        style: DashboardStyle.titleSmall(color: AppColors.slate900),
                      ),
                      Text(
                        'Quick extrusion length estimation formula',
                        style: DashboardStyle.labelCaption(color: AppColors.slate500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: DashboardStyle.cardOutline),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'L = W/(ρ·0.0285)',
                      style: DashboardStyle.monoBadge(color: AppColors.slate700, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Two Input Fields: Weight & Density
            Row(
              children: [
                // Input 1: Billet Weight (kg)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Billet Weight (kg)',
                        style: DashboardStyle.labelCaption(color: AppColors.slate700),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 42,
                        decoration: DashboardStyle.microControlDecoration(
                          background: AppColors.surfaceContainerLow,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 16),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 32),
                              onPressed: () {
                                final current = double.tryParse(_weightController.text) ?? widget.weight;
                                final next = (current - 10).clamp(10.0, 1000.0);
                                _weightController.text = next.toStringAsFixed(0);
                                widget.onWeightChanged(next);
                              },
                            ),
                            Expanded(
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: TextField(
                                  controller: _weightController,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  textAlign: TextAlign.center,
                                  style: DashboardStyle.monoMetric(fontSize: 14),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    isDense: true,
                                  ),
                                  onChanged: (val) {
                                    final parsed = double.tryParse(val);
                                    if (parsed != null && parsed > 0) {
                                      widget.onWeightChanged(parsed);
                                    }
                                  },
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 16),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 32),
                              onPressed: () {
                                final current = double.tryParse(_weightController.text) ?? widget.weight;
                                final next = (current + 10).clamp(10.0, 1000.0);
                                _weightController.text = next.toStringAsFixed(0);
                                widget.onWeightChanged(next);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Input 2: Alloy Density (g/cm³)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alloy Density (g/cm³)',
                        style: DashboardStyle.labelCaption(color: AppColors.slate700),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 42,
                        decoration: DashboardStyle.microControlDecoration(
                          background: AppColors.surfaceContainerLow,
                        ),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextField(
                            controller: _densityController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textAlign: TextAlign.center,
                            style: DashboardStyle.monoMetric(fontSize: 14),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                              isDense: true,
                              suffixText: 'g/cm³',
                              suffixStyle: TextStyle(fontSize: 10, color: AppColors.slate500),
                            ),
                            onChanged: (val) {
                              final parsed = double.tryParse(val);
                              if (parsed != null && parsed > 0) {
                                widget.onDensityChanged(parsed);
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
            const SizedBox(height: 10),

            // Quick Alloy Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _alloys.map((alloy) {
                  final density = (alloy['density'] as num).toDouble();
                  final isSelected = (widget.density - density).abs() < 0.01;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: GestureDetector(
                      onTap: () {
                        _densityController.text = density.toStringAsFixed(2);
                        widget.onDensityChanged(density);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.stitchSecondary : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected ? AppColors.stitchSecondary : DashboardStyle.cardOutline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              alloy['name'] as String,
                              style: DashboardStyle.monoBadge(
                                color: isSelected ? AppColors.white : AppColors.slate800,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '(${density.toStringAsFixed(2)})',
                              style: TextStyle(
                                fontSize: 9,
                                color: isSelected ? AppColors.white.withValues(alpha: 0.8) : AppColors.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Reactive Output Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.anodizedCyan.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ESTIMATED PROFILE RUN',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DashboardStyle.monoBadge(color: AppColors.slate500, fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${numFormat.format(widget.estimatedRunMm)} mm',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DashboardStyle.monoKpiValue(color: AppColors.stitchSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'LINEAR METERS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DashboardStyle.monoBadge(color: AppColors.slate500, fontSize: 10),
                        ),
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${(widget.estimatedRunMm / 1000).toStringAsFixed(2)} m',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DashboardStyle.monoMetric(color: AppColors.slate800, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Link to Full Industrial Calculator
            InkWell(
              onTap: widget.onOpenFullCalculator,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'Open Full Industrial Calculator',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.stitchSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.stitchSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
