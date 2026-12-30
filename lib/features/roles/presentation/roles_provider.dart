import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mock_security_roles.dart';
import '../models/security_role.dart';

class RolesState {
  final List<SecurityRole> roles;
  final String searchQuery;
  final Set<String> expandedRoleIds;
  final bool isAllExpanded;
  final bool isEnforcing;

  const RolesState({
    required this.roles,
    this.searchQuery = '',
    this.expandedRoleIds = const {},
    this.isAllExpanded = false,
    this.isEnforcing = false,
  });

  List<SecurityRole> get filteredRoles {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return roles;
    }

    return roles.where((role) {
      final nameMatches = role.name.toLowerCase().contains(query);
      final descMatches = role.scopeDescription.toLowerCase().contains(query);
      final tagMatches = role.previewTags.any((t) => t.toLowerCase().contains(query));
      final keywordMatches = role.searchKeywords.any((k) => k.toLowerCase().contains(query));
      final authMatches = role.grantedAuthorizations.any(
        (a) => a.description.toLowerCase().contains(query),
      );
      final deptMatches = role.department.title.toLowerCase().contains(query);

      return nameMatches || descMatches || tagMatches || keywordMatches || authMatches || deptMatches;
    }).toList();
  }

  int get definedRolesCount {
    return roles.length >= 6 ? roles.length : 6;
  }

  int get assignedStaffCount {
    final computed = roles.fold<int>(0, (sum, r) => sum + r.memberCount);
    return computed >= 48 ? computed : 48;
  }

  int get violationsCount => 0;

  int get activeProfilesCount => filteredRoles.length;

  RolesState copyWith({
    List<SecurityRole>? roles,
    String? searchQuery,
    Set<String>? expandedRoleIds,
    bool? isAllExpanded,
    bool? isEnforcing,
  }) {
    return RolesState(
      roles: roles ?? this.roles,
      searchQuery: searchQuery ?? this.searchQuery,
      expandedRoleIds: expandedRoleIds ?? this.expandedRoleIds,
      isAllExpanded: isAllExpanded ?? this.isAllExpanded,
      isEnforcing: isEnforcing ?? this.isEnforcing,
    );
  }
}

class RolesNotifier extends Notifier<RolesState> {
  @override
  RolesState build() {
    return RolesState(roles: List.of(kDefaultSecurityRoles));
  }

  void onSearchChanged(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    state = state.copyWith(searchQuery: '');
  }

  void toggleRoleExpansion(String roleId) {
    HapticFeedback.selectionClick();
    final newExpanded = Set<String>.from(state.expandedRoleIds);
    if (newExpanded.contains(roleId)) {
      newExpanded.remove(roleId);
    } else {
      newExpanded.add(roleId);
    }

    final allIds = state.roles.map((r) => r.id).toSet();
    final isAll = newExpanded.length == allIds.length;

    state = state.copyWith(
      expandedRoleIds: newExpanded,
      isAllExpanded: isAll,
    );
  }

  void toggleExpandAll() {
    HapticFeedback.lightImpact();
    if (state.isAllExpanded) {
      state = state.copyWith(
        expandedRoleIds: const {},
        isAllExpanded: false,
      );
    } else {
      final allIds = state.roles.map((r) => r.id).toSet();
      state = state.copyWith(
        expandedRoleIds: allIds,
        isAllExpanded: true,
      );
    }
  }

  void toggleCapability(String roleId, CapabilityType type) {
    HapticFeedback.lightImpact();

    final updatedRoles = state.roles.map((role) {
      if (role.id != roleId) return role;

      final currentScope = role.capabilities[type];
      if (currentScope == null) return role;

      final updatedScope = currentScope.isGranted
          ? currentScope.copyWith(
              isGranted: false,
              label: 'Revoked',
            )
          : currentScope.copyWith(
              isGranted: true,
              label: 'Active',
            );

      final updatedCapabilities = Map<CapabilityType, CapabilityScope>.from(role.capabilities);
      updatedCapabilities[type] = updatedScope;

      return role.copyWith(capabilities: updatedCapabilities);
    }).toList();

    state = state.copyWith(roles: updatedRoles);
  }

  Future<void> deployNewRole({
    required String name,
    required RoleDepartment department,
    required SecurityClassification classification,
    required bool readTelemetry,
    required bool writeLogs,
    required bool lineOverride,
    required bool administer,
  }) async {
    state = state.copyWith(isEnforcing: true);

    await Future.delayed(const Duration(milliseconds: 600));

    final newId = 'role-${DateTime.now().millisecondsSinceEpoch}';
    final previewTags = <String>[];
    if (readTelemetry) previewTags.add('Telemetry Read');
    if (writeLogs) previewTags.add('Log Write');
    if (lineOverride) previewTags.add('Line Override');
    if (administer) previewTags.add('Administer');
    if (previewTags.isEmpty) previewTags.add('Standard Access');

    final grantedAuths = <GrantedAuthorization>[];
    if (readTelemetry) {
      grantedAuths.add(const GrantedAuthorization(
        description: 'Real-time telemetry and equipment state telemetry reading',
      ));
    }
    if (writeLogs) {
      grantedAuths.add(const GrantedAuthorization(
        description: 'Shift operational logs and sensor calibration entry',
      ));
    }
    if (lineOverride) {
      grantedAuths.add(const GrantedAuthorization(
        description: 'Plant machinery line manual override authorization',
      ));
    }
    if (administer) {
      grantedAuths.add(const GrantedAuthorization(
        description: 'Department policy administration & user rights assignment',
      ));
    }

    final capabilities = <CapabilityType, CapabilityScope>{
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: readTelemetry ? 'Unrestricted' : 'Revoked',
        isGranted: readTelemetry,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: writeLogs ? 'Active' : 'Locked',
        isGranted: writeLogs,
        isLocked: !writeLogs,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: lineOverride ? 'Floor Level' : 'Locked',
        isGranted: lineOverride,
        isLocked: !lineOverride,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: administer ? 'FULL ROOT' : 'Locked',
        isGranted: administer,
        isLocked: !administer,
      ),
    };

    final newRole = SecurityRole(
      id: newId,
      name: name,
      department: department,
      classification: classification,
      memberCount: 0,
      scopeDescription: '${department.title} · Provisioned',
      previewTags: previewTags,
      grantedAuthorizations: grantedAuths,
      capabilities: capabilities,
      auditNote: 'Provisioned just now · Zero Trust active',
      iconData: department == RoleDepartment.metallurgyQc
          ? Icons.biotech
          : department == RoleDepartment.logistics
              ? Icons.local_shipping
              : department == RoleDepartment.governance
                  ? Icons.admin_panel_settings
                  : Icons.precision_manufacturing,
      iconBgColor: classification.badgeBgColor,
      iconColor: classification.badgeTextColor,
      searchKeywords: [name.toLowerCase(), department.title.toLowerCase(), ...previewTags.map((p) => p.toLowerCase())],
    );

    final updatedRoles = List<SecurityRole>.from(state.roles)..insert(0, newRole);
    final updatedExpanded = Set<String>.from(state.expandedRoleIds)..add(newId);

    state = state.copyWith(
      roles: updatedRoles,
      expandedRoleIds: updatedExpanded,
      isEnforcing: false,
    );
  }
}

final rolesProvider = NotifierProvider<RolesNotifier, RolesState>(RolesNotifier.new);
