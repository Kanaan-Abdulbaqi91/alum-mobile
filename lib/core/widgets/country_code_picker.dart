import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Country metadata mirroring `frontend/src/components/CountryCodeSelect.tsx` (27 countries).
class CountryOption {
  final String code;
  final String name;
  final String? nativeName;
  final String dialCode;
  final String flag;

  const CountryOption({
    required this.code,
    required this.name,
    this.nativeName,
    required this.dialCode,
    required this.flag,
  });
}

const List<CountryOption> kCountries = [
  CountryOption(code: 'SA', name: 'Saudi Arabia', nativeName: 'السعودية', dialCode: '+966', flag: '🇸🇦'),
  CountryOption(code: 'AE', name: 'United Arab Emirates', nativeName: 'الإمارات', dialCode: '+971', flag: '🇦🇪'),
  CountryOption(code: 'KW', name: 'Kuwait', nativeName: 'الكويت', dialCode: '+965', flag: '🇰🇼'),
  CountryOption(code: 'QA', name: 'Qatar', nativeName: 'قطر', dialCode: '+974', flag: '🇶🇦'),
  CountryOption(code: 'BH', name: 'Bahrain', nativeName: 'البحرين', dialCode: '+973', flag: '🇧🇭'),
  CountryOption(code: 'OM', name: 'Oman', nativeName: 'عُمان', dialCode: '+968', flag: '🇴🇲'),
  CountryOption(code: 'JO', name: 'Jordan', nativeName: 'الأردن', dialCode: '+962', flag: '🇯🇴'),
  CountryOption(code: 'PS', name: 'Palestine', nativeName: 'فلسطين', dialCode: '+970', flag: '🇵🇸'),
  CountryOption(code: 'EG', name: 'Egypt', nativeName: 'مصر', dialCode: '+20', flag: '🇪🇬'),
  CountryOption(code: 'LB', name: 'Lebanon', nativeName: 'لبنان', dialCode: '+961', flag: '🇱🇧'),
  CountryOption(code: 'IQ', name: 'Iraq', nativeName: 'العراق', dialCode: '+964', flag: '🇮🇶'),
  CountryOption(code: 'YE', name: 'Yemen', nativeName: 'اليمن', dialCode: '+967', flag: '🇾🇪'),
  CountryOption(code: 'SY', name: 'Syria', nativeName: 'سوريا', dialCode: '+963', flag: '🇸🇾'),
  CountryOption(code: 'TR', name: 'Turkey', nativeName: 'Türkiye', dialCode: '+90', flag: '🇹🇷'),
  CountryOption(code: 'US', name: 'United States', dialCode: '+1', flag: '🇺🇸'),
  CountryOption(code: 'GB', name: 'United Kingdom', dialCode: '+44', flag: '🇬🇧'),
  CountryOption(code: 'DE', name: 'Germany', nativeName: 'Deutschland', dialCode: '+49', flag: '🇩🇪'),
  CountryOption(code: 'FR', name: 'France', dialCode: '+33', flag: '🇫🇷'),
  CountryOption(code: 'IT', name: 'Italy', nativeName: 'Italia', dialCode: '+39', flag: '🇮🇹'),
  CountryOption(code: 'ES', name: 'Spain', nativeName: 'España', dialCode: '+34', flag: '🇪🇸'),
  CountryOption(code: 'CN', name: 'China', nativeName: '中国', dialCode: '+86', flag: '🇨🇳'),
  CountryOption(code: 'IN', name: 'India', dialCode: '+91', flag: '🇮🇳'),
  CountryOption(code: 'PK', name: 'Pakistan', dialCode: '+92', flag: '🇵🇰'),
  CountryOption(code: 'MA', name: 'Morocco', nativeName: 'المغرب', dialCode: '+212', flag: '🇲🇦'),
  CountryOption(code: 'DZ', name: 'Algeria', nativeName: 'الجزائر', dialCode: '+213', flag: '🇩🇿'),
  CountryOption(code: 'TN', name: 'Tunisia', nativeName: 'تونس', dialCode: '+216', flag: '🇹🇳'),
  CountryOption(code: 'SD', name: 'Sudan', nativeName: 'السودان', dialCode: '+249', flag: '🇸🇩'),
];

class ParsedPhone {
  final String dialCode;
  final String localNumber;

  const ParsedPhone({required this.dialCode, required this.localNumber});
}

/// Splits a raw phone string into `(dialCode, localNumber)` by longest matching
/// dial code from [kCountries], matching Web's `EditCustomerPage` logic.
ParsedPhone parsePhoneWithCountry(
  String? raw, {
  String fallbackDialCode = '+966',
}) {
  final trimmed = (raw ?? '').trim();
  if (trimmed.isEmpty) {
    return ParsedPhone(dialCode: fallbackDialCode, localNumber: '');
  }
  final sorted = List<CountryOption>.from(kCountries)
    ..sort((a, b) => b.dialCode.length.compareTo(a.dialCode.length));
  for (final country in sorted) {
    if (trimmed.startsWith(country.dialCode)) {
      final local = trimmed.substring(country.dialCode.length).trim();
      return ParsedPhone(dialCode: country.dialCode, localNumber: local);
    }
  }
  return ParsedPhone(dialCode: fallbackDialCode, localNumber: trimmed);
}

/// Formats a phone number with its dial code, matching Web's `formatPhoneNumber`.
String formatPhoneNumber(String dialCode, String rawLocal) {
  final clean = rawLocal.trim();
  if (clean.isEmpty) return '';
  if (clean.startsWith('+')) return clean;
  if (dialCode.trim().isEmpty) return clean;
  return '${dialCode.trim()} $clean';
}

/// Filters [kCountries] by English name, native name, dial code, or ISO code.
List<CountryOption> filterCountries(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return kCountries;
  return kCountries.where((c) {
    return c.name.toLowerCase().contains(q) ||
        (c.nativeName != null && c.nativeName!.toLowerCase().contains(q)) ||
        c.dialCode.contains(q) ||
        c.code.toLowerCase().contains(q);
  }).toList();
}

CountryOption? findCountryByDialCode(String dialCode) {
  for (final c in kCountries) {
    if (c.dialCode == dialCode) return c;
  }
  return null;
}

/// Compact dial-code pill that opens a searchable 27-country bottom sheet.
class CountryCodePicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const CountryCodePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final selected = findCountryByDialCode(value) ?? kCountries.first;
    return InkWell(
      onTap: enabled ? () => _openSheet(context) : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEDF4),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC6C6CD).withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected.flag, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                selected.dialCode,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1B20),
                ),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF45464D)),
          ],
        ),
      ),
    );
  }

  Future<void> _openSheet(BuildContext context) async {
    final picked = await showCountryPickerSheet(
      context,
      selectedDialCode: value,
      showDialCode: true,
    );
    if (picked != null) {
      onChanged(picked.dialCode);
    }
  }
}

/// Opens a searchable bottom sheet of [kCountries] returning the selected [CountryOption].
Future<CountryOption?> showCountryPickerSheet(
  BuildContext context, {
  String? selectedDialCode,
  String? selectedCountryName,
  bool showDialCode = true,
  String title = 'Select Country',
}) {
  return showModalBottomSheet<CountryOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => _CountryPickerSheetBody(
      selectedDialCode: selectedDialCode,
      selectedCountryName: selectedCountryName,
      showDialCode: showDialCode,
      title: title,
    ),
  );
}

class _CountryPickerSheetBody extends StatefulWidget {
  final String? selectedDialCode;
  final String? selectedCountryName;
  final bool showDialCode;
  final String title;

  const _CountryPickerSheetBody({
    this.selectedDialCode,
    this.selectedCountryName,
    required this.showDialCode,
    required this.title,
  });

  @override
  State<_CountryPickerSheetBody> createState() => _CountryPickerSheetBodyState();
}

class _CountryPickerSheetBodyState extends State<_CountryPickerSheetBody> {
  final _searchController = TextEditingController();
  List<CountryOption> _filtered = kCountries;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFC6C6CD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1B20),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _filtered = filterCountries(val)),
                decoration: InputDecoration(
                  hintText: 'Search country or dial code...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  isDense: true,
                  filled: true,
                  fillColor: const Color(0xFFF3F4F8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFEDEDF4)),
                itemBuilder: (ctx, idx) {
                  final c = _filtered[idx];
                  final isSelected = (widget.selectedDialCode != null && c.dialCode == widget.selectedDialCode) ||
                      (widget.selectedCountryName != null &&
                          c.name.toLowerCase() == widget.selectedCountryName!.toLowerCase());
                  return ListTile(
                    dense: true,
                    selected: isSelected,
                    selectedTileColor: const Color(0xFFE5EEFF),
                    leading: Text(c.flag, style: const TextStyle(fontSize: 20)),
                    title: Text(
                      c.nativeName != null ? '${c.name} (${c.nativeName})' : c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: const Color(0xFF1A1B20),
                      ),
                    ),
                    trailing: widget.showDialCode
                        ? Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              c.dialCode,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? const Color(0xFF0051D5) : const Color(0xFF45464D),
                              ),
                            ),
                          )
                        : (isSelected ? const Icon(Icons.check, color: Color(0xFF0051D5), size: 18) : null),
                    onTap: () => Navigator.of(context).pop(c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
