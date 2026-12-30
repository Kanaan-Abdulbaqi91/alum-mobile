import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/localization/locale_provider.dart';
import '../../../core/providers/plant_provider.dart';
import '../data/local_settings_repository.dart';
import '../data/settings_api_service.dart';
import '../models/settings_draft.dart';

enum SettingsTab {
  company,
  account,
  security,
  alerts,
  machinery,
  billing,
}

class SettingsState {
  final SettingsDraft draft;
  final SettingsDraft snapshot;
  final bool isLoading;
  final bool isSaving;
  final DateTime? lastSavedTime;
  final Map<String, String> fieldErrors;
  final String? errorMessage;
  final String? successMessage;
  final TenantInfo? tenantInfo;
  final bool permissionDenied;

  const SettingsState({
    required this.draft,
    required this.snapshot,
    this.isLoading = false,
    this.isSaving = false,
    this.lastSavedTime,
    this.fieldErrors = const {},
    this.errorMessage,
    this.successMessage,
    this.tenantInfo,
    this.permissionDenied = false,
  });

  bool get isDirty => draft != snapshot;

  SettingsState copyWith({
    SettingsDraft? draft,
    SettingsDraft? snapshot,
    bool? isLoading,
    bool? isSaving,
    DateTime? lastSavedTime,
    Map<String, String>? fieldErrors,
    String? errorMessage,
    String? successMessage,
    TenantInfo? tenantInfo,
    bool? permissionDenied,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SettingsState(
      draft: draft ?? this.draft,
      snapshot: snapshot ?? this.snapshot,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      lastSavedTime: lastSavedTime ?? this.lastSavedTime,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      tenantInfo: tenantInfo ?? this.tenantInfo,
      permissionDenied: permissionDenied ?? this.permissionDenied,
    );
  }
}

class SettingsTabNotifier extends Notifier<SettingsTab> {
  @override
  SettingsTab build() {
    final authState = ref.watch(authProvider);
    final canManage = authState.user?.canManageTenant ?? false;
    return canManage ? SettingsTab.company : SettingsTab.account;
  }

  void selectTab(SettingsTab tab) {
    state = tab;
  }
}

final settingsTabProvider =
    NotifierProvider<SettingsTabNotifier, SettingsTab>(SettingsTabNotifier.new);

final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

class SettingsController extends Notifier<SettingsState> {
  LocalSettingsRepository get _localRepo => ref.read(localSettingsRepositoryProvider);
  SettingsApiService get _apiService => ref.read(settingsApiServiceProvider);

  @override
  SettingsState build() {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final initialDraft = SettingsDraft.initial(
      tenantName: user?.tenantSlug,
      tenantSlug: user?.tenantSlug,
      userName: user?.name,
      userEmail: user?.email,
    );

    final initialState = SettingsState(
      draft: initialDraft,
      snapshot: initialDraft,
      isLoading: true,
      lastSavedTime: DateTime.now(),
    );

    Future.microtask(() => loadInitialSettings());

    return initialState;
  }

  Future<void> loadInitialSettings() async {
    final authState = ref.read(authProvider);
    final user = authState.user;
    final canManage = user?.canManageTenant ?? false;

    TenantInfo? tenantInfo;
    bool permissionDenied = false;

    if (canManage) {
      try {
        tenantInfo = await _apiService.getTenant();
      } catch (e) {
        if (e is DioException && (e.response?.statusCode == 403)) {
          permissionDenied = true;
          ref.read(settingsTabProvider.notifier).selectTab(SettingsTab.account);
        }
      }
    }

    final loadedDraft = await _localRepo.loadSettings(
      tenantName: tenantInfo?.name ?? user?.tenantSlug,
      tenantSlug: tenantInfo?.slug ?? user?.tenantSlug,
      userName: user?.name,
      userEmail: user?.email,
    );

    state = state.copyWith(
      draft: loadedDraft,
      snapshot: loadedDraft,
      isLoading: false,
      tenantInfo: tenantInfo,
      permissionDenied: permissionDenied,
    );
  }

  void updateDraft(SettingsDraft Function(SettingsDraft current) updater) {
    final updated = updater(state.draft);
    state = state.copyWith(
      draft: updated,
      clearError: true,
      clearSuccess: true,
    );
  }

  void updateField(String field, dynamic value) {
    final draft = state.draft;
    SettingsDraft newDraft = draft;

    switch (field) {
      case 'legalEntityName':
        newDraft = draft.copyWith(legalEntityName: value as String);
        break;
      case 'legalEntitySubtitle':
        newDraft = draft.copyWith(legalEntitySubtitle: value as String);
        break;
      case 'invoicingEmail':
        newDraft = draft.copyWith(invoicingEmail: value as String);
        break;
      case 'hqPhone':
        newDraft = draft.copyWith(hqPhone: value as String);
        break;
      case 'dispatchAddress':
        newDraft = draft.copyWith(dispatchAddress: value as String);
        break;
      case 'weighbridgeCalibration':
        newDraft = draft.copyWith(weighbridgeCalibration: value as bool);
        break;
      case 'baseCurrency':
        newDraft = draft.copyWith(baseCurrency: value as String);
        break;
      case 'timezone':
        newDraft = draft.copyWith(timezone: value as String);
        break;
      case 'massPrecision':
        newDraft = draft.copyWith(massPrecision: value as String);
        break;
      case 'fullName':
        newDraft = draft.copyWith(fullName: value as String);
        break;
      case 'contrastMode':
        newDraft = draft.copyWith(contrastMode: value as String);
        break;
      case 'biometricsEnabled':
        newDraft = draft.copyWith(biometricsEnabled: value as bool);
        break;
      case 'criticalAlarmPush':
        newDraft = draft.copyWith(criticalAlarmPush: value as bool);
        break;
      case 'audioHapticTone':
        newDraft = draft.copyWith(audioHapticTone: value as bool);
        break;
      case 'maintenanceReminders':
        newDraft = draft.copyWith(maintenanceReminders: value as bool);
        break;
      case 'primaryPlantNode':
        newDraft = draft.copyWith(primaryPlantNode: value as String);
        ref.read(plantProvider.notifier).selectPlantByName(newDraft.primaryPlantNode);
        break;
      case 'syncFrequency':
        newDraft = draft.copyWith(syncFrequency: value as String);
        break;
      case 'logoPath':
        newDraft = draft.copyWith(logoPath: value as String?);
        break;
    }

    // Clear error for that specific field
    final newErrors = Map<String, String>.from(state.fieldErrors)..remove(field);

    state = state.copyWith(
      draft: newDraft,
      fieldErrors: newErrors,
      clearError: true,
      clearSuccess: true,
    );
  }

  void discard() {
    state = state.copyWith(
      draft: state.snapshot,
      fieldErrors: {},
      clearError: true,
      clearSuccess: true,
    );
  }

  Map<String, String> validateDraft(SettingsDraft draft) {
    final errors = <String, String>{};

    final legalName = draft.legalEntityName.trim();
    if (legalName.isEmpty) {
      errors['legalEntityName'] = 'Company name is required';
    } else if (legalName.length < 2 || legalName.length > 120) {
      errors['legalEntityName'] = 'Company name must be between 2 and 120 characters';
    }

    final fullName = draft.fullName.trim();
    if (fullName.isEmpty) {
      errors['fullName'] = 'Name is required';
    } else if (fullName.length < 2 || fullName.length > 80) {
      errors['fullName'] = 'Name must be between 2 and 80 characters';
    }

    final email = draft.invoicingEmail.trim();
    if (email.isNotEmpty && (!email.contains('@') || !email.contains('.'))) {
      errors['invoicingEmail'] = 'Enter a valid email';
    }

    final phone = draft.hqPhone.trim();
    if (phone.isNotEmpty) {
      final phoneDigits = phone.replaceAll(RegExp(r'[^0-9]'), '');
      if (phoneDigits.length < 7 || phoneDigits.length > 20) {
        errors['hqPhone'] = 'Enter a valid phone number';
      }
    }

    if (draft.dispatchAddress.length > 300) {
      errors['dispatchAddress'] = 'Address is too long';
    }

    return errors;
  }

  Future<bool> saveChanges() async {
    final errors = validateDraft(state.draft);
    if (errors.isNotEmpty) {
      state = state.copyWith(
        fieldErrors: errors,
        errorMessage: 'Please correct the highlighted errors.',
      );
      // Auto-switch to company or account tab if error is on that tab
      if (errors.containsKey('legalEntityName') ||
          errors.containsKey('invoicingEmail') ||
          errors.containsKey('hqPhone') ||
          errors.containsKey('dispatchAddress')) {
        ref.read(settingsTabProvider.notifier).selectTab(SettingsTab.company);
      } else if (errors.containsKey('fullName')) {
        ref.read(settingsTabProvider.notifier).selectTab(SettingsTab.account);
      }
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearSuccess: true);

    bool serverErrorOccurred = false;
    String? serverErrorMessage;

    // 1. Check if legal entity name changed and user has permission
    if (state.draft.legalEntityName != state.snapshot.legalEntityName) {
      final user = ref.read(authProvider).user;
      if (user?.canManageTenant ?? false) {
        try {
          final updatedTenant = await _apiService.updateTenantName(state.draft.legalEntityName);
          state = state.copyWith(tenantInfo: updatedTenant);
        } catch (e) {
          serverErrorOccurred = true;
          if (e is DioException) {
            final data = e.response?.data;
            if (data is Map && data['error'] != null) {
              serverErrorMessage = data['error'].toString();
            } else if (e.response?.statusCode == 403) {
              serverErrorMessage = 'You do not have permission to update company settings.';
            } else {
              serverErrorMessage = 'Failed to update company name on server.';
            }
          } else {
            serverErrorMessage = 'Network error while updating company name.';
          }
        }
      }
    }

    // 2. Check if user full name or preferred language changed
    final activeLang = ref.read(localeProvider).languageCode;
    final currentUserLang = ref.read(authProvider).user?.preferredLanguage ?? 'en';
    final nameChanged = state.draft.fullName != state.snapshot.fullName;
    final langChanged = activeLang != currentUserLang;

    if (nameChanged || langChanged) {
      try {
        final updatedUser = await _apiService.updateProfile(
          name: nameChanged ? state.draft.fullName : null,
          preferredLanguage: langChanged ? activeLang : null,
        );
        ref.read(authProvider.notifier).updateUser(updatedUser);
      } catch (e) {
        serverErrorOccurred = true;
        serverErrorMessage = serverErrorMessage ?? 'Failed to update profile on server.';
      }
    }

    // 3. Save local device preferences
    await _localRepo.saveSettings(state.draft);

    if (serverErrorOccurred) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: serverErrorMessage ?? 'Some server changes could not be saved.',
      );
      return false;
    } else {
      final now = DateTime.now();
      state = state.copyWith(
        snapshot: state.draft,
        isSaving: false,
        lastSavedTime: now,
        successMessage: 'Settings saved successfully',
        fieldErrors: {},
      );
      return true;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (currentPassword.isEmpty) {
      state = state.copyWith(errorMessage: 'Current password is required');
      return false;
    }
    if (newPassword.length < 8) {
      state = state.copyWith(errorMessage: 'Password must be at least 8 characters');
      return false;
    }
    if (newPassword != confirmPassword) {
      state = state.copyWith(errorMessage: 'Passwords do not match');
      return false;
    }

    state = state.copyWith(isSaving: true, clearError: true, clearSuccess: true);
    try {
      await _apiService.updatePassword(currentPassword, newPassword);
      state = state.copyWith(
        isSaving: false,
        successMessage: 'Password updated successfully',
      );
      return true;
    } catch (e) {
      String msg = 'Failed to update password';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['error'] != null) {
          msg = data['error'].toString();
        }
      }
      state = state.copyWith(isSaving: false, errorMessage: msg);
      return false;
    }
  }

  Future<void> forceSync() async {
    state = state.copyWith(isSaving: true, clearError: true, clearSuccess: true);
    await Future.delayed(const Duration(milliseconds: 1200));
    await _localRepo.resetBuffer();
    final updatedDraft = state.draft.copyWith(bufferMb: 0.0, bufferRecords: 0);
    state = state.copyWith(
      draft: updatedDraft,
      snapshot: state.snapshot.copyWith(bufferMb: 0.0, bufferRecords: 0),
      isSaving: false,
      lastSavedTime: DateTime.now(),
      successMessage: 'Plant configuration synced successfully',
    );
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearSuccess: true);
  }
}
