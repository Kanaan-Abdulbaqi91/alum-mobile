import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomerHeaderBar extends StatelessWidget {
  final VoidCallback onNewCustomerTap;

  const CustomerHeaderBar({
    super.key,
    required this.onNewCustomerTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Eyebrow and Headline
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'COMMERCIAL & CLIENTS',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: const Color(0xFF0051D5),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Customer Directory',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: const Color(0xFF1A1B20),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Primary Action: + New Customer Button
          Material(
            color: const Color(0xFF000000),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onNewCustomerTap,
              borderRadius: BorderRadius.circular(12),
              splashColor: Colors.white24,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add,
                      size: 18,
                      color: Color(0xFFFFFFFF),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'New Customer',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFFFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
