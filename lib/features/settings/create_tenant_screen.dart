import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:albar_mobile/l10n/app_localizations.dart';
import '../../core/network/api_error.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/tenant_repository.dart';
import '../tenants/presentation/tenants_provider.dart';

class CreateTenantScreen extends ConsumerStatefulWidget {
  const CreateTenantScreen({super.key});

  @override
  ConsumerState<CreateTenantScreen> createState() => _CreateTenantScreenState();
}

class _CreateTenantScreenState extends ConsumerState<CreateTenantScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _tenantNameController;
  late TextEditingController _tenantSlugController;
  late TextEditingController _adminNameController;
  late TextEditingController _adminEmailController;

  bool _slugEditedManually = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tenantNameController = TextEditingController();
    _tenantSlugController = TextEditingController();
    _adminNameController = TextEditingController();
    _adminEmailController = TextEditingController();

    _tenantNameController.addListener(_updateSlug);
  }

  void _updateSlug() {
    if (_slugEditedManually) return;
    final name = _tenantNameController.text;
    final slug = name
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9-]'), '');
    if (_tenantSlugController.text != slug) {
      _tenantSlugController.value = _tenantSlugController.value.copyWith(
        text: slug,
        selection: TextSelection.collapsed(offset: slug.length),
      );
    }
  }

  @override
  void dispose() {
    _tenantNameController.removeListener(_updateSlug);
    _tenantNameController.dispose();
    _tenantSlugController.dispose();
    _adminNameController.dispose();
    _adminEmailController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      await ref.read(tenantRepositoryProvider).createTenant(
            tenantName: _tenantNameController.text,
            tenantSlug: _tenantSlugController.text,
            adminName: _adminNameController.text,
            adminEmail: _adminEmailController.text,
          );
      ref.invalidate(tenantsListProvider);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.workspaceCreatedSuccessfully),
          backgroundColor: const Color(0xFF059669),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } catch (e) {
      final apiErr = AppApiException.fromError(e);
      if (!mounted) return;
      setState(() => _errorMessage = apiErr.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(l10n.createWorkspace, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.setupTenantDesc,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _tenantNameController,
                  decoration: InputDecoration(labelText: l10n.companyName, hintText: 'Acme Corp'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tenantSlugController,
                  onChanged: (_) => _slugEditedManually = true,
                  decoration: InputDecoration(labelText: l10n.workspaceId, hintText: 'acme-corp'),
                  validator: (value) {
                    final slug = (value ?? '').trim();
                    if (slug.isEmpty) return 'Required';
                    if (!RegExp(r'^[a-z0-9][a-z0-9-]{1,62}$').hasMatch(slug)) {
                      return 'Use lowercase letters, numbers, and hyphens (2–63 chars)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _adminNameController,
                  decoration: InputDecoration(labelText: l10n.adminFullName, hintText: 'John Admin'),
                  validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _adminEmailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.adminEmail, hintText: 'admin@acme.com'),
                  validator: (value) {
                    final email = (value ?? '').trim();
                    if (email.isEmpty) return 'Required';
                    if (!email.contains('@') || !email.contains('.')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleCreate,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(l10n.createWorkspace),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
