import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomerKpiStrip extends StatelessWidget {
  final int totalAccounts;
  final int activeOrders;
  final double exposure;
  final double facilityLimit;
  final String trend;

  const CustomerKpiStrip({
    super.key,
    this.totalAccounts = 34,
    this.activeOrders = 18,
    this.exposure = 840000.0,
    this.facilityLimit = 1400000.0,
    this.trend = '+2',
  });

  String _formatExposure(double amount) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      final k = (amount / 1000).round();
      return '\$${k}k';
    }
    return '\$${amount.round()}';
  }

  String _formatLimit(double amount) {
    if (amount >= 1000000) {
      return '/ ${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '/ ${(amount / 1000).round()}k';
    }
    return '/ ${amount.round()}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(4.0),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF), // surface-container-low
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Total Accounts Card
            Expanded(
              child: _buildMetricCard(
                label: 'TOTAL ACCTS',
                value: '$totalAccounts',
                indicator: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up,
                      size: 12,
                      color: Color(0xFF10B981),
                    ),
                    const SizedBox(width: 1),
                    Text(
                      trend,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Active Orders Card
            Expanded(
              child: _buildMetricCard(
                label: 'ACTIVE ORDERS',
                value: '$activeOrders',
                indicator: Text(
                  'Live',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0051D5),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 4),

            // Exposure Card
            Expanded(
              child: _buildMetricCard(
                label: 'EXPOSURE',
                value: _formatExposure(exposure),
                indicator: Text(
                  _formatLimit(facilityLimit),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF45464D),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required Widget indicator,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF), // surface-container-lowest
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF45464D),
              letterSpacing: 0.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: const Color(0xFF1A1B20),
                  ),
                ),
                const SizedBox(width: 4),
                indicator,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
