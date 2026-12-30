import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../auth/auth_provider.dart';
import '../auth/rbac.dart';
import '../theme/app_colors.dart';

/// Reusable Access Restricted / 403 view for both full-screen `/access-denied`
/// redirects and inline screen-level 403 responses.
class ForbiddenStateView extends ConsumerStatefulWidget {
  final String? title;
  final String? message;
  final VoidCallback? onAccessRestored;

  const ForbiddenStateView({
    super.key,
    this.title,
    this.message,
    this.onAccessRestored,
  });

  @override
  ConsumerState<ForbiddenStateView> createState() => _ForbiddenStateViewState();
}

class _ForbiddenStateViewState extends ConsumerState<ForbiddenStateView> {
  bool _refreshing = false;

  Future<void> _handleRefreshPermissions() async {
    setState(() => _refreshing = true);
    final ok = await ref.read(authProvider.notifier).refreshPermissions(force: true);
    if (!mounted) return;
    setState(() => _refreshing = false);

    if (ok && widget.onAccessRestored != null) {
      widget.onAccessRestored!();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Permissions refreshed — access is still restricted for your role.'
              : 'Could not refresh permissions. Please check your connection.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final defaultHome = ref.watch(defaultHomeRouteProvider);
    final roleLabel = user?.displayRole ?? 'Current Role';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.gpp_maybe_outlined,
                  size: 38,
                  color: Color(0xFFD97706),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.title ?? 'Access Restricted',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.message ??
                    'Your current role ($roleLabel) does not have permission to view this section. If your administrator recently updated your access, refresh your permissions below.',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textMuted,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _refreshing ? null : _handleRefreshPermissions,
                  icon: _refreshing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(_refreshing ? 'Refreshing...' : 'Refresh Permissions'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go(defaultHome),
                  child: const Text('Go to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Access Restricted'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const SafeArea(child: ForbiddenStateView()),
    );
  }
}

class RouteNotFoundScreen extends ConsumerWidget {
  final String? location;
  const RouteNotFoundScreen({super.key, this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final defaultHome = ref.watch(defaultHomeRouteProvider);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off_outlined, size: 56, color: AppColors.textMuted),
                const SizedBox(height: 16),
                const Text(
                  'Page Not Found',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text),
                ),
                const SizedBox(height: 8),
                Text(
                  location != null
                      ? 'The requested path "$location" could not be found.'
                      : 'The requested page could not be found.',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go(defaultHome),
                  child: const Text('Go to Home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
