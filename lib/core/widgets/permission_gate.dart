import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/rbac.dart';

/// Declarative RBAC & tenant feature-flag visibility wrapper.
/// Hides unauthorized UI controls cleanly (or renders [fallback]).
class PermissionGate extends ConsumerWidget {
  final String? permission;
  final List<String>? anyOf;
  final List<String>? allOf;
  final bool superAdminOnly;
  final bool adminOrAboveOnly;
  final String? featureFlag;
  final Widget child;
  final Widget fallback;

  const PermissionGate({
    super.key,
    this.permission,
    this.anyOf,
    this.allOf,
    this.superAdminOnly = false,
    this.adminOrAboveOnly = false,
    this.featureFlag,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rbac = ref.watch(rbacProvider);
    if (!_isAllowed(rbac)) {
      return fallback;
    }
    return child;
  }

  bool _isAllowed(RbacEvaluator rbac) {
    if (!rbac.isAuthenticated) return false;
    if (superAdminOnly && !rbac.isSuperAdmin) return false;
    if (adminOrAboveOnly && !rbac.isAdminOrAbove) return false;
    if (featureFlag != null && !rbac.hasFeatureFlag(featureFlag!)) return false;
    if (permission != null && !rbac.can(permission!)) return false;
    if (anyOf != null && anyOf!.isNotEmpty && !rbac.canAny(anyOf!)) return false;
    if (allOf != null && allOf!.isNotEmpty && !rbac.canAll(allOf!)) return false;
    return true;
  }
}
