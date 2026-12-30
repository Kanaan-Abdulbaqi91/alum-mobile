import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/tenant_models.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/tenant_repository.dart';

final tenantsListProvider =
    AsyncNotifierProvider<TenantsListNotifier, List<TenantSummary>>(TenantsListNotifier.new);

class TenantsListNotifier extends AsyncNotifier<List<TenantSummary>> {
  TenantRepository get _repo => ref.read(tenantRepositoryProvider);

  @override
  Future<List<TenantSummary>> build() async {
    return _repo.getTenants();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repo.getTenants());
  }

  Future<void> toggleActive(String tenantId, bool nextActive) async {
    final updated = await _repo.toggleTenantActive(tenantId, nextActive);
    final current = state.value ?? const <TenantSummary>[];
    state = AsyncValue.data(
      current.map((t) => t.id == tenantId ? updated : t).toList(),
    );
  }
}

class TenantDetailBundle {
  final TenantDetail tenant;
  final List<User> users;
  final List<TenantInvitation> invitations;
  final List<TenantFeatureFlag> features;

  const TenantDetailBundle({
    required this.tenant,
    required this.users,
    required this.invitations,
    required this.features,
  });
}

final tenantDetailProvider =
    FutureProvider.autoDispose.family<TenantDetailBundle, String>((ref, tenantId) async {
  final repo = ref.watch(tenantRepositoryProvider);
  final results = await Future.wait([
    repo.getTenantDetail(tenantId),
    repo.getTenantUsers(tenantId),
    repo.getTenantInvitations(tenantId),
    repo.getTenantFeatures(tenantId),
  ]);
  return TenantDetailBundle(
    tenant: results[0] as TenantDetail,
    users: results[1] as List<User>,
    invitations: results[2] as List<TenantInvitation>,
    features: results[3] as List<TenantFeatureFlag>,
  );
});
