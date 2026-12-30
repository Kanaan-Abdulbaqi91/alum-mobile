import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/alert_item.dart';
import '../../../../data/repositories/alert_repository.dart';

enum AlertsFilter {
  all,
  critical,
  warning,
  system,
  resolved,
}

class AlertsState {
  final List<AlertItem> alerts;
  final AlertsFilter selectedFilter;
  final String searchQuery;
  final DateTime lastSyncTime;
  final bool isSyncing;
  final bool isLoading;
  final String? toastMessage;
  final String? errorMessage;

  const AlertsState({
    this.alerts = const [],
    this.selectedFilter = AlertsFilter.all,
    this.searchQuery = '',
    required this.lastSyncTime,
    this.isSyncing = false,
    this.isLoading = false,
    this.toastMessage,
    this.errorMessage,
  });

  List<AlertItem> get filteredAlerts {
    return alerts.where((alert) {
      final matchesFilter = switch (selectedFilter) {
        AlertsFilter.all => true,
        AlertsFilter.critical => alert.isCritical,
        AlertsFilter.warning => !alert.isCritical,
        AlertsFilter.system => false,
        AlertsFilter.resolved => false,
      };
      if (!matchesFilter) return false;

      if (searchQuery.trim().isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return alert.itemName.toLowerCase().contains(q) ||
          (alert.nameAr?.toLowerCase().contains(q) ?? false) ||
          (alert.nameHe?.toLowerCase().contains(q) ?? false) ||
          alert.itemCode.toLowerCase().contains(q) ||
          alert.location.toLowerCase().contains(q) ||
          alert.system.toLowerCase().contains(q);
    }).toList();
  }

  int get totalCount => alerts.length;
  int get criticalCount => alerts.where((a) => a.isCritical).length;
  int get warningCount => alerts.where((a) => !a.isCritical).length;

  AlertsState copyWith({
    List<AlertItem>? alerts,
    AlertsFilter? selectedFilter,
    String? searchQuery,
    DateTime? lastSyncTime,
    bool? isSyncing,
    bool? isLoading,
    String? toastMessage,
    bool clearToast = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AlertsState(
      alerts: alerts ?? this.alerts,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      isSyncing: isSyncing ?? this.isSyncing,
      isLoading: isLoading ?? this.isLoading,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AlertsNotifier extends Notifier<AlertsState> {
  AlertRepository get _alertRepo => ref.read(alertRepositoryProvider);
  Timer? _toastTimer;
  Timer? _pollingTimer;
  bool _disposed = false;

  bool get _isTestEnvironment {
    try {
      return WidgetsBinding.instance.runtimeType
          .toString()
          .toLowerCase()
          .contains('test');
    } catch (_) {
      return false;
    }
  }

  @override
  AlertsState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _toastTimer?.cancel();
      _pollingTimer?.cancel();
    });

    if (!_isTestEnvironment) {
      _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (!_disposed) syncTelemetry(silent: true);
      });
    }

    Future.microtask(() {
      if (!_disposed) _fetchAlarmsFromBackend(isInitial: true);
    });

    return AlertsState(
      alerts: const [],
      isLoading: true,
      lastSyncTime: DateTime.now(),
    );
  }

  Future<void> _fetchAlarmsFromBackend({bool isInitial = false}) async {
    if (_disposed) return;
    if (isInitial) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final backendAlerts = await _alertRepo.getAlerts(limit: 100);
      if (_disposed) return;
      state = state.copyWith(
        alerts: backendAlerts,
        isLoading: false,
        isSyncing: false,
        lastSyncTime: DateTime.now(),
        clearError: true,
      );
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        isSyncing: false,
        lastSyncTime: DateTime.now(),
        errorMessage: 'Failed to load low-stock alerts.',
      );
    }
  }

  Future<void> syncTelemetry({bool silent = false}) async {
    if (_disposed) return;
    if (!silent) {
      state = state.copyWith(isSyncing: true, clearError: true);
    }
    await _fetchAlarmsFromBackend(isInitial: false);
  }

  void setFilter(AlertsFilter filter) {
    HapticFeedback.selectionClick();
    state = state.copyWith(selectedFilter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void showToast(String message) {
    _toastTimer?.cancel();
    state = state.copyWith(toastMessage: message);
    _toastTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!_disposed) dismissToast();
    });
  }

  void dismissToast() {
    _toastTimer?.cancel();
    state = state.copyWith(clearToast: true);
  }
}

final alertsProvider = NotifierProvider<AlertsNotifier, AlertsState>(AlertsNotifier.new);
