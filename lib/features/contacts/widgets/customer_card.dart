import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/customer.dart';
import 'credit_exposure_bar.dart';
import 'credit_override_sheet.dart';
import 'customer_ledger_sheet.dart';

class CustomerCard extends StatelessWidget {
  final Customer customer;
  final VoidCallback? onTap;

  const CustomerCard({
    super.key,
    required this.customer,
    this.onTap,
  });

  IconData _getEnterpriseIcon(String type) {
    switch (type.toLowerCase()) {
      case 'factory':
        return Icons.factory;
      case 'manufacturing':
      case 'workshop':
        return Icons.precision_manufacturing;
      case 'domain':
      case 'developer':
        return Icons.domain;
      case 'corporate':
      default:
        return Icons.corporate_fare;
    }
  }

  Future<void> _makePhoneCall(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Cannot initiate call to $phone')),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Calling $phone')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isHold = customer.isCreditHold;
    final bool isVip = customer.isVip;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF), // surface-container-lowest
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0x33CFC4C5), // outline-variant with subtle opacity
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap ??
              () => context.go('/customers/form?id=${customer.id}'),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Enterprise Type Avatar
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5EEFF), // surface-container
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Icon(
                          _getEnterpriseIcon(customer.enterpriseType),
                          size: 24,
                          color: const Color(0xFF0051D5), // secondary cobalt
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Client Title, Tier Tag, Account Number & Location
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                customer.companyName,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1A1B20),
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (customer.tier != null && customer.tier!.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE5EEFF),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    customer.tier!,
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1A1B20),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                flex: 3,
                                child: Text(
                                  customer.displayAccountNumber,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF76777D),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text('•', style: TextStyle(color: Color(0xFF76777D), fontSize: 10)),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.location_on,
                                size: 12,
                                color: Color(0xFF45464D),
                              ),
                              const SizedBox(width: 2),
                              Flexible(
                                flex: 4,
                                child: Text(
                                  customer.location,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF45464D),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Status Pill Badge (Right-aligned)
                    if (isHold)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDAD6), // error-container
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.gavel,
                              size: 13,
                              color: Color(0xFF93000A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Credit Hold',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF93000A),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5EEFF), // surface-container
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isVip ? 'Good Standing' : 'Active',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // 2. Credit Limit & Exposure Well
                CreditExposureBar(
                  creditExposure: customer.creditExposure,
                  creditLimit: customer.creditLimit,
                  isCreditHold: isHold,
                ),

                const SizedBox(height: 10),

                // 3. Contact & Production Spec Strip
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Representative and Dialing Link or Terms Tag
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.engineering,
                                size: 16,
                                color: Color(0xFF76777D),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  customer.contactName.isNotEmpty
                                      ? customer.contactName
                                      : customer.fullName,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF1A1B20),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (customer.phoneNumber.isNotEmpty && isHold)
                          GestureDetector(
                            onTap: () => _makePhoneCall(context, customer.phoneNumber),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.call,
                                  size: 13,
                                  color: Color(0xFF0051D5),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  customer.phoneNumber,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF0051D5),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (customer.contactRole.isNotEmpty)
                          Text(
                            customer.contactRole,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF76777D),
                            ),
                          )
                        else if (customer.paymentTerms.isNotEmpty)
                          Text(
                            customer.paymentTerms,
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF76777D),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // Active Orders Production Summary
                    Row(
                      children: [
                        const Icon(
                          Icons.pending_actions,
                          size: 16,
                          color: Color(0xFF76777D),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Active Orders: ',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF45464D),
                          ),
                        ),
                        Text(
                          '${customer.activeOrdersCount} ',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1B20),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            customer.activeOrdersSummary.isNotEmpty
                                ? customer.activeOrdersSummary.startsWith('(')
                                    ? customer.activeOrdersSummary
                                    : '(${customer.activeOrdersSummary})'
                                : '(Extruded Profiles)',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF45464D),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 4. Action Button Footer
                if (isHold) ...[
                  // 3-Column Grid for Credit Hold
                  Row(
                    children: [
                      // Review Credit (Urgent red container)
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.priority_high,
                          label: 'Review Credit',
                          bgColor: const Color(0xFFFFDAD6),
                          textColor: const Color(0xFF93000A),
                          onPressed: () => CreditOverrideSheet.show(context, customer),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Call Rep
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.call,
                          label: 'Call Rep',
                          bgColor: const Color(0xFFE5EEFF),
                          textColor: const Color(0xFF1A1B20),
                          onPressed: () {
                            if (customer.phoneNumber.isNotEmpty) {
                              _makePhoneCall(context, customer.phoneNumber);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('No telephone assigned.')),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Orders (X)
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.visibility,
                          label: 'Orders (${customer.activeOrdersCount})',
                          bgColor: const Color(0xFFE5EEFF),
                          textColor: const Color(0xFF1A1B20),
                          onPressed: () => context.go('/orders'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // 2-Column Grid for Active / Healthy
                  Row(
                    children: [
                      // View Ledger
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.receipt_long,
                          label: 'View Ledger',
                          bgColor: const Color(0xFFE5EEFF),
                          textColor: const Color(0xFF1A1B20),
                          onPressed: () => CustomerLedgerSheet.show(context, customer),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Active Orders (CTA)
                      Expanded(
                        child: _buildActionButton(
                          icon: Icons.assignment,
                          label: 'Active Orders (${customer.activeOrdersCount})',
                          bgColor: isVip ? const Color(0xFF000000) : const Color(0xFFE5EEFF),
                          textColor: isVip ? const Color(0xFFFFFFFF) : const Color(0xFF1A1B20),
                          onPressed: () => context.go('/orders'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: textColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
