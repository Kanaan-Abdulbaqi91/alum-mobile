import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/auth/auth_provider.dart';
import '../../core/auth/biometric_service.dart';
import '../../core/auth/rbac.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final bool passwordSet;
  const LoginScreen({super.key, this.passwordSet = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  bool _obscurePassword = true;
  bool _rememberDevice = true;
  String? _localValidationError;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRememberedEmail();
    });
  }

  Future<void> _loadRememberedEmail() async {
    final email = await ref.read(authProvider.notifier).getRememberedEmail();
    if (email != null && mounted) {
      setState(() {
        _emailController.text = email;
        _rememberDevice = true;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _localValidationError = null);
    ref.read(authProvider.notifier).clearError();

    final l10n = AppLocalizations.of(context)!;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Client-Side Validation
    if (email.isEmpty) {
      setState(() => _localValidationError = l10n.emptyEmailError);
      return;
    }

    final emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,10}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _localValidationError = l10n.invalidEmailError);
      return;
    }

    if (password.isEmpty) {
      setState(() => _localValidationError = l10n.emptyPasswordError);
      return;
    }

    if (password.length < 8) {
      setState(() => _localValidationError = 'Password must be at least 8 characters.');
      return;
    }

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    final success = await ref.read(authProvider.notifier).login(
      email,
      password,
      rememberDevice: _rememberDevice,
    );

    if (success && mounted) {
      context.go(ref.read(defaultHomeRouteProvider));
    }
  }

  Future<void> _handleBiometricAuth() async {
    final biometricService = ref.read(biometricServiceProvider);
    final canAuth = await biometricService.canAuthenticate();

    if (!canAuth) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric authentication is not supported or not enrolled on this device.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final authenticated = await biometricService.authenticate(
      localizedReason: 'Authenticate to access Alum Pro',
    );

    if (authenticated && mounted) {
      final success = await ref.read(authProvider.notifier).loginWithBiometrics();
      if (success && mounted) {
        context.go(ref.read(defaultHomeRouteProvider));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric verification passed. Sign in with password once to link your session.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _handleForgot() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.help_outline_rounded, color: AppColors.brandPrimary),
            const SizedBox(width: 8),
            Text(
              'Password Assistance',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          'Please contact your Plant IT Operations or Enterprise administrator to reset your corporate access credentials.',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.slate700, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Understood',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.brandPrimary),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSso() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.brandContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.domain_rounded, color: AppColors.brandPrimary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Corporate SSO (SAML / Okta)',
                    style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Enterprise identity integration directs you to your corporate Identity Provider portal to authorize with your unified credentials.',
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.slate600, height: 1.4),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Launch Enterprise Portal',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectTestRole(String email) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = 'Extrusion#2026Master';
      _localValidationError = null;
    });
    ref.read(authProvider.notifier).clearError();
  }

  TextStyle _getTextStyle({
    required BuildContext context,
    required double fontSize,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? letterSpacing,
    double? height,
    bool isMonospace = false,
  }) {
    final languageCode = Localizations.localeOf(context).languageCode;
    if (isMonospace) {
      return GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
    if (languageCode == 'ar') {
      return GoogleFonts.cairo(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
    return GoogleFonts.inter(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = ref.watch(localeProvider).languageCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final activeError = _localValidationError ?? authState.error;

    return Scaffold(
      backgroundColor: AppColors.canvasLight,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // ----------------------------------------------------
                          // A. Mobile Top Navigation Header
                          // ----------------------------------------------------
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left Telemetry Indicator
                              Expanded(
                                child: Row(
                                  children: [
                                    FadeTransition(
                                      opacity: _pulseAnimation,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.telemetryGreen,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0x6610B981),
                                              blurRadius: 4,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        l10n.plantOnlineStatus,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.jetBrainsMono(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.slate500,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Right Language Switcher Capsule
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppColors.slate200),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0A000000),
                                      blurRadius: 4,
                                      offset: Offset(0, 1),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(2),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildLanguageTab('en', 'EN', currentLocale),
                                    _buildLanguageTab('ar', 'العربية', currentLocale),
                                    _buildLanguageTab('he', 'עברית', currentLocale),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const Spacer(),

                          // ----------------------------------------------------
                          // B. Brand Identity & Welcome Header
                          // ----------------------------------------------------
                          Center(
                            child: Column(
                              children: [
                                // Brand Logo Mark from Alum Store
                                Container(
                                  width: 84,
                                  height: 84,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: AppColors.slate200,
                                      width: 1.2,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x150051D5),
                                        blurRadius: 20,
                                        offset: Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: Image.asset(
                                    'assets/images/logo-mark.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Primary Title
                                Text(
                                  l10n.loginWelcomeBack,
                                  textAlign: TextAlign.center,
                                  style: _getTextStyle(
                                    context: context,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.slate900,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Subtitle
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 320),
                                  child: Text(
                                    l10n.loginDescription,
                                    textAlign: TextAlign.center,
                                    style: _getTextStyle(
                                      context: context,
                                      fontSize: 12.5,
                                      color: AppColors.slate500,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),

                                // Version Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.versionPillBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.versionPillBorder),
                                  ),
                                  child: Text(
                                    l10n.versionBadge,
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.versionPillText,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ----------------------------------------------------
                          // C. Authentication Form Elements
                          // ----------------------------------------------------
                          Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Dynamic Security Error Banner
                                if (activeError != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorBg,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.errorBorder),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          color: AppColors.errorRed,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            activeError,
                                            style: _getTextStyle(
                                              context: context,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.errorRed,
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            setState(() => _localValidationError = null);
                                            ref.read(authProvider.notifier).clearError();
                                          },
                                          child: const Icon(
                                            Icons.close_rounded,
                                            color: AppColors.errorRed,
                                            size: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Success / Session Info Banners
                                if (widget.passwordSet) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFA7F3D0)),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.check_circle_outline_rounded, color: Color(0xFF059669), size: 18),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Password set successfully. You can now sign in.',
                                            style: TextStyle(color: Color(0xFF065F46), fontSize: 12.5, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (authState.infoBanner != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFFDE68A)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 18),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            authState.infoBanner!,
                                            style: const TextStyle(color: Color(0xFF92400E), fontSize: 12.5, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => ref.read(authProvider.notifier).clearInfoBanner(),
                                          child: const Icon(Icons.close_rounded, color: Color(0xFFD97706), size: 16),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Corporate Email Field
                                Text(
                                  l10n.corporateEmail,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.8,
                                    color: AppColors.slate700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 48,
                                  child: TextField(
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 13.5,
                                      color: AppColors.slate900,
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      hintText: l10n.corporateEmailHint,
                                      hintStyle: GoogleFonts.jetBrainsMono(
                                        fontSize: 13.5,
                                        color: AppColors.slate400,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.mail_outline_rounded,
                                        color: AppColors.slate400,
                                        size: 20,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.slate300),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.slate300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.brandPrimary, width: 2),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 14),

                                // Enterprise Password Field
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      l10n.passwordLabel,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                        color: AppColors.slate700,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _handleForgot,
                                      child: Text(
                                        l10n.forgotPassword,
                                        style: _getTextStyle(
                                          context: context,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.brandPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                SizedBox(
                                  height: 48,
                                  child: TextField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _handleLogin(),
                                    style: GoogleFonts.jetBrainsMono(
                                      fontSize: 13.5,
                                      letterSpacing: _obscurePassword ? 2.0 : 0.5,
                                      color: AppColors.slate900,
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.white,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppColors.slate400,
                                        size: 20,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AppColors.slate400,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() => _obscurePassword = !_obscurePassword);
                                        },
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.slate300),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.slate300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: AppColors.brandPrimary, width: 2),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Remember Device & Security Level Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() => _rememberDevice = !_rememberDevice);
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: Checkbox(
                                                value: _rememberDevice,
                                                activeColor: AppColors.brandPrimary,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                onChanged: (v) {
                                                  setState(() => _rememberDevice = v ?? true);
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                l10n.rememberThisDevice,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: _getTextStyle(
                                                  context: context,
                                                  fontSize: 12,
                                                  color: AppColors.slate600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.tlsVersion,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.slate400,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // ----------------------------------------------------
                                // D. Action Triggers
                                // ----------------------------------------------------
                                // Primary "Sign In" Button
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: authState.isLoading ? null : _handleLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.brandPrimary,
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor: AppColors.slate300,
                                      elevation: 2,
                                      shadowColor: AppColors.brandPrimary.withValues(alpha: 0.35),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: authState.isLoading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  l10n.signInButton,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: _getTextStyle(
                                                    context: context,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Transform.scale(
                                                scaleX: isRtl ? -1 : 1,
                                                child: const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 18,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                // Biometric Authentication Button
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: _handleBiometricAuth,
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      side: const BorderSide(color: AppColors.slate300),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.fingerprint_rounded,
                                          color: AppColors.brandPrimary,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            l10n.useBiometrics,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: _getTextStyle(
                                              context: context,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.slate800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 6),

                                // Corporate SSO Option
                                Center(
                                  child: TextButton.icon(
                                    onPressed: _handleSso,
                                    icon: const Icon(
                                      Icons.domain_outlined,
                                      size: 16,
                                      color: AppColors.slate600,
                                    ),
                                    label: Text(
                                      l10n.corporateSso,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 11.5,
                                        color: AppColors.slate600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // ----------------------------------------------------
                          // E. Developer & QA Role Switcher (Dev Productivity)
                          // ----------------------------------------------------
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                            decoration: BoxDecoration(
                              color: AppColors.slate100.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.slate200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.quickSwitchRoles,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.slate500,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    _buildRoleChip(
                                      title: l10n.roleAdmin,
                                      email: 'admin@albar.test',
                                    ),
                                    _buildRoleChip(
                                      title: l10n.roleProcurement,
                                      email: 'rami@marda.com',
                                    ),
                                    _buildRoleChip(
                                      title: l10n.rolePlantQc,
                                      email: 'bahaa@marda.com',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // ----------------------------------------------------
                          // F. Security Footer
                          // ----------------------------------------------------
                          Padding(
                            padding: const EdgeInsets.only(top: 14.0, bottom: 4.0),
                            child: Text(
                              l10n.securityFooter,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 10,
                                color: AppColors.slate400,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip({
    required String title,
    required String email,
  }) {
    return InkWell(
      onTap: () => _selectTestRole(email),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.slate300),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          title,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: AppColors.slate700,
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageTab(String code, String label, String currentLocale) {
    final isSelected = currentLocale == code;
    return GestureDetector(
      onTap: () => ref.read(localeProvider.notifier).setLocale(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.slate900 : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            color: isSelected ? Colors.white : AppColors.slate600,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
