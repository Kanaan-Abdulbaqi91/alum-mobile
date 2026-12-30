import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_error.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/user.dart';
import '../../../data/models/user_permissions_dto.dart';
import '../../../data/repositories/user_repository.dart';

/// Per-user Layer-3 permission override sheet backed by
/// `GET/PATCH /api/users/:id/permissions`, enforcing role ceilings.
class UserPermissionsSheet extends ConsumerStatefulWidget {
  final User user;
  const UserPermissionsSheet({super.key, required this.user});

  static Future<bool?> show(BuildContext context, {required User user}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => UserPermissionsSheet(user: user),
    );
  }

  @override
  ConsumerState<UserPermissionsSheet> createState() => _UserPermissionsSheetState();
}

class _UserPermissionsSheetState extends ConsumerState<UserPermissionsSheet> {
  UserPermissionsResponse? _data;
  Map<String, bool> _draft = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(userRepositoryProvider).getUserPermissions(widget.user.id);
      if (!mounted) return;
      setState(() {
        _data = res;
        _draft = Map<String, bool>.from(res.permissions);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AppApiException.fromError(e).message;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(userRepositoryProvider).updateUserPermissions(widget.user.id, _draft);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppApiException.fromError(e).message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLockedRole = widget.user.role == UserRole.superAdmin;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slate300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Permission Overrides — ${widget.user.name}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              'Role: ${widget.user.displayRole} · Clamped to role ceiling',
              style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(_error!, style: const TextStyle(color: AppColors.errorRed, fontSize: 13)),
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _data == null
                      ? Center(
                          child: ElevatedButton(onPressed: _load, child: const Text('Retry')),
                        )
                      : ListView(
                          children: _buildGroupedFeatureTiles(isLockedRole),
                        ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_saving || _loading || isLockedRole) ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Save Overrides'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildGroupedFeatureTiles(bool isLockedRole) {
    final data = _data!;
    final grouped = <String, List<String>>{};
    for (final permKey in data.permissions.keys) {
      if (permKey.startsWith('calculator:')) continue;
      final feature = permKey.split(':').first;
      grouped.putIfAbsent(feature, () => []).add(permKey);
    }

    return grouped.entries.map((entry) {
      return Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        child: ExpansionTile(
          title: Text(
            entry.key.replaceAll('_', ' ').toUpperCase(),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          children: entry.value.map((key) {
            final action = key.split(':').last;
            final inCeiling = data.ceiling.isEmpty || data.ceiling.contains(key);
            final granted = _draft[key] == true;
            return SwitchListTile(
              dense: true,
              title: Text(action.replaceAll('_', ' ')),
              subtitle: !inCeiling
                  ? const Text('Locked by role ceiling', style: TextStyle(fontSize: 11))
                  : null,
              secondary: !inCeiling
                  ? const Icon(Icons.lock_outline, size: 18, color: AppColors.textMuted)
                  : null,
              value: granted,
              onChanged: (isLockedRole || !inCeiling)
                  ? null
                  : (v) => setState(() => _draft[key] = v),
            );
          }).toList(),
        ),
      );
    }).toList();
  }
}
