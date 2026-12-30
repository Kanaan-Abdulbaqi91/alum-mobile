import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../navigation/app_drawer.dart';
import '../../navigation/navigation_config.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(bottomNavItemsProvider);
    final currentUri = GoRouterState.of(context).uri.path;

    // Resolve active destination index safely against visible items
    int selectedIndex = items.indexWhere((item) {
      if (item.shellBranchIndex != null && item.shellBranchIndex == navigationShell.currentIndex) {
        if (items.where((i) => i.shellBranchIndex == item.shellBranchIndex).length > 1) {
          return currentUri.startsWith(item.route);
        }
        return true;
      }
      return currentUri.startsWith(item.route);
    });
    if (selectedIndex < 0) selectedIndex = 0;

    return Scaffold(
      drawer: const AppDrawer(),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (idx) {
          final target = items[idx];
          if (target.shellBranchIndex != null &&
              items.where((i) => i.shellBranchIndex == target.shellBranchIndex).length == 1) {
            navigationShell.goBranch(
              target.shellBranchIndex!,
              initialLocation: target.shellBranchIndex == navigationShell.currentIndex,
            );
          } else {
            context.go(target.route);
          }
        },
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
