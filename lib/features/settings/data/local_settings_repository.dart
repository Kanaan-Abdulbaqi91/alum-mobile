import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/api_client.dart';
import '../models/settings_draft.dart';

abstract class LocalSettingsRepository {
  Future<SettingsDraft> loadSettings({
    String? tenantName,
    String? tenantSlug,
    String? userName,
    String? userEmail,
  });
  Future<void> saveSettings(SettingsDraft draft);
  Future<void> resetBuffer();
}

final localSettingsRepositoryProvider = Provider<LocalSettingsRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return SecureStorageLocalSettingsRepository(storage);
});

class SecureStorageLocalSettingsRepository implements LocalSettingsRepository {
  final FlutterSecureStorage _storage;
  static const String _prefix = 'settings.';

  SecureStorageLocalSettingsRepository(this._storage);

  @override
  Future<SettingsDraft> loadSettings({
    String? tenantName,
    String? tenantSlug,
    String? userName,
    String? userEmail,
  }) async {
    final initial = SettingsDraft.initial(
      tenantName: tenantName,
      tenantSlug: tenantSlug,
      userName: userName,
      userEmail: userEmail,
    );

    try {
      final logoPath = await _storage.read(key: '${_prefix}logo_path');
      final legalEntitySubtitle = await _storage.read(key: '${_prefix}legal_entity_subtitle');
      final vatNumber = await _storage.read(key: '${_prefix}vat_number');
      final invoicingEmail = await _storage.read(key: '${_prefix}invoicing_email');
      final hqPhone = await _storage.read(key: '${_prefix}hq_phone');
      final dispatchAddress = await _storage.read(key: '${_prefix}dispatch_address');
      final weighbridge = await _storage.read(key: '${_prefix}weighbridge');
      final baseCurrency = await _storage.read(key: '${_prefix}base_currency');
      final timezone = await _storage.read(key: '${_prefix}timezone');
      final massPrecision = await _storage.read(key: '${_prefix}mass_precision');
      final contrastMode = await _storage.read(key: '${_prefix}contrast_mode');
      final biometrics = await _storage.read(key: '${_prefix}biometrics');
      final alarmPush = await _storage.read(key: '${_prefix}alarm_push');
      final audioHaptic = await _storage.read(key: '${_prefix}audio_haptic');
      final maintenance = await _storage.read(key: '${_prefix}maintenance');
      final primaryPlant = await _storage.read(key: '${_prefix}primary_plant');
      final syncFreq = await _storage.read(key: '${_prefix}sync_freq');
      final bufferMbStr = await _storage.read(key: '${_prefix}buffer_mb');
      final bufferRecStr = await _storage.read(key: '${_prefix}buffer_records');

      return initial.copyWith(
        logoPath: logoPath ?? initial.logoPath,
        legalEntitySubtitle: legalEntitySubtitle ?? initial.legalEntitySubtitle,
        vatNumber: vatNumber ?? initial.vatNumber,
        invoicingEmail: invoicingEmail ?? initial.invoicingEmail,
        hqPhone: hqPhone ?? initial.hqPhone,
        dispatchAddress: dispatchAddress ?? initial.dispatchAddress,
        weighbridgeCalibration: weighbridge != null ? weighbridge == 'true' : initial.weighbridgeCalibration,
        baseCurrency: baseCurrency ?? initial.baseCurrency,
        timezone: timezone ?? initial.timezone,
        massPrecision: massPrecision ?? initial.massPrecision,
        contrastMode: contrastMode ?? initial.contrastMode,
        biometricsEnabled: biometrics != null ? biometrics == 'true' : initial.biometricsEnabled,
        criticalAlarmPush: alarmPush != null ? alarmPush == 'true' : initial.criticalAlarmPush,
        audioHapticTone: audioHaptic != null ? audioHaptic == 'true' : initial.audioHapticTone,
        maintenanceReminders: maintenance != null ? maintenance == 'true' : initial.maintenanceReminders,
        primaryPlantNode: primaryPlant ?? initial.primaryPlantNode,
        syncFrequency: syncFreq ?? initial.syncFrequency,
        bufferMb: bufferMbStr != null ? double.tryParse(bufferMbStr) ?? initial.bufferMb : initial.bufferMb,
        bufferRecords: bufferRecStr != null ? int.tryParse(bufferRecStr) ?? initial.bufferRecords : initial.bufferRecords,
      );
    } catch (_) {
      return initial;
    }
  }

  @override
  Future<void> saveSettings(SettingsDraft draft) async {
    try {
      if (draft.logoPath != null) {
        await _storage.write(key: '${_prefix}logo_path', value: draft.logoPath!);
      } else {
        await _storage.delete(key: '${_prefix}logo_path');
      }
      await _storage.write(key: '${_prefix}legal_entity_subtitle', value: draft.legalEntitySubtitle);
      await _storage.write(key: '${_prefix}vat_number', value: draft.vatNumber);
      await _storage.write(key: '${_prefix}invoicing_email', value: draft.invoicingEmail);
      await _storage.write(key: '${_prefix}hq_phone', value: draft.hqPhone);
      await _storage.write(key: '${_prefix}dispatch_address', value: draft.dispatchAddress);
      await _storage.write(key: '${_prefix}weighbridge', value: draft.weighbridgeCalibration.toString());
      await _storage.write(key: '${_prefix}base_currency', value: draft.baseCurrency);
      await _storage.write(key: '${_prefix}timezone', value: draft.timezone);
      await _storage.write(key: '${_prefix}mass_precision', value: draft.massPrecision);
      await _storage.write(key: '${_prefix}contrast_mode', value: draft.contrastMode);
      await _storage.write(key: '${_prefix}biometrics', value: draft.biometricsEnabled.toString());
      await _storage.write(key: '${_prefix}alarm_push', value: draft.criticalAlarmPush.toString());
      await _storage.write(key: '${_prefix}audio_haptic', value: draft.audioHapticTone.toString());
      await _storage.write(key: '${_prefix}maintenance', value: draft.maintenanceReminders.toString());
      await _storage.write(key: '${_prefix}primary_plant', value: draft.primaryPlantNode);
      await _storage.write(key: '${_prefix}sync_freq', value: draft.syncFrequency);
      await _storage.write(key: '${_prefix}buffer_mb', value: draft.bufferMb.toString());
      await _storage.write(key: '${_prefix}buffer_records', value: draft.bufferRecords.toString());
    } catch (_) {}
  }

  @override
  Future<void> resetBuffer() async {
    try {
      await _storage.write(key: '${_prefix}buffer_mb', value: '0.0');
      await _storage.write(key: '${_prefix}buffer_records', value: '0');
    } catch (_) {}
  }
}
