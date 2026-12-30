import 'package:albar_mobile/core/providers/format_settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FormatSettings formats currency, weight precision, and ISO dates', () {
    const fmt = FormatSettings(
      currencyCode: 'ILS',
      currencySymbol: '₪',
      massDecimals: 3,
      dateFormatPattern: 'yyyy-MM-dd',
    );
    expect(fmt.formatCurrency(1250.5), '₪1,250.50');
    expect(fmt.formatWeight(14.5), '14.500 kg');
    expect(fmt.formatDate(DateTime(2026, 12, 21)), '2026-12-21');
  });
}
