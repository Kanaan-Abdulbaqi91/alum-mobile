import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/global_confirmation_bottom_sheet.dart';
import 'presentation/settings_providers.dart';
import 'presentation/tabs/account_tab.dart';
import 'presentation/tabs/alerts_tab.dart';
import 'presentation/tabs/billing_tab.dart';
import 'presentation/tabs/company_tab.dart';
import 'presentation/tabs/machinery_tab.dart';
import 'presentation/tabs/security_tab.dart';
import 'presentation/widgets/settings_header.dart';
import 'presentation/widgets/settings_sticky_bar.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  final String? initialTab;
  const SettingsScreen({super.key, this.initialTab});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    final tabKey = widget.initialTab?.trim().toLowerCase();
    if (tabKey != null && tabKey.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final t in SettingsTab.values) {
          if (t.name == tabKey) {
            ref.read(settingsTabProvider.notifier).selectTab(t);
            break;
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(settingsControllerProvider);
    final selectedTab = ref.watch(settingsTabProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return PopScope(
      canPop: !state.isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final confirmation = await showGlobalConfirmationBottomSheet(
          context,
          title: 'Discard changes?',
          message: 'Your unsaved changes will be lost.',
          confirmLabel: 'Discard',
          cancelLabel: 'Keep editing',
          severity: ConfirmationSeverity.warning,
          icon: Icons.restore_rounded,
        );

        if (confirmation?.confirmed == true && context.mounted) {
          controller.discard();
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvasLight,
        body: Column(
          children: [
            const SettingsHeader(),
            Expanded(
              child: state.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandPrimary,
                      ),
                    )
                  : _buildActiveTab(selectedTab),
            ),
          ],
        ),
        bottomNavigationBar: const SettingsStickyBar(),
      ),
    );
  }

  Widget _buildActiveTab(SettingsTab tab) {
    switch (tab) {
      case SettingsTab.company:
        return const CompanyTab();
      case SettingsTab.account:
        return const AccountTab();
      case SettingsTab.security:
        return const SecurityTab();
      case SettingsTab.alerts:
        return const AlertsTab();
      case SettingsTab.machinery:
        return const MachineryTab();
      case SettingsTab.billing:
        return const BillingTab();
    }
  }
}
