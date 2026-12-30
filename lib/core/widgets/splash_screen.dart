import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_provider.dart';
import '../theme/app_colors.dart';

/// Shown during initial session hydration (`AuthStatus.initializing`) or when
/// a transient network error prevents verifying a saved token (`hydrationError`).
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isError = authState.status == AuthStatus.hydrationError;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.slate200, width: 1.2),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x180051D5),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/images/logo-mark.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                if (!isError) ...[
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.6),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Restoring workspace session...',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                ] else ...[
                  const Text(
                    'Unable to Reach Server',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    authState.error ??
                        'Check your network connection and retry restoring your session.',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => ref.read(authProvider.notifier).retryHydration(),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry Connection'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => ref.read(authProvider.notifier).logout(),
                    child: const Text('Sign Out'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
