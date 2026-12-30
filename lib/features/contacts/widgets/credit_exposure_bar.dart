import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class CreditExposureBar extends StatelessWidget {
  final double creditExposure;
  final double creditLimit;
  final bool isCreditHold;

  const CreditExposureBar({
    super.key,
    required this.creditExposure,
    required this.creditLimit,
    this.isCreditHold = false,
  });

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return '\$${formatter.format(amount.round())}';
  }

  @override
  Widget build(BuildContext context) {
    final double ratio = creditLimit > 0 ? (creditExposure / creditLimit) : 0.0;
    final double percent = (ratio * 100).clamp(0.0, 100.0);
    final bool isHighRisk = isCreditHold || ratio >= 0.90;

    final String statusText = isCreditHold || ratio >= 1.0
        ? '100% Capped'
        : '${percent.toStringAsFixed(1)}% Utilized';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF), // surface-container-low
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header line
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Credit Limit & Exposure',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF45464D),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isHighRisk
                      ? const Color(0xFFBA1A1A)
                      : const Color(0xFF1A1B20),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Linear Progress Track
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFD3E4FE), // surface-container-highest
              borderRadius: BorderRadius.circular(9999),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (isHighRisk && (isCreditHold || ratio >= 1.0))
                  ? 1.0
                  : (ratio.clamp(0.0, 1.0)),
              child: Container(
                decoration: BoxDecoration(
                  color: isHighRisk
                      ? const Color(0xFFBA1A1A) // error critical red
                      : const Color(0xFF0051D5), // secondary cobalt blue
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),

          const SizedBox(height: 6),

          // Balances line
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _formatCurrency(creditExposure),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isHighRisk
                        ? const Color(0xFFBA1A1A)
                        : const Color(0xFF1A1B20),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Limit: ${_formatCurrency(creditLimit)}',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF76777D),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
