import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import 'roles_provider.dart';
import 'widgets/define_role_bottom_sheet.dart';
import 'widgets/role_card.dart';
import 'widgets/roles_empty_state.dart';
import 'widgets/roles_header.dart';
import 'widgets/roles_telemetry_kpi.dart';
import 'widgets/zero_trust_banner.dart';

class RolesPermissionsScreen extends ConsumerStatefulWidget {
  const RolesPermissionsScreen({super.key});

  @override
  ConsumerState<RolesPermissionsScreen> createState() => _RolesPermissionsScreenState();
}

class _RolesPermissionsScreenState extends ConsumerState<RolesPermissionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openNewRoleModal() {
    DefineRoleBottomSheet.show(
      context,
      onDeploy: ({
        required name,
        required department,
        required classification,
        required readTelemetry,
        required writeLogs,
        required lineOverride,
        required administer,
      }) async {
        await ref.read(rolesProvider.notifier).deployNewRole(
              name: name,
              department: department,
              classification: classification,
              readTelemetry: readTelemetry,
              writeLogs: writeLogs,
              lineOverride: lineOverride,
              administer: administer,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Policy deployed: "$name" added to tenant.'),
              backgroundColor: AppColors.stitchPrimaryBlack,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }

  void _navigateToAssignees(String roleName) {
    // Navigate to users directory, passing role context if supported
    context.push('/users');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(rolesProvider);
    final notifier = ref.read(rolesProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FF), // Canvas Background
      appBar: RolesHeader(
        onSearchTap: () {
          _searchFocusNode.requestFocus();
        },
        onNotificationTap: () {
          try {
            context.push('/notifications');
          } catch (_) {
            context.go('/notifications');
          }
        },
        onProfileTap: () {
          context.push('/settings');
        },
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              // Title & Action Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ACCESS MATRIX · IAM v2.4',
                          style: AppTypography.labelSm.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.05,
                            color: AppColors.electricCobalt,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Roles & Security Policies',
                          style: AppTypography.headlineLg.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.01,
                            color: AppColors.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // + New Role CTA Button
                  InkWell(
                    key: const Key('btn-new-role'),
                    onTap: _openNewRoleModal,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.stitchPrimaryBlack,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.add_moderator,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'New Role',
                            style: AppTypography.labelMd.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.02,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quick Search & Filter Bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3FA), // bg-surface-container-low
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  key: const Key('role-search-input'),
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search roles, protocols, or permissions...',
                    hintStyle: AppTypography.bodyMd.copyWith(
                      color: AppColors.outline,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.outline,
                    ),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            key: const Key('clear-search'),
                            icon: const Icon(Icons.cancel, size: 18, color: AppColors.outline),
                            onPressed: () {
                              _searchController.clear();
                              notifier.clearSearch();
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onChanged: (val) {
                    notifier.onSearchChanged(val);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Industrial Telemetry KPI Trio
              RolesTelemetryKpi(
                definedRoles: state.definedRolesCount,
                assignedUsers: state.assignedStaffCount,
                violations: state.violationsCount,
              ),
              const SizedBox(height: 20),

              // Section Header & Batch Accordion Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'Configured Access Profiles',
                            style: AppTypography.headlineSm.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            '${state.activeProfilesCount} active',
                            style: AppTypography.labelSm.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    key: const Key('toggle-all-btn'),
                    onTap: () {
                      notifier.toggleExpandAll();
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(
                        state.isAllExpanded ? 'COLLAPSE ALL' : 'EXPAND ALL',
                        style: AppTypography.labelSm.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.05,
                          color: AppColors.electricCobalt,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Role Accordion Cards List or Empty State
              if (state.filteredRoles.isEmpty) ...[
                RolesEmptyState(
                  onClearSearch: () {
                    _searchController.clear();
                    notifier.clearSearch();
                  },
                ),
              ] else ...[
                ...state.filteredRoles.map((role) {
                  return RoleCard(
                    key: ValueKey(role.id),
                    role: role,
                    isExpanded: state.expandedRoleIds.contains(role.id),
                    onToggleExpand: () {
                      notifier.toggleRoleExpansion(role.id);
                    },
                    onToggleCapability: (type) {
                      notifier.toggleCapability(role.id, type);
                    },
                    onViewAssignees: () {
                      _navigateToAssignees(role.name);
                    },
                  );
                }),
              ],
              const SizedBox(height: 8),

              // Zero Trust Policy Assurance Banner
              const ZeroTrustBanner(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
