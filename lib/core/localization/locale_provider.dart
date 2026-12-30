import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _storage = FlutterSecureStorage();
const _localeKey = 'app_locale';
const _supportedCodes = {'en', 'ar', 'he'};

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    _loadLocale();
    return const Locale('en');
  }

  Future<void> _loadLocale() async {
    try {
      final savedLocale = await _storage.read(key: _localeKey);
      if (savedLocale != null && _supportedCodes.contains(savedLocale)) {
        state = Locale(savedLocale);
      }
    } catch (_) {
      // Safe fallback in widget tests
    }
  }

  /// Applies the user's server-saved preferredLanguage without firing a redundant profile PUT.
  Future<void> applyFromServer(String? languageCode) async {
    final normalized = (languageCode ?? '').trim().toLowerCase();
    if (!_supportedCodes.contains(normalized)) return;
    final newLocale = Locale(normalized);
    if (state != newLocale) {
      state = newLocale;
    }
    try {
      await _storage.write(key: _localeKey, value: normalized);
    } catch (_) {}
  }

  Future<void> setLocale(String languageCode) async {
    final normalized = languageCode.trim().toLowerCase();
    if (!_supportedCodes.contains(normalized)) return;
    final newLocale = Locale(normalized);
    if (state == newLocale) return;

    state = newLocale;
    try {
      await _storage.write(key: _localeKey, value: normalized);
    } catch (_) {}
  }
}
