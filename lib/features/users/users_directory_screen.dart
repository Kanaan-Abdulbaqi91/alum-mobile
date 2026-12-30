import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/user.dart';
import 'user_provider.dart';
import 'widgets/operator_quick_actions_bottom_sheet.dart';
import 'widgets/telemetry_metric_strip.dart';
import 'widgets/user_card.dart';
import 'widgets/user_directory_header.dart';
import 'widgets/user_filter_pills.dart';

class UsersDirectoryScreen extends ConsumerStatefulWidget {
  const UsersDirectoryScreen({super.key});

  @override
  ConsumerState<UsersDirectoryScreen> createState() => _UsersDirectoryScreenState();
}

class _UsersDirectoryScreenState extends ConsumerState<UsersDirectoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openInviteDialog() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final lineCtrl = TextEditingController(text: 'Extrusion Line RUH-IND-04');
    final deptCtrl = TextEditingController(text: 'Extrusion Department');
    UserRoleCategory selectedCategory = UserRoleCategory.operator;
    String selectedRole = 'Senior Press Operator';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: bottomInset + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                      ),
                    ),
                    Text(
                      'PROVISION NEW OPERATOR',
                      style: AppTypography.labelSm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Invite Plant Personnel',
                      style: AppTypography.headlineSm.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'e.g. Eng. Mansour Al-Otaibi',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Corporate Plant Email',
                        hintText: 'mansour.otaibi@albar.com',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<UserRoleCategory>(
                      initialValue: selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Role Category',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: UserRoleCategory.supervisor,
                          child: Text('Supervisors'),
                        ),
                        DropdownMenuItem(
                          value: UserRoleCategory.operator,
                          child: Text('Operators'),
                        ),
                        DropdownMenuItem(
                          value: UserRoleCategory.qa,
                          child: Text('Quality QA'),
                        ),
                        DropdownMenuItem(
                          value: UserRoleCategory.admin,
                          child: Text('Admins'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() {
                            selectedCategory = val;
                            if (val == UserRoleCategory.supervisor) {
                              selectedRole = 'Plant Shift Lead / Supervisor';
                            } else if (val == UserRoleCategory.qa) {
                              selectedRole = 'Quality Control Inspector';
                            } else if (val == UserRoleCategory.admin) {
                              selectedRole = 'SCADA Systems Admin';
                            } else {
                              selectedRole = 'Senior Press Operator';
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: deptCtrl,
                      decoration: InputDecoration(
                        labelText: 'Department',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lineCtrl,
                      decoration: InputDecoration(
                        labelText: 'Machinery / Station Line',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final email = emailCtrl.text.trim();
                        if (name.isNotEmpty && email.isNotEmpty) {
                          Navigator.of(context).pop();
                          ref.read(userDirectoryProvider.notifier).inviteUser(
                                name: name,
                                email: email,
                                roleTitle: selectedRole,
                                roleCategory: selectedCategory,
                                department: deptCtrl.text.trim(),
                                machineryLine: lineCtrl.text.trim(),
                              );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.stitchPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Send Secure Invitation', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAssignRoleSheet(User user) {
    final titleCtrl = TextEditingController(text: user.displayRole);
    final lineCtrl = TextEditingController(text: user.machineryLine);
    final deptCtrl = TextEditingController(text: user.department);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: bottomInset + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                Text(
                  'DEPARTMENT REASSIGNMENT',
                  style: AppTypography.labelSm.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.name,
                  style: AppTypography.headlineSm.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Role Title',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptCtrl,
                  decoration: InputDecoration(
                    labelText: 'Department',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: lineCtrl,
                  decoration: InputDecoration(
                    labelText: 'Machinery Line / Station',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ref.read(userDirectoryProvider.notifier).assignDepartmentRole(
                          user.id,
                          roleTitle: titleCtrl.text.trim(),
                          department: deptCtrl.text.trim(),
                          machineryLine: lineCtrl.text.trim(),
                        );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stitchPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Update Assignment', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userDirectoryProvider);
    final notifier = ref.read(userDirectoryProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.canvasBackground, // #F8F9FF
      extendBodyBehindAppBar: true,
      appBar: UserDirectoryAppBar(
        onSearchTap: () {
          _searchFocusNode.requestFocus();
        },
        onNotificationsTap: () {
          try {
            context.push('/notifications');
          } catch (_) {
            context.go('/notifications');
          }
        },
        onProfileTap: () {
          notifier.showToast('Logged in as Ahmad Khalil (SCADA Systems Director)');
        },
      ),
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              // Top padding to account for fixed glassmorphic app bar
              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),

              // Command Bar & Breadcrumb
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: UserDirectoryCommandBar(
                    onInviteTap: _openInviteDialog,
                  ),
                ),
              ),

              // Telemetry Metric Strip (3-Column Matrix)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TelemetryMetricStrip(
                    totalTeam: state.totalTeamCount,
                    activeOnShift: state.activeCount,
                    inactiveIdle: state.inactiveCount,
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 12),
              ),

              // Search Input Field
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest, // #FFFFFF
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Filter by name, badge ID, line, or role...',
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
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 10),
              ),

              // Horizontal Filter Pills Track
              SliverToBoxAdapter(
                child: UserFilterPills(
                  activeCategory: state.activeCategory,
                  counts: state.categoryCounts,
                  onCategorySelected: (cat) {
                    notifier.setCategory(cat);
                  },
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 12),
              ),

              // User Roster List or Empty State
              if (state.filteredUsers.isEmpty)
                SliverToBoxAdapter(
                  child: _buildEmptyState(notifier),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final user = state.filteredUsers[index];
                        return UserCard(
                          user: user,
                          onMoreTap: () {
                            OperatorQuickActionsBottomSheet.show(
                              context,
                              user: user,
                              onResetPasswordOtp: () {
                                notifier.issuePasswordResetOtp(user.id);
                              },
                              onAssignRole: () {
                                _openAssignRoleSheet(user);
                              },
                              onSuspendCredentials: () {
                                notifier.suspendUser(user.id);
                              },
                              onReactivate: () {
                                notifier.reactivateUser(user.id);
                              },
                            );
                          },
                          onQuickActionTap: (action) {
                            if (action == 'Edit') {
                              _openAssignRoleSheet(user);
                            } else if (action == 'Review Case') {
                              OperatorQuickActionsBottomSheet.show(
                                context,
                                user: user,
                                onResetPasswordOtp: () => notifier.issuePasswordResetOtp(user.id),
                                onAssignRole: () => _openAssignRoleSheet(user),
                                onSuspendCredentials: () => notifier.suspendUser(user.id),
                                onReactivate: () => notifier.reactivateUser(user.id),
                              );
                            } else {
                              notifier.showToast('$action applied to ${user.name}');
                            }
                          },
                        );
                      },
                      childCount: state.filteredUsers.length,
                    ),
                  ),
                ),
            ],
          ),

          // Floating Notification Toast
          if (state.toastMessage != null)
            Positioned(
              top: 76,
              left: 20,
              right: 20,
              child: Center(
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(9999),
                  color: AppColors.stitchPrimary,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.stitchPrimary,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 16,
                          color: AppColors.stitchSuccess,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            state.toastMessage!,
                            style: AppTypography.labelMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(UserDirectoryNotifier notifier) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_off,
              size: 28,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No users match criteria',
            style: AppTypography.headlineSm.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Double check badge IDs, spelling, or switch the filter category pill above.',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              notifier.resetFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stitchPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Clear Filters',
              style: AppTypography.labelSm.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
