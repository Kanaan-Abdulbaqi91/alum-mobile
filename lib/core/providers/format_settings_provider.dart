import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../features/settings/models/currency_option.dart';
import '../../features/settings/presentation/settings_providers.dart';

class FormatSettings {
  final String currencyCode;
  final String currencySymbol;
  final int massDecimals;
  final String dateFormatPattern;

  const FormatSettings({
    this.currencyCode = 'SAR',
    this.currencySymbol = '﷼ ',
    this.massDecimals = 3,
    this.dateFormatPattern = 'yyyy-MM-dd',
  });

  String formatCurrency(num amount) {
    final formatter = NumberFormat('#,##0.00');
    return '$currencySymbol${formatter.format(amount)}';
  }

  String formatWeight(num kg) {
    return '${kg.toStringAsFixed(massDecimals)} kg';
  }

  String formatDate(DateTime date) {
    return DateFormat(dateFormatPattern).format(date);
  }
}

String _symbolForCurrency(String raw) {
  final upper = raw.toUpperCase();
  if (upper.contains('NIS')) return '₪';
  for (final option in supportedCurrencies) {
    if (upper.contains(option.code)) {
      // Compact prefix symbols attach directly; multi-char/Arabic symbols get a trailing space
      const tightSymbols = {r'$', '€', '₪', '£', 'E£'};
      return tightSymbols.contains(option.symbol) ? option.symbol : '${option.symbol} ';
    }
  }
  return '﷼ ';
}

int _decimalsFromPrecision(String raw) {
  if (raw.contains('4')) return 4;
  if (raw.contains('2')) return 2;
  return 3;
}

/// Global formatting provider matching Web's `useSettingsStore` + precision tolerances.
final formatSettingsProvider = Provider<FormatSettings>((ref) {
  final draft = ref.watch(settingsControllerProvider.select((s) => s.draft));
  final code = draft.baseCurrency.split(' ').first.trim().toUpperCase();
  return FormatSettings(
    currencyCode: code.isNotEmpty ? code : 'SAR',
    currencySymbol: _symbolForCurrency(draft.baseCurrency),
    massDecimals: _decimalsFromPrecision(draft.massPrecision),
  );
});
