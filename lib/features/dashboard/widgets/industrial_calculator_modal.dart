import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/theme/app_colors.dart';
import '../theme/dashboard_style.dart';

class IndustrialCalculatorModal extends StatefulWidget {
  final double initialWeight;
  final double initialDensity;

  const IndustrialCalculatorModal({
    super.key,
    required this.initialWeight,
    required this.initialDensity,
  });

  static Future<void> show(BuildContext context, {double weight = 125.0, double density = 2.70}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => IndustrialCalculatorModal(initialWeight: weight, initialDensity: density),
    );
  }

  @override
  State<IndustrialCalculatorModal> createState() => _IndustrialCalculatorModalState();
}

class _IndustrialCalculatorModalState extends State<IndustrialCalculatorModal> {
  late double _weight;
  late double _density;
  double _profileWeightPerMeter = 1.65; // kg/m
  double _buttScrapPercent = 12.0; // %
  final double _kerfMm = 3.5; // mm per saw cut

  @override
  void initState() {
    super.initState();
    _weight = widget.initialWeight;
    _density = widget.initialDensity;
  }

  double get _effectiveBilletWeight => _weight * (1 - (_buttScrapPercent / 100));
  double get _totalRunMeters => _effectiveBilletWeight / _profileWeightPerMeter;
  int get _piecesAt6Meters => (_totalRunMeters / 6.0).floor();
  double get _kerfLossMeters => (_piecesAt6Meters * _kerfMm) / 1000.0;
  double get _scrapWeightKg => _weight * (_buttScrapPercent / 100);

  @override
  Widget build(BuildContext context) {
    final numFormat = NumberFormat('#,##0.0');

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.canvasLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.slate300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Industrial Extrusion Cut & Run Calculator', style: DashboardStyle.titleMedium()),
                    Text('Billet yield, saw kerf (${_kerfLossMeters.toStringAsFixed(2)}m) & density (${_density.toStringAsFixed(2)} g/cm³)', style: DashboardStyle.bodySmall(color: AppColors.slate500)),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: DashboardStyle.cardOutline, height: 1),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Primary KPI Output
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: DashboardStyle.cardDecoration(
                      background: AppColors.surfaceContainerLowest,
                      borderColor: AppColors.anodizedCyan.withValues(alpha: 0.5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('NET PROFILE RUN', style: DashboardStyle.monoBadge(color: AppColors.slate500, fontSize: 10)),
                                const SizedBox(height: 2),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '${numFormat.format(_totalRunMeters)} m',
                                    style: DashboardStyle.monoKpiValue(color: AppColors.stitchSecondary),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('6.0M BARS YIELD', style: DashboardStyle.monoBadge(color: AppColors.slate500, fontSize: 10)),
                                const SizedBox(height: 2),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    '$_piecesAt6Meters pcs',
                                    style: DashboardStyle.monoMetric(color: AppColors.coldQuenchEmerald, fontSize: 20),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Butt & Saw Scrap Weight:', style: DashboardStyle.bodySmall(color: AppColors.slate600)),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '${_scrapWeightKg.toStringAsFixed(1)} kg (${_buttScrapPercent.toStringAsFixed(0)}%)',
                                style: DashboardStyle.monoLabel(color: AppColors.forgeAmber, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Parameter Sliders
                  Text('CALCULATION PARAMETERS', style: DashboardStyle.monoBadge(color: AppColors.slate500, fontSize: 11)),
                  const SizedBox(height: 12),

                  // 1. Billet Weight
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Billet Weight:', style: DashboardStyle.bodyMedium()),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text('${_weight.toStringAsFixed(0)} kg', style: DashboardStyle.monoMetric(fontSize: 14)),
                      ),
                    ],
                  ),
                  Slider(
                    value: _weight,
                    min: 50,
                    max: 500,
                    divisions: 45,
                    activeColor: AppColors.stitchSecondary,
                    onChanged: (v) => setState(() => _weight = v),
                  ),

                  // 2. Profile Weight per Meter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Profile Weight / Meter (kg/m):', style: DashboardStyle.bodyMedium()),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text('${_profileWeightPerMeter.toStringAsFixed(2)} kg/m', style: DashboardStyle.monoMetric(fontSize: 14)),
                      ),
                    ],
                  ),
                  Slider(
                    value: _profileWeightPerMeter,
                    min: 0.5,
                    max: 6.0,
                    divisions: 55,
                    activeColor: AppColors.stitchSecondary,
                    onChanged: (v) => setState(() => _profileWeightPerMeter = v),
                  ),

                  // 3. Butt Scrap Allowance
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Butt & Tolerance Allowance:', style: DashboardStyle.bodyMedium()),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text('${_buttScrapPercent.toStringAsFixed(0)}%', style: DashboardStyle.monoMetric(fontSize: 14)),
                      ),
                    ],
                  ),
                  Slider(
                    value: _buttScrapPercent,
                    min: 5,
                    max: 25,
                    divisions: 20,
                    activeColor: AppColors.forgeAmber,
                    onChanged: (v) => setState(() => _buttScrapPercent = v),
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
