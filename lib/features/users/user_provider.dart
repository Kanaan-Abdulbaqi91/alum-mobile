import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/user.dart';

class UserDirectoryState {
  final List<User> allUsers;
  final List<User> filteredUsers;
  final String searchQuery;
  final String activeCategory; // 'all', 'supervisor', 'operator', 'qa', 'admin'
  final bool isLoading;
  final String? toastMessage;
  final int totalTeamCount;
  final int activeCount;
  final int inactiveCount;
  final Map<String, int> categoryCounts;

  const UserDirectoryState({
    this.allUsers = const [],
    this.filteredUsers = const [],
    this.searchQuery = '',
    this.activeCategory = 'all',
    this.isLoading = false,
    this.toastMessage,
    this.totalTeamCount = 48,
    this.activeCount = 42,
    this.inactiveCount = 6,
    this.categoryCounts = const {
      'all': 48,
      'supervisor': 8,
      'operator': 24,
      'qa': 6,
      'admin': 10,
    },
  });

  UserDirectoryState copyWith({
    List<User>? allUsers,
    List<User>? filteredUsers,
    String? searchQuery,
    String? activeCategory,
    bool? isLoading,
    String? toastMessage,
    bool clearToast = false,
    int? totalTeamCount,
    int? activeCount,
    int? inactiveCount,
    Map<String, int>? categoryCounts,
  }) {
    return UserDirectoryState(
      allUsers: allUsers ?? this.allUsers,
      filteredUsers: filteredUsers ?? this.filteredUsers,
      searchQuery: searchQuery ?? this.searchQuery,
      activeCategory: activeCategory ?? this.activeCategory,
      isLoading: isLoading ?? this.isLoading,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      totalTeamCount: totalTeamCount ?? this.totalTeamCount,
      activeCount: activeCount ?? this.activeCount,
      inactiveCount: inactiveCount ?? this.inactiveCount,
      categoryCounts: categoryCounts ?? this.categoryCounts,
    );
  }
}

class UserDirectoryNotifier extends Notifier<UserDirectoryState> {
  Timer? _toastTimer;

  @override
  UserDirectoryState build() {
    ref.onDispose(() {
      _toastTimer?.cancel();
    });

    final list = List<User>.from(MockData.users);
    final counts = _calculateCategoryCounts(list);
    final telemetry = _calculateTelemetryMetrics(list);

    return UserDirectoryState(
      allUsers: list,
      filteredUsers: list,
      searchQuery: '',
      activeCategory: 'all',
      totalTeamCount: telemetry['total'] ?? 48,
      activeCount: telemetry['active'] ?? 42,
      inactiveCount: telemetry['inactive'] ?? 6,
      categoryCounts: counts,
    );
  }

  Map<String, int> _calculateCategoryCounts(List<User> list) {
    int supervisor = 0;
    int operator = 0;
    int qa = 0;
    int admin = 0;

    for (final u in list) {
      switch (u.roleCategory) {
        case UserRoleCategory.supervisor:
          supervisor++;
          break;
        case UserRoleCategory.operator:
          operator++;
          break;
        case UserRoleCategory.qa:
          qa++;
          break;
        case UserRoleCategory.admin:
          admin++;
          break;
      }
    }

    return {
      'all': list.length,
      'supervisor': supervisor,
      'operator': operator,
      'qa': qa,
      'admin': admin,
    };
  }

  Map<String, int> _calculateTelemetryMetrics(List<User> list) {
    int active = 0;
    int inactive = 0;

    for (final u in list) {
      if (u.status == UserStatus.active) {
        active++;
      } else {
        inactive++;
      }
    }

    return {
      'total': list.length,
      'active': active,
      'inactive': inactive,
    };
  }

  List<User> _applyFilters(List<User> source, String query, String category) {
    final q = query.trim().toLowerCase();

    return source.where((user) {
      // Category check
      if (category != 'all') {
        if (user.roleCategory.name != category) {
          return false;
        }
      }

      // Query check
      if (q.isEmpty) return true;

      final nameMatch = user.name.toLowerCase().contains(q);
      final badgeMatch = user.badgeId.toLowerCase().contains(q);
      final roleMatch = user.displayRole.toLowerCase().contains(q);
      final lineMatch = user.machineryLine.toLowerCase().contains(q);
      final deptMatch = user.department.toLowerCase().contains(q);
      final shiftMatch = user.shift.toLowerCase().contains(q);

      return nameMatch || badgeMatch || roleMatch || lineMatch || deptMatch || shiftMatch;
    }).toList();
  }

  void onSearchChanged(String query) {
    final filtered = _applyFilters(state.allUsers, query, state.activeCategory);
    state = state.copyWith(
      searchQuery: query,
      filteredUsers: filtered,
    );
  }

  void clearSearch() {
    HapticFeedback.lightImpact();
    final filtered = _applyFilters(state.allUsers, '', state.activeCategory);
    state = state.copyWith(
      searchQuery: '',
      filteredUsers: filtered,
    );
  }

  void setCategory(String category) {
    HapticFeedback.lightImpact();
    final filtered = _applyFilters(state.allUsers, state.searchQuery, category);
    state = state.copyWith(
      activeCategory: category,
      filteredUsers: filtered,
    );
  }

  void resetFilters() {
    HapticFeedback.lightImpact();
    final filtered = _applyFilters(state.allUsers, '', 'all');
    state = state.copyWith(
      searchQuery: '',
      activeCategory: 'all',
      filteredUsers: filtered,
    );
  }

  void showToast(String message) {
    _toastTimer?.cancel();
    state = state.copyWith(toastMessage: message);
    _toastTimer = Timer(const Duration(milliseconds: 2600), () {
      state = state.copyWith(clearToast: true);
    });
  }

  void clearToast() {
    _toastTimer?.cancel();
    state = state.copyWith(clearToast: true);
  }

  Future<void> issuePasswordResetOtp(String userId) async {
    HapticFeedback.mediumImpact();
    final user = state.allUsers.firstWhere(
      (u) => u.id == userId,
      orElse: () => state.allUsers.first,
    );

    showToast('Reset Password applied to ${user.name}');
  }

  Future<void> assignDepartmentRole(
    String userId, {
    String? roleTitle,
    String? department,
    String? machineryLine,
  }) async {
    HapticFeedback.mediumImpact();
    final updatedList = state.allUsers.map((u) {
      if (u.id == userId) {
        return u.copyWith(
          roleTitle: roleTitle ?? u.roleTitle,
          department: department ?? u.department,
          machineryLine: machineryLine ?? u.machineryLine,
        );
      }
      return u;
    }).toList();

    final user = updatedList.firstWhere(
      (u) => u.id == userId,
      orElse: () => updatedList.first,
    );

    final counts = _calculateCategoryCounts(updatedList);
    final telemetry = _calculateTelemetryMetrics(updatedList);
    final filtered = _applyFilters(updatedList, state.searchQuery, state.activeCategory);

    state = state.copyWith(
      allUsers: updatedList,
      filteredUsers: filtered,
      categoryCounts: counts,
      totalTeamCount: telemetry['total'],
      activeCount: telemetry['active'],
      inactiveCount: telemetry['inactive'],
    );

    showToast('Assign Role applied to ${user.name}');
  }

  Future<void> suspendUser(String userId, {String? reason}) async {
    HapticFeedback.heavyImpact();
    final updatedList = state.allUsers.map((u) {
      if (u.id == userId) {
        return u.copyWith(
          status: UserStatus.suspended,
          isActive: false,
          shift: 'Suspended / Safety Review',
          telemetryStatus: reason ?? 'HR Hold #4092',
        );
      }
      return u;
    }).toList();

    final user = updatedList.firstWhere(
      (u) => u.id == userId,
      orElse: () => updatedList.first,
    );

    final counts = _calculateCategoryCounts(updatedList);
    final telemetry = _calculateTelemetryMetrics(updatedList);
    final filtered = _applyFilters(updatedList, state.searchQuery, state.activeCategory);

    state = state.copyWith(
      allUsers: updatedList,
      filteredUsers: filtered,
      categoryCounts: counts,
      totalTeamCount: telemetry['total'],
      activeCount: telemetry['active'],
      inactiveCount: telemetry['inactive'],
    );

    showToast('Deactivate applied to ${user.name}');
  }

  Future<void> reactivateUser(String userId) async {
    HapticFeedback.mediumImpact();
    final updatedList = state.allUsers.map((u) {
      if (u.id == userId) {
        return u.copyWith(
          status: UserStatus.active,
          isActive: true,
          shift: 'Shift A (06:00 - 14:00)',
          telemetryStatus: 'Active Telemetry',
        );
      }
      return u;
    }).toList();

    final user = updatedList.firstWhere(
      (u) => u.id == userId,
      orElse: () => updatedList.first,
    );

    final counts = _calculateCategoryCounts(updatedList);
    final telemetry = _calculateTelemetryMetrics(updatedList);
    final filtered = _applyFilters(updatedList, state.searchQuery, state.activeCategory);

    state = state.copyWith(
      allUsers: updatedList,
      filteredUsers: filtered,
      categoryCounts: counts,
      totalTeamCount: telemetry['total'],
      activeCount: telemetry['active'],
      inactiveCount: telemetry['inactive'],
    );

    showToast('Credentials reactivated for ${user.name}');
  }

  Future<void> inviteUser({
    required String name,
    required String email,
    required String roleTitle,
    required UserRoleCategory roleCategory,
    required String department,
    required String machineryLine,
  }) async {
    HapticFeedback.mediumImpact();
    final newUser = User(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: roleCategory == UserRoleCategory.admin
          ? UserRole.admin
          : (roleCategory == UserRoleCategory.supervisor
              ? UserRole.manager
              : (roleCategory == UserRoleCategory.qa
                  ? UserRole.reviewer
                  : UserRole.operation)),
      roleTitle: roleTitle,
      roleCategory: roleCategory,
      department: department,
      machineryLine: machineryLine,
      badgeId: '#NEW-${(state.allUsers.length + 1).toString().padLeft(4, '0')}',
      shift: 'Shift A (06:00 - 14:00)',
      status: UserStatus.active,
      telemetryStatus: 'ACTIVE TELEMETRY',
      isActive: true,
      preferredLanguage: 'AR',
      twoFactorActive: false,
    );

    final updatedList = [newUser, ...state.allUsers];
    final counts = _calculateCategoryCounts(updatedList);
    final telemetry = _calculateTelemetryMetrics(updatedList);
    final filtered = _applyFilters(updatedList, state.searchQuery, state.activeCategory);

    state = state.copyWith(
      allUsers: updatedList,
      filteredUsers: filtered,
      categoryCounts: counts,
      totalTeamCount: telemetry['total'],
      activeCount: telemetry['active'],
      inactiveCount: telemetry['inactive'],
    );

    showToast('Invitation issued to $name');
  }
}

final userDirectoryProvider =
    NotifierProvider<UserDirectoryNotifier, UserDirectoryState>(UserDirectoryNotifier.new);
