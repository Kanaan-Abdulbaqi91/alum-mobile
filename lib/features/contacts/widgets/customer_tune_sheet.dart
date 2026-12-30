import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../customer_provider.dart';

class CustomerTuneSheet extends StatelessWidget {
  const CustomerTuneSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CustomerTuneSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locations = [
      'All Locations',
      'Riyadh HQ',
      'Dammam Yard',
      'Al Quoz Ind.',
      'Second Ind. City',
      'Jeddah Industrial 1',
      'Khobar Coastal',
    ];

    return Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(customerProvider);
        final selectedLocation = state.selectedLocation;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFFFF),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E2E9),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter By Territory / Facility',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1B20),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(customerProvider.notifier).setLocationFilter(null);
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      'Clear',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF0051D5),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: locations.map((loc) {
                  final isAll = loc == 'All Locations';
                  final isSelected = isAll
                      ? (selectedLocation == null || selectedLocation.isEmpty)
                      : selectedLocation == loc;

                  return ChoiceChip(
                    label: Text(loc),
                    selected: isSelected,
                    onSelected: (selected) {
                      ref
                          .read(customerProvider.notifier)
                          .setLocationFilter(isAll ? null : loc);
                      Navigator.of(context).pop();
                    },
                    selectedColor: const Color(0xFF000000),
                    backgroundColor: const Color(0xFFEFF4FF),
                    labelStyle: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? const Color(0xFFFFFFFF)
                          : const Color(0xFF1A1B20),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF000000)
                            : const Color(0xFFD3E4FE),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
