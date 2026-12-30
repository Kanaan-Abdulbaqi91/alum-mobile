import 'package:albar_mobile/core/widgets/country_code_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryCodePicker utilities', () {
    test('catalog contains all 27 countries from Web CountryCodeSelect', () {
      expect(kCountries.length, 27);
      expect(findCountryByDialCode('+966')?.code, 'SA');
      expect(findCountryByDialCode('+971')?.code, 'AE');
      expect(findCountryByDialCode('+970')?.code, 'PS');
    });

    test('parsePhoneWithCountry splits dial code and local number cleanly', () {
      final sa = parsePhoneWithCountry('+966 50 123 4567');
      expect(sa.dialCode, '+966');
      expect(sa.localNumber, '50 123 4567');

      final eg = parsePhoneWithCountry('+20 100 999 8888');
      expect(eg.dialCode, '+20');
      expect(eg.localNumber, '100 999 8888');

      final fallback = parsePhoneWithCountry('50 555 1212');
      expect(fallback.dialCode, '+966');
      expect(fallback.localNumber, '50 555 1212');
    });

    test('formatPhoneNumber preserves existing + prefix or prepends dial code', () {
      expect(formatPhoneNumber('+966', '50 123 4567'), '+966 50 123 4567');
      expect(formatPhoneNumber('+966', '+971 50 111 2222'), '+971 50 111 2222');
      expect(formatPhoneNumber('+966', '   '), '');
    });

    test('filterCountries searches by English, native name, dial code, and ISO code', () {
      expect(filterCountries('السعودية').map((c) => c.code), contains('SA'));
      expect(filterCountries('+962').map((c) => c.code), contains('JO'));
      expect(filterCountries('DE').map((c) => c.code), contains('DE'));
    });
  });
}
