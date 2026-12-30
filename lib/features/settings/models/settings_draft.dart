import 'settings_constants.dart';

class SettingsDraft {
  // Company Tab
  final String? logoPath;
  final String legalEntityName;
  final String legalEntitySubtitle;
  final String vatNumber;
  final String invoicingEmail;
  final String hqPhone;
  final String coordinates;
  final String dispatchAddress;
  final bool weighbridgeCalibration;
  final String baseCurrency;
  final String timezone;
  final String massPrecision;
  final String tenantCode;
  final String dataResidency;
  final String backupFrequency;

  // Account Tab
  final String fullName;
  final String email;
  final String contrastMode;

  // Security Tab
  final bool biometricsEnabled;
  final bool twoFactorActive;
  final int activeNodesCount;

  // Alerts Tab
  final bool criticalAlarmPush;
  final bool audioHapticTone;
  final bool maintenanceReminders;

  // Machinery Tab
  final String primaryPlantNode;
  final String syncFrequency;
  final double bufferMb;
  final int bufferRecords;

  const SettingsDraft({
    this.logoPath,
    required this.legalEntityName,
    required this.legalEntitySubtitle,
    required this.vatNumber,
    required this.invoicingEmail,
    required this.hqPhone,
    required this.coordinates,
    required this.dispatchAddress,
    required this.weighbridgeCalibration,
    required this.baseCurrency,
    required this.timezone,
    required this.massPrecision,
    required this.tenantCode,
    required this.dataResidency,
    required this.backupFrequency,
    required this.fullName,
    required this.email,
    required this.contrastMode,
    required this.biometricsEnabled,
    required this.twoFactorActive,
    required this.activeNodesCount,
    required this.criticalAlarmPush,
    required this.audioHapticTone,
    required this.maintenanceReminders,
    required this.primaryPlantNode,
    required this.syncFrequency,
    required this.bufferMb,
    required this.bufferRecords,
  });

  factory SettingsDraft.initial({
    String? tenantName,
    String? tenantSlug,
    String? userName,
    String? userEmail,
  }) {
    return SettingsDraft(
      logoPath: null,
      legalEntityName: tenantName ?? SettingsConstants.defaultLegalEntityName,
      legalEntitySubtitle: SettingsConstants.defaultLegalEntitySubtitle,
      vatNumber: SettingsConstants.defaultVatNumber,
      invoicingEmail: SettingsConstants.defaultInvoicingEmail,
      hqPhone: SettingsConstants.defaultHqPhone,
      coordinates: SettingsConstants.defaultCoordinates,
      dispatchAddress: SettingsConstants.defaultDispatchAddress,
      weighbridgeCalibration: true,
      baseCurrency: 'SAR',
      timezone: SettingsConstants.defaultTimezone,
      massPrecision: SettingsConstants.defaultPrecision,
      tenantCode: tenantSlug != null 
          ? '${tenantSlug.toUpperCase()} · ME-SOUTH-1' 
          : SettingsConstants.defaultTenantCode,
      dataResidency: SettingsConstants.dataResidency,
      backupFrequency: SettingsConstants.backupFrequency,
      fullName: userName ?? 'Eng. Tariq Al-Hassan',
      email: userEmail ?? 'tariq.hassan@albar-systems.com',
      contrastMode: 'AUTO',
      biometricsEnabled: true,
      twoFactorActive: true,
      activeNodesCount: 2,
      criticalAlarmPush: true,
      audioHapticTone: true,
      maintenanceReminders: true,
      primaryPlantNode: SettingsConstants.plantNodes.first,
      syncFrequency: SettingsConstants.syncFrequencies.first,
      bufferMb: 14.2,
      bufferRecords: 642,
    );
  }

  SettingsDraft copyWith({
    String? logoPath,
    bool clearLogo = false,
    String? legalEntityName,
    String? legalEntitySubtitle,
    String? vatNumber,
    String? invoicingEmail,
    String? hqPhone,
    String? coordinates,
    String? dispatchAddress,
    bool? weighbridgeCalibration,
    String? baseCurrency,
    String? timezone,
    String? massPrecision,
    String? tenantCode,
    String? dataResidency,
    String? backupFrequency,
    String? fullName,
    String? email,
    String? contrastMode,
    bool? biometricsEnabled,
    bool? twoFactorActive,
    int? activeNodesCount,
    bool? criticalAlarmPush,
    bool? audioHapticTone,
    bool? maintenanceReminders,
    String? primaryPlantNode,
    String? syncFrequency,
    double? bufferMb,
    int? bufferRecords,
  }) {
    return SettingsDraft(
      logoPath: clearLogo ? null : (logoPath ?? this.logoPath),
      legalEntityName: legalEntityName ?? this.legalEntityName,
      legalEntitySubtitle: legalEntitySubtitle ?? this.legalEntitySubtitle,
      vatNumber: vatNumber ?? this.vatNumber,
      invoicingEmail: invoicingEmail ?? this.invoicingEmail,
      hqPhone: hqPhone ?? this.hqPhone,
      coordinates: coordinates ?? this.coordinates,
      dispatchAddress: dispatchAddress ?? this.dispatchAddress,
      weighbridgeCalibration: weighbridgeCalibration ?? this.weighbridgeCalibration,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      timezone: timezone ?? this.timezone,
      massPrecision: massPrecision ?? this.massPrecision,
      tenantCode: tenantCode ?? this.tenantCode,
      dataResidency: dataResidency ?? this.dataResidency,
      backupFrequency: backupFrequency ?? this.backupFrequency,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      contrastMode: contrastMode ?? this.contrastMode,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      twoFactorActive: twoFactorActive ?? this.twoFactorActive,
      activeNodesCount: activeNodesCount ?? this.activeNodesCount,
      criticalAlarmPush: criticalAlarmPush ?? this.criticalAlarmPush,
      audioHapticTone: audioHapticTone ?? this.audioHapticTone,
      maintenanceReminders: maintenanceReminders ?? this.maintenanceReminders,
      primaryPlantNode: primaryPlantNode ?? this.primaryPlantNode,
      syncFrequency: syncFrequency ?? this.syncFrequency,
      bufferMb: bufferMb ?? this.bufferMb,
      bufferRecords: bufferRecords ?? this.bufferRecords,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SettingsDraft &&
        other.logoPath == logoPath &&
        other.legalEntityName == legalEntityName &&
        other.legalEntitySubtitle == legalEntitySubtitle &&
        other.vatNumber == vatNumber &&
        other.invoicingEmail == invoicingEmail &&
        other.hqPhone == hqPhone &&
        other.coordinates == coordinates &&
        other.dispatchAddress == dispatchAddress &&
        other.weighbridgeCalibration == weighbridgeCalibration &&
        other.baseCurrency == baseCurrency &&
        other.timezone == timezone &&
        other.massPrecision == massPrecision &&
        other.tenantCode == tenantCode &&
        other.dataResidency == dataResidency &&
        other.backupFrequency == backupFrequency &&
        other.fullName == fullName &&
        other.email == email &&
        other.contrastMode == contrastMode &&
        other.biometricsEnabled == biometricsEnabled &&
        other.twoFactorActive == twoFactorActive &&
        other.activeNodesCount == activeNodesCount &&
        other.criticalAlarmPush == criticalAlarmPush &&
        other.audioHapticTone == audioHapticTone &&
        other.maintenanceReminders == maintenanceReminders &&
        other.primaryPlantNode == primaryPlantNode &&
        other.syncFrequency == syncFrequency &&
        other.bufferMb == bufferMb &&
        other.bufferRecords == bufferRecords;
  }

  @override
  int get hashCode => Object.hashAll([
        logoPath,
        legalEntityName,
        legalEntitySubtitle,
        vatNumber,
        invoicingEmail,
        hqPhone,
        coordinates,
        dispatchAddress,
        weighbridgeCalibration,
        baseCurrency,
        timezone,
        massPrecision,
        tenantCode,
        dataResidency,
        backupFrequency,
        fullName,
        email,
        contrastMode,
        biometricsEnabled,
        twoFactorActive,
        activeNodesCount,
        criticalAlarmPush,
        audioHapticTone,
        maintenanceReminders,
        primaryPlantNode,
        syncFrequency,
        bufferMb,
        bufferRecords,
      ]);
}
