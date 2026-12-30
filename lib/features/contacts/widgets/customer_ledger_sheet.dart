import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../data/models/customer.dart';

class CustomerLedgerSheet extends StatelessWidget {
  final Customer customer;

  const CustomerLedgerSheet({
    super.key,
    required this.customer,
  });

  static Future<void> show(BuildContext context, Customer customer) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CustomerLedgerSheet(customer: customer),
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0', 'en_US');
    return '\$${formatter.format(amount.round())}';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = [
      {
        'id': 'INV-2024-8842',
        'type': 'Sales Invoice',
        'desc': '6063 Mill Finish Billets (Batch 04)',
        'date': 'Oct 24, 2024',
        'amount': customer.creditExposure * 0.6,
        'status': 'Pending',
        'isCredit': false,
      },
      {
        'id': 'PMT-2024-4109',
        'type': 'Wire Transfer',
        'desc': 'Riyadh Bank Settlement #88192',
        'date': 'Oct 18, 2024',
        'amount': 45000.0,
        'status': 'Cleared',
        'isCredit': true,
      },
      {
        'id': 'INV-2024-8711',
        'type': 'Sales Invoice',
        'desc': 'Curtain Wall Die Extrusions',
        'date': 'Oct 02, 2024',
        'amount': customer.creditExposure * 0.4,
        'status': 'Overdue',
        'isCredit': false,
      },
    ];

    return Container(
      padding: const EdgeInsets.only(
        top: 16,
        left: 20,
        right: 20,
        bottom: 32,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFFFF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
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

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COMMERCIAL LEDGER · PLANT 04',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: const Color(0xFF0051D5),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Customer Statement',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1A1B20),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF76777D)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Account Strip
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF4FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5EEFF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.receipt_long,
                      size: 20,
                      color: Color(0xFF0051D5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.companyName,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A1B20),
                          ),
                        ),
                        Text(
                          '${customer.displayAccountNumber} • Terms: ${customer.paymentTerms}',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 11,
                            color: const Color(0xFF45464D),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total Balance',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: const Color(0xFF76777D),
                        ),
                      ),
                      Text(
                        _formatCurrency(customer.creditExposure),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: customer.isCreditHold
                              ? const Color(0xFFBA1A1A)
                              : const Color(0xFF1A1B20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'RECENT INVOICES & DISPATCH BILLS',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: const Color(0xFF45464D),
              ),
            ),

            const SizedBox(height: 8),

            // Transaction items
            ...transactions.map((tx) {
              final isCredit = tx['isCredit'] as bool;
              final amount = tx['amount'] as double;
              final status = tx['status'] as String;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E2E9)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isCredit
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFEFF4FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        isCredit ? Icons.arrow_downward : Icons.description,
                        size: 16,
                        color: isCredit
                            ? const Color(0xFF10B981)
                            : const Color(0xFF0051D5),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                tx['id'] as String,
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1B20),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: status == 'Cleared'
                                      ? const Color(0xFFECFDF5)
                                      : status == 'Overdue'
                                          ? const Color(0xFFFFDAD6)
                                          : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  status,
                                  style: GoogleFonts.inter(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: status == 'Cleared'
                                        ? const Color(0xFF065F46)
                                        : status == 'Overdue'
                                            ? const Color(0xFF93000A)
                                            : const Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tx['desc'] as String,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF45464D),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${isCredit ? "-" : "+"}${_formatCurrency(amount)}',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isCredit
                            ? const Color(0xFF10B981)
                            : const Color(0xFF1A1B20),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Downloading commercial ledger PDF...')),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf, size: 16),
                    label: Text(
                      'Export PDF',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: Color(0xFFE2E2E9)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF000000),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Done',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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
}
