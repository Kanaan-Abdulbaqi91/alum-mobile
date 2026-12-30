import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomerFilterChips extends StatelessWidget {
  final String activeFilter; // 'all', 'active', 'credit_hold', 'vip'
  final Map<String, int> counts;
  final ValueChanged<String> onFilterSelected;

  const CustomerFilterChips({
    super.key,
    required this.activeFilter,
    required this.counts,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    final chips = [
      {'key': 'all', 'label': 'ALL', 'count': counts['all'] ?? 34},
      {'key': 'active', 'label': 'ACTIVE', 'count': counts['active'] ?? 28},
      {'key': 'credit_hold', 'label': 'CREDIT HOLD', 'count': counts['credit_hold'] ?? 3},
      {'key': 'vip', 'label': 'VIP PARTNERS', 'count': counts['vip'] ?? 12},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: chips.map((chip) {
          final key = chip['key'] as String;
          final label = chip['label'] as String;
          final count = chip['count'] as int;
          final isSelected = activeFilter == key;
          final isCreditHold = key == 'credit_hold';

          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Material(
              color: isSelected
                  ? const Color(0xFF000000)
                  : const Color(0xFFE5EEFF), // surface-container
              borderRadius: BorderRadius.circular(9999),
              child: InkWell(
                onTap: () => onFilterSelected(key),
                borderRadius: BorderRadius.circular(9999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          letterSpacing: 0.5,
                          color: isSelected
                              ? const Color(0xFFFFFFFF)
                              : const Color(0xFF45464D),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.2)
                              : isCreditHold
                                  ? const Color(0xFFFFDAD6) // error-container
                                  : const Color(0xFFDCE6FB), // subtle surface-variant
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '$count',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? const Color(0xFFFFFFFF)
                                : isCreditHold
                                    ? const Color(0xFF93000A) // on-error-container
                                    : const Color(0xFF1A1B20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
