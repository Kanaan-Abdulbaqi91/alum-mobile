class CurrencyOption {
  final String code;
  final String symbol;
  final String name;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyOption &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

const List<CurrencyOption> supportedCurrencies = [
  CurrencyOption(code: 'SAR', symbol: '﷼', name: 'Saudi Riyal'),
  CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar'),
  CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
  CurrencyOption(code: 'AED', symbol: 'د.إ', name: 'UAE Dirham'),
  CurrencyOption(code: 'ILS', symbol: '₪', name: 'Israeli New Shekel'),
  CurrencyOption(code: 'JOD', symbol: 'د.أ', name: 'Jordanian Dinar'),
  CurrencyOption(code: 'KWD', symbol: 'د.ك', name: 'Kuwaiti Dinar'),
  CurrencyOption(code: 'EGP', symbol: 'E£', name: 'Egyptian Pound'),
  CurrencyOption(code: 'QAR', symbol: 'ر.ق', name: 'Qatari Riyal'),
  CurrencyOption(code: 'BHD', symbol: 'BD', name: 'Bahraini Dinar'),
  CurrencyOption(code: 'OMR', symbol: 'ر.ع.', name: 'Omani Rial'),
  CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
];
