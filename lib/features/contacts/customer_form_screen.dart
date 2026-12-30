import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/providers/format_settings_provider.dart';
import '../../core/widgets/country_code_picker.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import '../../data/models/customer.dart';
import '../../data/models/customer_meta.dart';
import 'customer_provider.dart';

/// Aliases for New Customer Screen per Stitch Design System
class NewCustomerScreen extends StatelessWidget {
  final String? customerId;

  const NewCustomerScreen({super.key, this.customerId});

  @override
  Widget build(BuildContext context) {
    return CustomerFormScreen(customerId: customerId);
  }
}

class AddCustomerScreen extends StatelessWidget {
  final String? customerId;

  const AddCustomerScreen({super.key, this.customerId});

  @override
  Widget build(BuildContext context) {
    return CustomerFormScreen(customerId: customerId);
  }
}

/// Primary commercial onboarding screen in AlBar Mobile
/// Stitch Reference Screen: projects/7683803046778881024/screens/cba282e3f96246cfb2e994c4249f42cd
/// Viewport: 390 × 844 pt
class CustomerFormScreen extends ConsumerStatefulWidget {
  final String? customerId;

  const CustomerFormScreen({
    super.key,
    this.customerId,
  });

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  // Dynamic Client Type Switcher: 'corporate' or 'fabricator'
  String _clientType = 'corporate';
  String _selectedCategory = 'Aluminum Fabrication Workshop';
  String _paymentTerms = 'Net 30 Days';
  String _accountManager = 'Marcus Chen';
  String _accountManagerRole = 'Senior Key Account Lead · Extrusions';
  String _deliveryZone = '';
  String _deliveryBay = 'Sector 4 Logistics Corridor';
  String _phoneCountry = '+966';
  String _whatsappCountry = '+966';
  String _country = '';
  String _priceTier = 'Standard';

  // Text Form Controllers
  late TextEditingController _tradeNameController;
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _roleController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _addressController;
  late TextEditingController _postalCodeController;
  late TextEditingController _crNumberController;
  late TextEditingController _vatNumberController;
  late TextEditingController _creditLimitController;
  late TextEditingController _handlingInstructionsController;

  // Architectural Specialties Chip Cluster
  final List<String> _specialties = [];

  // State flags
  bool _isSaving = false;
  bool _isDirty = false;
  bool _hasValidEmailSyntax = false;
  String _logoFilename = '';
  bool _isLogoVerified = false;

  // Pulse animation for Draft Badge dot
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  TextStyle _geist({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = const Color(0xFF0B1C30),
    double? letterSpacing,
    double? height,
  }) {
    try {
      return GoogleFonts.geist(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    } catch (_) {
      return GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
  }

  TextStyle _mono({
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w500,
    Color color = const Color(0xFF0051D5),
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  @override
  void initState() {
    super.initState();

    final isEditing = widget.customerId != null &&
        widget.customerId != 'new' &&
        widget.customerId!.isNotEmpty;

    Customer? existing;
    if (isEditing) {
      final customers = ref.read(customerProvider).customers;
      for (final c in customers) {
        if (c.id == widget.customerId) {
          existing = c;
          break;
        }
      }
    }

    _clientType = existing?.clientType.isNotEmpty == true ? existing!.clientType : 'corporate';
    _selectedCategory = existing?.enterpriseType == 'factory'
        ? 'Façade Engineering Contractor'
        : 'Aluminum Fabrication Workshop';
    _paymentTerms = existing?.paymentTerms.isNotEmpty == true
        ? existing!.paymentTerms
        : 'Net 30 Days';
    _accountManager = existing?.accountManager.isNotEmpty == true
        ? existing!.accountManager
        : 'Marcus Chen';
    _deliveryZone = existing?.deliveryZone ?? '';
    _country = existing?.country ?? '';
    _priceTier = (existing?.tier != null && existing!.tier!.isNotEmpty)
        ? existing.tier!
        : 'Standard';
    if (existing?.logoUrl != null && existing!.logoUrl!.isNotEmpty) {
      _logoFilename = existing.logoUrl!;
      _isLogoVerified = true;
    }

    final parsedPhone = parsePhoneWithCountry(
      existing?.phoneNumber,
      fallbackDialCode: existing?.phoneCountry.isNotEmpty == true ? existing!.phoneCountry : '+966',
    );
    final parsedWhatsapp = parsePhoneWithCountry(
      existing?.whatsappNumber,
      fallbackDialCode: existing?.whatsappCountry.isNotEmpty == true ? existing!.whatsappCountry : '+966',
    );
    _phoneCountry = parsedPhone.dialCode;
    _whatsappCountry = parsedWhatsapp.dialCode;

    _tradeNameController = TextEditingController(
      text: existing?.companyName ?? '',
    );
    _firstNameController = TextEditingController(
      text: existing?.firstName ?? '',
    );
    _lastNameController = TextEditingController(
      text: existing?.lastName ?? '',
    );
    _roleController = TextEditingController(
      text: existing?.contactRole ?? '',
    );
    _emailController = TextEditingController(
      text: existing?.email ?? '',
    );
    _phoneController = TextEditingController(
      text: parsedPhone.localNumber,
    );
    _whatsappController = TextEditingController(
      text: parsedWhatsapp.localNumber,
    );
    _addressController = TextEditingController(
      text: existing?.deliveryAddress ?? '',
    );
    _postalCodeController = TextEditingController(
      text: existing?.postalCode ?? '',
    );
    _crNumberController = TextEditingController(
      text: existing?.crNumber ?? '',
    );
    _vatNumberController = TextEditingController(
      text: existing?.vatNumber ?? '',
    );
    _creditLimitController = TextEditingController(
      text: existing != null && existing.creditLimit > 0
          ? existing.creditLimit.toStringAsFixed(0)
          : '',
    );
    _handlingInstructionsController = TextEditingController(
      text: existing?.handlingInstructions ?? '',
    );

    if (existing != null && existing.specialties.isNotEmpty) {
      _specialties.addAll(existing.specialties);
    }

    _validateEmailSyntax(_emailController.text);

    // Listeners for dirty tracking
    _tradeNameController.addListener(_markDirty);
    _firstNameController.addListener(_markDirty);
    _lastNameController.addListener(_markDirty);
    _roleController.addListener(_markDirty);
    _emailController.addListener(() {
      _markDirty();
      _validateEmailSyntax(_emailController.text);
    });
    _phoneController.addListener(_markDirty);
    _whatsappController.addListener(_markDirty);
    _addressController.addListener(_markDirty);
    _postalCodeController.addListener(_markDirty);
    _crNumberController.addListener(_markDirty);
    _vatNumberController.addListener(_markDirty);
    _creditLimitController.addListener(_markDirty);
    _handlingInstructionsController.addListener(_markDirty);

    // Draft Pulse animation setup with test environment guard
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    bool isTest = false;
    try {
      isTest = Platform.environment.containsKey('FLUTTER_TEST') ||
          WidgetsBinding.instance.runtimeType.toString().toLowerCase().contains('test');
    } catch (_) {}

    if (!isTest) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.value = 1.0;
    }

    _pulseAnimation = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _markDirty() {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  void _validateEmailSyntax(String val) {
    final valid = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(val.trim());
    if (valid != _hasValidEmailSyntax) {
      setState(() => _hasValidEmailSyntax = valid);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scrollController.dispose();
    _tradeNameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _crNumberController.dispose();
    _vatNumberController.dispose();
    _creditLimitController.dispose();
    _handlingInstructionsController.dispose();
    super.dispose();
  }

  /// Dirty form guard dialog using Stitch Global Confirmation Bottom Sheet pattern
  Future<bool> _handlePopScope() async {
    if (!_isDirty) return true;

    final result = await showGlobalConfirmationBottomSheet(
      context,
      title: 'Discard Unsaved Customer?',
      message:
          'You have unsaved changes in this draft. Leaving now will discard newly entered client details.',
      auditTag: '#REQ-4102',
      confirmLabel: 'Discard Changes',
      cancelLabel: 'Keep Editing',
      severity: ConfirmationSeverity.danger,
      icon: Icons.warning_amber_rounded,
    );

    return result?.confirmed ?? false;
  }

  void _addSpecialtyDialog() {
    final textController = TextEditingController();
    final presets = [
      'Structural Glazing',
      'Louvered Ventilators',
      'Bullet Resistant Profiles',
      'Sliding 7000 Series',
      '7000 Series Sliders',
      'Thermal Break Balustrades',
      'Pergola Louver System',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.only(
            top: 16,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E2E9),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Add Architectural Specialty',
                      style: _geist(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Select Capability Presets:',
                style: _mono(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: presets.map((preset) {
                  final exists = _specialties.contains(preset);
                  return FilterChip(
                    label: Text(
                      preset,
                      style: _geist(
                        fontSize: 12,
                        fontWeight: exists ? FontWeight.w600 : FontWeight.w400,
                        color: exists ? const Color(0xFF0051D5) : const Color(0xFF4C4546),
                      ),
                    ),
                    selected: exists,
                    selectedColor: const Color(0xFFDCE9FF),
                    backgroundColor: const Color(0xFFF3F3FA),
                    checkmarkColor: const Color(0xFF0051D5),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _specialties.add(preset);
                        } else {
                          _specialties.remove(preset);
                        }
                      });
                      _markDirty();
                      setSheetState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Or Type Custom Specification:',
                style: _mono(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: textController,
                style: _geist(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Anodized 6063 T6 Extrusions',
                  hintStyle: _geist(fontSize: 13, color: const Color(0xFF76777D)),
                  filled: true,
                  fillColor: const Color(0xFFF3F3FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0051D5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final custom = textController.text.trim();
                    if (custom.isNotEmpty && !_specialties.contains(custom)) {
                      setState(() => _specialties.add(custom));
                      _markDirty();
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    'Apply Specialty Directives',
                    style: _geist(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogisticsBayPicker() {
    final bays = [
      {
        'title': 'Sector 4 Logistics Corridor (Standard Direct)',
        'zone': 'Zone R-04',
        'desc': 'Direct Plant 04 Dispatch Route · 24h Gate Pass Access',
      },
      {
        'title': 'Gate A - Crane Offloading Bay',
        'zone': 'Zone R-01',
        'desc': 'Heavy Billets & Structural Extrusions · Overhead Gantry',
      },
      {
        'title': 'Gate B - Yard Staging Terminal',
        'zone': 'Zone R-02',
        'desc': 'Side-load forklifts only · Automated Waybill Scanner',
      },
      {
        'title': 'Gate C - Anodized Profile Storage Bay',
        'zone': 'Zone R-04',
        'desc': 'Weather-protected clean bay · Pre-anodized quality test',
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E2E9),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Select Logistics Unloading Bay',
                style: _geist(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Pinpoint factory dispatch corridor for automated electronic waybills',
                style: _geist(fontSize: 12, color: const Color(0xFF4C4546)),
              ),
              const SizedBox(height: 16),
              ...bays.map((bay) {
                final isSelected = _deliveryZone == bay['zone'] &&
                    _deliveryBay.contains(bay['title']!.split(' ').first);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: isSelected ? const Color(0xFFDCE9FF) : const Color(0xFFF3F3FA),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? const Color(0xFF0051D5) : const Color(0xFFE2E2E9),
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.local_shipping_outlined,
                        color: isSelected ? const Color(0xFF0051D5) : const Color(0xFF4C4546),
                      ),
                      title: Text(
                        bay['title']!,
                        style: _geist(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0B1C30),
                        ),
                      ),
                      subtitle: Text(
                        bay['desc']!,
                        style: _geist(fontSize: 11, color: const Color(0xFF4C4546)),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF0051D5) : const Color(0xFFE2E2E9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          bay['zone']!,
                          style: _mono(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFF0B1C30),
                          ),
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _deliveryZone = bay['zone']!;
                          _deliveryBay = bay['title']!;
                        });
                        _markDirty();
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  void _showAccountManagerPicker() {
    final managers = [
      {
        'name': 'Marcus Chen',
        'role': 'Senior Key Account Lead · Extrusions',
        'initials': 'MC',
      },
      {
        'name': 'Fahad Al-Otaibi',
        'role': 'Commercial Sales Lead · Plant 04',
        'initials': 'FO',
      },
      {
        'name': 'Nasser Al-Ghamdi',
        'role': 'Senior Credit & Compliance Officer',
        'initials': 'NG',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E2E9),
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Reassign Designated Account Lead',
              style: _geist(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ...managers.map((mgr) {
              final isSelected = _accountManager == mgr['name'];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isSelected ? const Color(0xFF0051D5) : const Color(0xFFE2E2E9),
                  child: Text(
                    mgr['initials']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF0B1C30),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  mgr['name']!,
                  style: _geist(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  mgr['role']!,
                  style: _geist(fontSize: 12, color: const Color(0xFF4C4546)),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: Color(0xFF0051D5))
                    : null,
                onTap: () {
                  setState(() {
                    _accountManager = mgr['name']!;
                    _accountManagerRole = mgr['role']!;
                  });
                  _markDirty();
                  Navigator.pop(ctx);
                },
              );
            }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _handleLogoUpload() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E2E9),
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Upload Client Vector Logo',
              style: _geist(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Supported formats: SVG, Vector PDF, Hi-Res PNG (Max 5MB)',
              style: _geist(fontSize: 12, color: const Color(0xFF4C4546)),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.file_present_outlined, color: Color(0xFF0051D5)),
              title: Text('Replace with default vector badge', style: _geist(fontSize: 14)),
              subtitle: Text('acme-facades-badge.svg', style: _mono(fontSize: 11)),
              onTap: () {
                setState(() {
                  _logoFilename = 'acme-facades-badge.svg';
                  _isLogoVerified = true;
                });
                _markDirty();
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file_outlined, color: Color(0xFF0051D5)),
              title: Text('Choose Custom File...', style: _geist(fontSize: 14)),
              subtitle: Text('Simulate document picker', style: _geist(fontSize: 12, color: const Color(0xFF4C4546))),
              onTap: () {
                setState(() {
                  _logoFilename = 'client-custom-logo.svg';
                  _isLogoVerified = true;
                });
                _markDirty();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF10B981),
                    content: Text('Vector logo verified and attached.'),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  /// Submits customer form or draft per backend contract POST /api/customers
  Future<void> _submitCustomer({bool isDraft = false}) async {
    if (!isDraft && !_formKey.currentState!.validate()) {
      // Scroll to top error if needed
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
      return;
    }

    setState(() => _isSaving = true);

    final rawLimit = _creditLimitController.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final limit = double.tryParse(rawLimit) ?? 0.0;

    final tradeName = _tradeNameController.text.trim();
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final fullPhone = formatPhoneNumber(_phoneCountry, _phoneController.text);
    final fullWhatsapp = formatPhoneNumber(_whatsappCountry, _whatsappController.text);
    final address = _addressController.text.trim();
    final postalCode = _postalCodeController.text.trim();
    final cr = _crNumberController.text.trim();
    final vat = _vatNumberController.text.trim();

    final composedLocation = [address, _deliveryZone, _country, postalCode]
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .join(', ');

    // Canonical Web JSON metadata stored in `description` for full Web <-> Mobile parity
    final liaisonFull = '$first $last'.trim();
    final meta = CustomerMeta(
      companyName: tradeName,
      category: _clientType,
      firstName: first,
      lastName: last,
      jobTitle: _roleController.text.trim(),
      phone: fullPhone,
      whatsapp: fullWhatsapp,
      phoneCountry: _phoneCountry,
      whatsappCountry: _whatsappCountry,
      address: address,
      city: _deliveryZone,
      country: _country,
      postalCode: postalCode,
      crNumber: cr,
      vatNumber: vat,
      creditTerms: _paymentTerms,
      creditLimit: limit > 0 ? limit : null,
      priceTier: _priceTier,
      accountManager: _accountManager,
      specialties: _specialties,
      offloadingDirectives: _handlingInstructionsController.text.trim(),
      status: isDraft ? 'Under Review' : 'Active',
    );

    final customerData = {
      'firstName': tradeName.isNotEmpty ? tradeName : (first.isNotEmpty ? first : 'Customer'),
      'lastName': liaisonFull.isNotEmpty ? liaisonFull : (tradeName.isNotEmpty ? tradeName : ''),
      'email': email,
      'location': composedLocation,
      'description': meta.toJsonString(),

      // Structured Model Attributes
      'companyName': tradeName,
      'contactName': liaisonFull,
      'contactRole': _roleController.text.trim(),
      'phoneNumber': fullPhone,
      'whatsappNumber': fullWhatsapp,
      'phoneCountry': _phoneCountry,
      'whatsappCountry': _whatsappCountry,
      'deliveryAddress': address,
      'deliveryZone': _deliveryZone,
      'country': _country,
      'postalCode': postalCode,
      'crNumber': cr,
      'vatNumber': vat,
      'creditLimit': limit,
      'creditExposure': 0.0,
      'paymentTerms': _paymentTerms,
      'handlingInstructions': _handlingInstructionsController.text.trim(),
      'specialties': _specialties,
      'status': isDraft ? 'draft' : 'active',
      'clientType': _clientType,
      'tier': _priceTier,
      'activeOrdersCount': 0,
      'activeOrdersSummary': isDraft ? 'Draft Stage' : 'New Commercial Onboarding',
      'accountManager': _accountManager,
      if (_logoFilename.isNotEmpty) 'logoUrl': _logoFilename,
    };

    try {
      final notifier = ref.read(customerProvider.notifier);

      final isEditing = widget.customerId != null &&
          widget.customerId != 'new' &&
          widget.customerId!.isNotEmpty;

      if (isEditing) {
        await notifier.updateCustomer(widget.customerId!, customerData);
      } else {
        await notifier.createCustomer(customerData);
      }

      _isDirty = false;

      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isDraft
                        ? 'Customer draft saved successfully.'
                        : 'Customer created and verified.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        if (Navigator.of(context).canPop()) {
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFBA1A1A),
            content: Text('Failed to save customer: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.customerId != null &&
        widget.customerId != 'new' &&
        widget.customerId!.isNotEmpty;

    final formatSettings = ref.watch(formatSettingsProvider);
    final topPadding = MediaQuery.of(context).padding.top;
    final isCorporate = _clientType == 'corporate';

    final paymentTermsOptions = [
      'Advance 100%',
      'Net 30 Days',
      'Net 45 Days',
      'Net 60 Days',
      'PDC 45 Days',
      if (!const ['Advance 100%', 'Net 30 Days', 'Net 45 Days', 'Net 60 Days', 'PDC 45 Days']
          .contains(_paymentTerms))
        _paymentTerms,
    ];
    final priceTierOptions = [
      'Standard',
      'Tier 1',
      'VIP',
      'Wholesale',
      'Contractor',
      if (!const ['Standard', 'Tier 1', 'VIP', 'Wholesale', 'Contractor'].contains(_priceTier))
        _priceTier,
    ];

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handlePopScope();
        if (shouldPop && context.mounted) {
          _isDirty = false;
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9FF),
        body: Stack(
          children: [
            // Vertically scrollable form body
            Form(
              key: _formKey,
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: EdgeInsets.only(
                  top: 64 + topPadding + 8,
                  bottom: 120 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Slide-Over Drawer Visual Handle & Micro Context
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Center(
                            child: Container(
                              width: 48,
                              height: 4,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE2E2E9),
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'COMMERCIAL CLIENT REGISTRY · PLANT 04',
                                      style: _mono(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0051D5),
                                        letterSpacing: 0.8,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isEditing ? 'Edit Customer' : 'Add New Customer',
                                      style: _geist(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0B1C30),
                                        letterSpacing: -0.015,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE9FF),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    FadeTransition(
                                      opacity: _pulseAnimation,
                                      child: Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF0051D5),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      isEditing ? 'SAVED' : 'DRAFT #4102',
                                      style: _mono(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0051D5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Segmented Client Type Switcher
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3FA),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x06000000),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildTypeToggle(
                                title: 'Corporate B2B',
                                isSelected: isCorporate,
                                onTap: () {
                                  setState(() => _clientType = 'corporate');
                                  _markDirty();
                                },
                              ),
                            ),
                            Expanded(
                              child: _buildTypeToggle(
                                title: 'Individual Fabricator',
                                isSelected: !isCorporate,
                                onTap: () {
                                  setState(() => _clientType = 'fabricator');
                                  _markDirty();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Section A: Corporate Identity & Logo
                    _buildSectionContainer(
                      sectionLabel: 'SECTION A',
                      icon: Icons.corporate_fare,
                      title: isCorporate ? 'Corporate Identity' : 'Fabricator Identity',
                      children: [
                        _buildFieldLabel(
                          isCorporate ? 'Company Trade Name' : 'Workshop / Fabricator Name',
                          isRequired: true,
                          trailingLabel: isCorporate ? 'CR Registered' : 'Independent',
                        ),
                        TextFormField(
                          controller: _tradeNameController,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) {
                            if (v == null || v.trim().length < 2) {
                              return 'Company trade name is required';
                            }
                            return null;
                          },
                          style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                          decoration: _buildInputDecoration(
                            prefixIcon: Icons.badge_outlined,
                            hint: isCorporate
                                ? 'Legal registered trade name'
                                : 'Workshop or business name',
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Logo Upload / Replace Row
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE9FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.corporate_fare,
                                    color: Color(0xFF0051D5),
                                    size: 26,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _logoFilename.isNotEmpty ? _logoFilename : 'No logo uploaded',
                                      style: _geist(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF0B1C30),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Icon(
                                          _isLogoVerified
                                              ? Icons.check_circle
                                              : Icons.pending_outlined,
                                          size: 13,
                                          color: _isLogoVerified
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFF59E0B),
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            _isLogoVerified
                                                ? 'Vector Logo Verified'
                                                : 'Pending Upload',
                                            style: _geist(
                                              fontSize: 11,
                                              color: _isLogoVerified
                                                  ? const Color(0xFF10B981)
                                                  : const Color(0xFFF59E0B),
                                              fontWeight: FontWeight.w500,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _handleLogoUpload,
                                icon: const Icon(
                                  Icons.file_upload_outlined,
                                  size: 16,
                                  color: Color(0xFF0051D5),
                                ),
                                label: Text(
                                  'Replace',
                                  style: _geist(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0051D5),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF0051D5),
                                  elevation: 1,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel('Client Category', isRequired: true),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategory,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.expand_more,
                                color: Color(0xFF76777D),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Aluminum Fabrication Workshop',
                                  child: Text('Aluminum Fabrication Workshop'),
                                ),
                                DropdownMenuItem(
                                  value: 'Façade Engineering Contractor',
                                  child: Text('Façade Engineering Contractor'),
                                ),
                                DropdownMenuItem(
                                  value: 'Architectural Extrusion Distributor',
                                  child: Text('Architectural Extrusion Distributor'),
                                ),
                                DropdownMenuItem(
                                  value: 'Residential Glazing Assembler',
                                  child: Text('Residential Glazing Assembler'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedCategory = val);
                                  _markDirty();
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel(
                          isCorporate
                              ? 'Primary Commercial Representative'
                              : 'Workshop Owner / Lead Contact',
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _firstNameController,
                                textCapitalization: TextCapitalization.words,
                                style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                                decoration: _buildInputDecoration(hint: 'First Name (Optional)'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _lastNameController,
                                textCapitalization: TextCapitalization.words,
                                style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                                decoration: _buildInputDecoration(hint: 'Last Name (Optional)'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _roleController,
                          textCapitalization: TextCapitalization.words,
                          style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                          decoration: _buildInputDecoration(
                            prefixIcon: Icons.engineering_outlined,
                            hint: isCorporate
                                ? 'Job Title / Functional Role'
                                : 'Role (e.g. Workshop Master / Owner)',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section B: Communication & Logistics Bay
                    _buildSectionContainer(
                      sectionLabel: 'SECTION B',
                      icon: Icons.local_shipping,
                      title: 'Communication & Logistics Bay',
                      children: [
                        _buildFieldLabel(
                          'Corporate Invoicing Email',
                          isRequired: true,
                          trailingLabel: _hasValidEmailSyntax ? 'Valid MX' : null,
                        ),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null ||
                                !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                                    .hasMatch(v.trim())) {
                              return 'Enter a valid commercial email address';
                            }
                            return null;
                          },
                          style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                          decoration: _buildInputDecoration(
                            prefixIcon: Icons.alternate_email,
                            suffixIcon: _hasValidEmailSyntax ? Icons.check_circle : null,
                            suffixColor: const Color(0xFF10B981),
                            hint: 'contact@acmefacades.com',
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel('Authorized Mobile Phone', isRequired: true),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CountryCodePicker(
                                value: _phoneCountry,
                                onChanged: (dial) {
                                  setState(() => _phoneCountry = dial);
                                  _markDirty();
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  validator: (v) {
                                    if (v == null || v.replaceAll(RegExp(r'\D'), '').length < 7) {
                                      return 'Valid mobile number is required for dispatch';
                                    }
                                    return null;
                                  },
                                  style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                                  decoration: _buildInputDecoration(
                                    prefixIcon: Icons.call,
                                    hint: '50 123 4567',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel(
                          'WhatsApp Dispatch Line',
                          trailingLabel: 'Automated Waybills',
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CountryCodePicker(
                                value: _whatsappCountry,
                                onChanged: (dial) {
                                  setState(() => _whatsappCountry = dial);
                                  _markDirty();
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _whatsappController,
                                  keyboardType: TextInputType.phone,
                                  style: _geist(fontSize: 14, color: const Color(0xFF0B1C30)),
                                  decoration: _buildInputDecoration(
                                    prefixIcon: Icons.chat_bubble_outline,
                                    hint: '50 987 6543',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel('Factory Delivery Address', isRequired: true),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 2,
                          validator: (v) {
                            if (v == null || v.trim().length < 5) {
                              return 'Delivery address is required for dispatch';
                            }
                            return null;
                          },
                          style: _geist(fontSize: 13, color: const Color(0xFF0B1C30)),
                          decoration: _buildInputDecoration(
                            prefixIcon: Icons.pin_drop_outlined,
                            hint: 'Street address, industrial sector, gate',
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Country'),
                                  InkWell(
                                    onTap: () async {
                                      final picked = await showCountryPickerSheet(
                                        context,
                                        selectedCountryName: _country.isNotEmpty ? _country : null,
                                        showDialCode: false,
                                        title: 'Select Country',
                                      );
                                      if (picked != null) {
                                        setState(() => _country = picked.name);
                                        _markDirty();
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F3FA),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.public, size: 16, color: Color(0xFF76777D)),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              _country.isNotEmpty ? _country : 'Select country',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: _geist(
                                                fontSize: 13,
                                                color: _country.isNotEmpty
                                                    ? const Color(0xFF0B1C30)
                                                    : const Color(0xFF76777D),
                                              ),
                                            ),
                                          ),
                                          const Icon(Icons.expand_more, size: 18, color: Color(0xFF76777D)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Postal Code'),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextFormField(
                                      controller: _postalCodeController,
                                      keyboardType: TextInputType.text,
                                      style: _mono(fontSize: 13, color: const Color(0xFF0B1C30)),
                                      decoration: _buildInputDecoration(hint: 'e.g. 11564'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // Logistics Corridor Map Hub Card (112 pt Height)
                        GestureDetector(
                          key: const ValueKey('logistics_hub_card'),
                          onTap: _showLogisticsBayPicker,
                          child: Container(
                            height: 112,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x1A000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                              gradient: const LinearGradient(
                                colors: [Color(0xFF080D1A), Color(0xFF1E293B)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: Stack(
                              children: [
                                // Subtle satellite grid pattern
                                Positioned.fill(
                                  child: Opacity(
                                    opacity: 0.15,
                                    child: CustomPaint(
                                      painter: _CorridorGridPainter(),
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.local_shipping,
                                                color: Color(0xFFF59E0B),
                                                size: 18,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  _deliveryBay,
                                                  style: _geist(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(4),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.2),
                                            ),
                                          ),
                                          child: Text(
                                            _deliveryZone,
                                            style: _mono(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Riyadh Industrial Corridor · Tap to pinpoint bay',
                                            style: _geist(
                                              fontSize: 11,
                                              color: Colors.white70,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const Icon(
                                          Icons.map_outlined,
                                          color: Color(0xFF38BDF8),
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section C: Credit & Tax Compliance
                    _buildSectionContainer(
                      sectionLabel: 'SECTION C',
                      icon: Icons.account_balance,
                      title: 'Credit & Tax Compliance',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isCorporate ? 'Commercial Reg. (CR)' : 'National ID / Iqama',
                                  ),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextFormField(
                                      controller: _crNumberController,
                                      style: _mono(
                                        fontSize: 13,
                                        color: const Color(0xFF0B1C30),
                                      ),
                                      decoration: _buildInputDecoration(
                                        hint: isCorporate
                                            ? 'CR-1010-982341'
                                            : '1082341908',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isCorporate ? '15-Digit VAT ID' : 'CR (Optional)',
                                  ),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextFormField(
                                      controller: _vatNumberController,
                                      keyboardType: TextInputType.number,
                                      validator: (v) {
                                        final clean = (v ?? '').replaceAll(RegExp(r'\D'), '');
                                        if (isCorporate && clean.isNotEmpty && clean.length != 15) {
                                          return 'VAT ID must be 15 digits';
                                        }
                                        return null;
                                      },
                                      style: _mono(
                                        fontSize: 13,
                                        color: const Color(0xFF0B1C30),
                                      ),
                                      decoration: _buildInputDecoration(
                                        hint: '300123456700003',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Payment Terms'),
                                  Container(
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F3FA),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _paymentTerms,
                                        isExpanded: true,
                                        style: _geist(
                                          fontSize: 13,
                                          color: const Color(0xFF0B1C30),
                                        ),
                                        items: paymentTermsOptions
                                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(() => _paymentTerms = val);
                                            _markDirty();
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel('Credit Ceiling (${formatSettings.currencyCode})'),
                                  Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: TextFormField(
                                      controller: _creditLimitController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(decimal: true),
                                      validator: (v) {
                                        if (v == null || v.trim().isEmpty) return null;
                                        final num = double.tryParse(
                                            v.replaceAll(RegExp(r'[^0-9.]'), ''));
                                        if (num == null || num < 0) {
                                          return 'Enter a valid credit ceiling';
                                        }
                                        return null;
                                      },
                                      style: _mono(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0051D5),
                                      ),
                                      decoration: _buildInputDecoration(
                                        hint: '0.00 ${formatSettings.currencyCode}',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel('Price Tier'),
                        Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _priceTier,
                              isExpanded: true,
                              style: _geist(
                                fontSize: 13,
                                color: const Color(0xFF0B1C30),
                              ),
                              items: priceTierOptions
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _priceTier = val);
                                  _markDirty();
                                }
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel('Designated AlBar Account Manager'),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F3FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF0051D5),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    _accountManager.contains(' ')
                                        ? '${_accountManager.split(' ')[0][0]}${_accountManager.split(' ')[1][0]}'
                                        : 'MC',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _accountManager,
                                      style: _geist(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0B1C30),
                                      ),
                                    ),
                                    Text(
                                      _accountManagerRole,
                                      style: _geist(
                                        fontSize: 11,
                                        color: const Color(0xFF4C4546),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.sync,
                                  size: 18,
                                  color: Color(0xFF76777D),
                                ),
                                onPressed: _showAccountManagerPicker,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Section D: Architectural Specialties & Directives
                    _buildSectionContainer(
                      sectionLabel: 'SECTION D',
                      icon: Icons.architecture,
                      title: 'Architectural Specialties & Handling',
                      children: [
                        _buildFieldLabel('Fabrication Capabilities & Profiles'),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ..._specialties.map(
                              (s) => InkWell(
                                onTap: () {
                                  setState(() => _specialties.remove(s));
                                  _markDirty();
                                },
                                borderRadius: BorderRadius.circular(9999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCE9FF),
                                    borderRadius: BorderRadius.circular(9999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.done,
                                        size: 13,
                                        color: Color(0xFF0051D5),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        s,
                                        style: _geist(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFF0051D5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _addSpecialtyDialog,
                              borderRadius: BorderRadius.circular(9999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F3FA),
                                  borderRadius: BorderRadius.circular(9999),
                                  border: Border.all(color: const Color(0xFFE2E2E9)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add,
                                      size: 13,
                                      color: Color(0xFF4C4546),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Add Spec',
                                      style: _geist(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF4C4546),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        _buildFieldLabel(
                          'Warehouse Handling & Offloading Instructions',
                          trailingLabel: 'Safety Critical',
                        ),
                        TextFormField(
                          controller: _handlingInstructionsController,
                          maxLines: 2,
                          style: _geist(fontSize: 13, color: const Color(0xFF0B1C30)),
                          decoration: _buildInputDecoration(
                            prefixIcon: Icons.forklift,
                            hint:
                                'Forklift side-load only. Site requires 24h prior gate pass.',
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Plant Quality Assurance Checkpoint Alert Banner
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF4FF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFDCE9FF)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_user,
                                size: 18,
                                color: Color(0xFF0051D5),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ISO-9001 Factory Batch Alignment',
                                      style: _geist(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF0B1C30),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Profile extrusions dispatched to this account will follow Plant 04 pre-anodized mill test certificates.',
                                      style: _geist(
                                        fontSize: 11,
                                        color: const Color(0xFF4C4546),
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Glassmorphic Top Navigation Bar (44x44 Targets)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    padding: EdgeInsets.only(
                      top: topPadding,
                      left: 12,
                      right: 16,
                    ),
                    height: 64 + topPadding,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FF).withValues(alpha: 0.85),
                      border: const Border(
                        bottom: BorderSide(color: Color(0xFFE2E2E9), width: 1),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              SizedBox(
                                width: 44,
                                height: 44,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Color(0xFF0B1C30),
                                  ),
                                  onPressed: () async {
                                    if (_isDirty) {
                                      final shouldPop = await _handlePopScope();
                                      if (shouldPop && context.mounted) {
                                        _isDirty = false;
                                        context.pop();
                                      }
                                    } else {
                                      context.pop();
                                    }
                                  },
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  isEditing ? 'Edit Customer' : 'New Customer',
                                  style: _geist(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0B1C30),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCE9FF),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.factory,
                                      size: 12,
                                      color: Color(0xFF0051D5),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'PLANT-01',
                                      style: _mono(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0051D5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Color(0xFF4C4546),
                                ),
                                onPressed: () {},
                              ),
                            ),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Color(0xFF000000),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.person,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Sticky Mobile Bottom Execution Bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(context).padding.bottom,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      border: const Border(
                        top: BorderSide(color: Color(0x0A000000), width: 1),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 16,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Save Draft ghost button
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed:
                                _isSaving ? null : () => _submitCustomer(isDraft: true),
                            icon: const Icon(Icons.bookmark_border, size: 18),
                            label: Text(
                              'Save Draft',
                              style: _geist(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF4C4546),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF4C4546),
                              backgroundColor: const Color(0xFFF3F3FA),
                              side: BorderSide.none,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Full-width Prominent Primary CTA (Brand Cobalt #0051D5, 48px)
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed:
                                  _isSaving ? null : () => _submitCustomer(isDraft: false),
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.person_add, size: 20),
                              label: Text(
                                _isSaving
                                    ? 'Saving...'
                                    : (isEditing ? 'Update Customer' : 'Save Customer'),
                                style: _geist(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0051D5),
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggle({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0051D5) : const Color(0xFFCFC4C5),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: _geist(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? const Color(0xFF0B1C30) : const Color(0xFF4C4546),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContainer({
    required String sectionLabel,
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E2E9)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06000000),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCE9FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, size: 16, color: const Color(0xFF0051D5)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: _geist(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0B1C30),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F3FA),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    sectionLabel,
                    style: _mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0051D5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(
    String label, {
    bool isRequired = false,
    String? trailingLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    style: _mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4C4546),
                      letterSpacing: 0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isRequired)
                  const Text(
                    ' *',
                    style: TextStyle(
                      color: Color(0xFFBA1A1A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          if (trailingLabel != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
              decoration: BoxDecoration(
                color: trailingLabel == 'Valid MX'
                    ? const Color(0xFFECFDF5)
                    : (trailingLabel == 'Safety Critical'
                        ? const Color(0xFFFFFBEB)
                        : const Color(0xFFDCE9FF)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (trailingLabel == 'Valid MX') ...[
                    const Icon(Icons.verified, size: 12, color: Color(0xFF10B981)),
                    const SizedBox(width: 3),
                  ] else if (trailingLabel == 'Safety Critical') ...[
                    const Icon(Icons.warning, size: 12, color: Color(0xFFF59E0B)),
                    const SizedBox(width: 3),
                  ] else if (trailingLabel == 'Automated Waybills') ...[
                    const Icon(Icons.quickreply, size: 12, color: Color(0xFF0051D5)),
                    const SizedBox(width: 3),
                  ],
                  Text(
                    trailingLabel,
                    style: _geist(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: trailingLabel == 'Safety Critical'
                          ? const Color(0xFFF59E0B)
                          : (trailingLabel == 'Valid MX'
                              ? const Color(0xFF10B981)
                              : const Color(0xFF0051D5)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    IconData? prefixIcon,
    IconData? suffixIcon,
    Color? suffixColor,
    String? hint,
  }) {
    return InputDecoration(
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 18, color: const Color(0xFF76777D))
          : null,
      suffixIcon: suffixIcon != null
          ? Icon(suffixIcon, size: 18, color: suffixColor ?? const Color(0xFF76777D))
          : null,
      hintText: hint,
      hintStyle: _geist(fontSize: 13, color: const Color(0xFF76777D)),
      filled: true,
      fillColor: const Color(0xFFF3F3FA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF0051D5), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFBA1A1A), width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFBA1A1A), width: 1.5),
      ),
    );
  }
}

class _CorridorGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 0.5;

    const double step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
