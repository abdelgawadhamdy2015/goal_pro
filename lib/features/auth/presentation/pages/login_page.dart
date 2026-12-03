import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import '../../../../core/error/failure.dart';
import '../../../../design_system/design_system.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identity = TextEditingController();
  final _password = TextEditingController();
  final _identityFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _localAuth = LocalAuthentication();

  bool _passwordVisible = false;
  bool _biometricAvailable = false;
  bool _checkingBiometrics = true;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    var available = false;
    try {
      available = await _localAuth.isDeviceSupported() &&
          (await _localAuth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      available = false;
    } catch (_) {
      available = false;
    }
    if (mounted) {
      setState(() {
        _biometricAvailable = available;
        _checkingBiometrics = false;
      });
    }
  }

  @override
  void dispose() {
    _identity.dispose();
    _password.dispose();
    _identityFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
          AuthLoginRequested(
            phone: _identity.text.trim(),
            password: _password.text,
          ),
        );
  }

  Future<void> _biometricLogin() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'login.biometric_reason'.tr(),
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (!mounted || !authenticated) return;
      context.read<AuthBloc>().add(const AuthBootstrapRequested());
    } on PlatformException {
      if (!mounted) return;
      _showMessage('login.biometric_unavailable'.tr());
    } catch (_) {
      if (!mounted) return;
      _showMessage('login.biometric_unavailable'.tr());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _toggleLocale() {
    final next = context.locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    context.setLocale(next);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.pearl,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.failure != current.failure,
          listener: (context, state) {
            final failure = state.failure;
            if (failure != null &&
                failure.type != FailureType.unauthorized &&
                failure.type != FailureType.rateLimited) {
              _showMessage(failure.localizedMessage);
            }
          },
          builder: (context, state) {
            final isLoading = state.status == AuthStatus.loading;
            final failure = state.failure;
            final invalidCredentials =
                failure?.type == FailureType.unauthorized;
            final rateLimited = failure?.type == FailureType.rateLimited;

            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LoginHero(
                        isArabic: isArabic,
                        onLocaleTap: _toggleLocale,
                      ),
                      Transform.translate(
                        offset: const Offset(0, -20),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Container(
                            padding: const EdgeInsetsDirectional.all(
                              AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.lightBorder,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.obsidian.withAlpha(18),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                children: [
                                  if (invalidCredentials)
                                    const _AuthAlert(
                                      isError: true,
                                      messageKey:
                                          'login.invalid_credentials',
                                    ),
                                  if (rateLimited) ...[
                                    const _AuthAlert(
                                      isError: false,
                                      messageKey: 'login.rate_limited',
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                  ],
                                  Text(
                                    'login.identity'.tr(),
                                    style: textTheme.labelLarge?.copyWith(
                                      color: AppColors.slate600,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  TextFormField(
                                    controller: _identity,
                                    style: const TextStyle(color: AppColors.ink),
                                    focusNode: _identityFocus,
                                    enabled: !isLoading,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    onFieldSubmitted: (_) =>
                                        _passwordFocus.requestFocus(),
                                    autofillHints: const [
                                      AutofillHints.username,
                                    ],
                                    decoration: InputDecoration(
                                      hintText: 'login.identity_hint'.tr(),
                                      prefixIcon: const Icon(
                                        Icons.person_outline_rounded,
                                        color: AppColors.slate500,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      hintStyle: const TextStyle(color: AppColors.slate400),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                        borderSide: const BorderSide(color: AppColors.lightBorderStrong),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                        borderSide: const BorderSide(color: AppColors.pitchEmerald, width: 1.5),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'login.identity_required'.tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'login.password'.tr(),
                                          style: textTheme.labelLarge?.copyWith(
                                            color: AppColors.slate600,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: isLoading
                                            ? null
                                            : () => _showMessage(
                                                  'login.forgot_coming_soon'
                                                      .tr(),
                                                ),
                                        style: TextButton.styleFrom(
                                          minimumSize: const Size(0, 36),
                                          padding:
                                              const EdgeInsetsDirectional.only(
                                            start: AppSpacing.sm,
                                          ),
                                        ),
                                        child: Text(
                                          'login.forgot_password'.tr(),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextFormField(
                                    controller: _password,
                                    style: const TextStyle(color: AppColors.ink),
                                    focusNode: _passwordFocus,
                                    enabled: !isLoading,
                                    obscureText: !_passwordVisible,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
                                    autofillHints: const [
                                      AutofillHints.password,
                                    ],
                                    decoration: InputDecoration(
                                      hintText: 'login.password_hint'.tr(),
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppColors.slate500,
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      hintStyle: const TextStyle(color: AppColors.slate400),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                        borderSide: const BorderSide(color: AppColors.lightBorderStrong),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(AppRadius.md),
                                        borderSide: const BorderSide(color: AppColors.pitchEmerald, width: 1.5),
                                      ),
                                      suffixIcon: IconButton(
                                        tooltip: _passwordVisible
                                            ? 'login.hide_password'.tr()
                                            : 'login.show_password'.tr(),
                                        onPressed: () => setState(() =>
                                            _passwordVisible = !_passwordVisible),
                                        icon: Icon(
                                          _passwordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                        ),
                                      ),
                                    ),
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'login.password_required'.tr();
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  GoalProButton(
                                    label: 'login.submit'.tr(),
                                    onPressed: isLoading ? null : _submit,
                                    isLoading: isLoading,
                                  ),
                                  if (_checkingBiometrics ||
                                      _biometricAvailable) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    OutlinedButton.icon(
                                      onPressed: isLoading ||
                                              _checkingBiometrics
                                          ? null
                                          : _biometricLogin,
                                      icon: const Icon(
                                        Icons.fingerprint_rounded,
                                        color: AppColors.successText,
                                        size: 22,
                                      ),
                                      label: Text(
                                        'login.biometric'.tr(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(52),
                                        foregroundColor: AppColors.ink,
                                        backgroundColor: AppColors.pearl,
                                        side: const BorderSide(
                                          color: AppColors.lightBorder,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.xl,
                        ),
                        child: Center(
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'login.footer'.tr(),
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.slate500,
                                ),
                              ),
                              TextButton(
                                onPressed: () => context
                                    .push('/register'),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 36),
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                    horizontal: AppSpacing.xs,
                                  ),
                                ),
                                child: Text(
                                  'login.request_trial'.tr(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({
    required this.isArabic,
    required this.onLocaleTap,
  });

  final bool isArabic;
  final VoidCallback onLocaleTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: 238,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  AppColors.obsidian,
                  Color(0xFF061B20),
                  AppColors.obsidian,
                ],
              ),
            ),
          ),
          const PositionedDirectional(
            top: -70,
            end: -45,
            child: SizedBox(
              width: 230,
              height: 230,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Color(0x6600DC82),
                      Color(0x2200DC82),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 16,
            start: AppSpacing.lg,
            end: AppSpacing.lg,
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: AppColors.electricMint,
                  size: 26,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Goal',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                Text(
                  'Pro',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.electricMint,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onLocaleTap,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withAlpha(20),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    minimumSize: const Size(0, 38),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(isArabic ? 'English' : 'العربية'),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: AppSpacing.lg,
            end: AppSpacing.lg,
            bottom: 44,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'login.welcome'.tr(),
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    height: 1.12,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'login.hero_subtitle'.tr(),
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthAlert extends StatelessWidget {
  const _AuthAlert({
    required this.isError,
    required this.messageKey,
  });

  final bool isError;
  final String messageKey;

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.error : AppColors.warningText;
    final background =
        isError ? AppColors.errorBg : AppColors.warningBg;
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: color.withAlpha(70),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError
                ? Icons.warning_amber_rounded
                : Icons.timer_outlined,
            color: color,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              messageKey.tr(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
