class SettingsConstants {
  static const String defaultLegalEntityName = 'AlBar Systems Aluminium Industries LLC';
  static const String defaultLegalEntitySubtitle = 'Extrusion, Anodizing & Structural Profiles';
  static const String defaultVatNumber = '300123456700003';
  static const String defaultInvoicingEmail = 'billing@albar-systems.com';
  static const String defaultHqPhone = '+966 11 488 2900';
  static const String defaultCoordinates = '24.5829° N, 46.8920° E';
  static const String defaultDispatchAddress = 
      'Plot 598-112, 2nd Industrial City\n'
      'Sector 4, Gate B, Southern Industrial Highway\n'
      'Riyadh (11564), Kingdom of Saudi Arabia';

  static const String defaultTimezone = 'Asia/Riyadh (UTC+3)';
  static const String defaultPrecision = '0.000 kg';
  static const List<String> precisionOptions = ['0.00', '0.000 kg', '0.0000'];

  static const String defaultTenantCode = 'ALBAR-PROD-8942 · ME-SOUTH-1';
  static const String zatcaTokenStatus = 'ZATCA Stage-2 Phase V Cryptographic Token Valid';
  static const String dataResidency = 'Kingdom (KSA Local)';
  static const String backupFrequency = 'Continuous RPO < 30s';

  static const List<String> plantNodes = [
    'Riyadh Extrusion Plant 04 (Line A-F)',
    'Riyadh Smelting Facility 02',
    'Jeddah Coastal Logistics Hub 01',
    'Dammam Heavy Foundry 09',
  ];

  static const List<String> syncFrequencies = [
    'Real-Time (2s bidirectional socket)',
    '10s Interval',
    '60s Polling',
    'Manual Sync Only',
  ];

  static const List<String> timezones = [
    'Asia/Riyadh (UTC+3)',
    'Asia/Dubai (UTC+4)',
    'Asia/Kuwait (UTC+3)',
    'Asia/Bahrain (UTC+3)',
    'Asia/Qatar (UTC+3)',
    'Africa/Cairo (UTC+2)',
    'Europe/London (UTC+0)',
    'UTC',
  ];

  static const List<String> contrastModes = ['AUTO', 'LIGHT', 'HIGH CONTRAST'];
}
