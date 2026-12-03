import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_pro/core/di/injection.dart';
import 'package:goal_pro/core/router/app_router.dart';
import 'package:goal_pro/design_system/components/goalpro_button.dart';
import 'package:goal_pro/design_system/components/goalpro_input.dart';
import 'package:goal_pro/design_system/theme/app_theme.dart';
import 'package:goal_pro/design_system/tokens/app_colors.dart';
import 'package:goal_pro/design_system/tokens/app_spacing.dart';
import 'package:goal_pro/features/auth/application/me_notifier.dart';
import 'package:goal_pro/features/auth/data/auth_repository.dart';
import 'package:goal_pro/features/auth/domain/egypt_phone.dart';
import 'package:goal_pro/features/auth/domain/password_strength.dart';
import 'package:goal_pro/features/auth/presentation/bloc/register_bloc.dart';
import 'package:goal_pro/features/auth/presentation/widgets/auth_alert.dart';
import 'package:goal_pro/features/auth/presentation/widgets/otp_sheet.dart';
import 'package:goal_pro/features/auth/presentation/widgets/password_strength_meter.dart';
import 'package:goal_pro/features/splash/presentation/widgets/goalpro_logo.dart';

const _playerRanges = ['1 – 75', '75 – 250', '250 – 500', '500+'];

/// Academy owner registration (GT-110). Route: /register
class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RegisterCubit(getIt<AuthRepository>()),
    child: const _RegisterView(),
  );
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _academy = TextEditingController();
  final _city = TextEditingController();
  final _password = TextEditingController();
  String _players = _playerRanges[1];
  bool _terms = false;
  bool _termsError = false;

  @override
  void initState() {
    super.initState();
    // Live phone check-mark + password meter.
    _phone.addListener(_refresh);
    _password.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _phone, _academy, _city, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final cubit = context.read<RegisterCubit>();
    if (cubit.state.busy) return; // prevents duplicate submissions
    final valid = _formKey.currentState!.validate();
    setState(() => _termsError = !_terms);
    if (!valid || !_terms) return;
    cubit.start(
      RegisterDraft(
        name: _name.text.trim(),
        phone: EgyptPhone.normalize(_phone.text)!,
        password: _password.text,
        locale: context.locale.languageCode,
        academyName: _academy.text.trim(),
        city: _city.text.trim(),
        playersRange: _players,
      ),
    );
  }

  void _openOtp(BuildContext ctx) {
    final cubit = ctx.read<RegisterCubit>();
    showModalBottomSheet<void>(
      context: ctx,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: OtpSheet(phone: cubit.draft?.phone ?? ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: AppTheme.light(isArabic: isAr),
        child: Builder(
          builder: (context) => BlocListener<RegisterCubit, RegisterState>(
            listenWhen: (p, c) =>
                (!p.otpSent && c.otpSent) || (!p.done && c.done),
            listener: (ctx, s) {
              if (s.done) {
                // Token is stored; hydrate /me -> router redirects to /home.
                unawaited(getIt<MeNotifier>().hydrate());
              } else {
                _openOtp(ctx);
              }
            },
            child: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [const _Header(), _buildForm(context)],
                      ),
                    ),
                  ),
                  _buildBottomBar(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const gap = SizedBox(height: AppSpacing.md);
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: BlocBuilder<RegisterCubit, RegisterState>(
          buildWhen: (p, c) => p.failure != c.failure,
          builder: (context, s) {
            final f = s.failure;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GoalProInput(
                  label: 'register.full_name'.tr(),
                  controller: _name,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  errorText: f?.fieldError('name'),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'register.name_required'.tr()
                      : null,
                ),
                gap,
                GoalProInput(
                  label: 'register.phone'.tr(),
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  isValid: EgyptPhone.isValid(_phone.text),
                  errorText: f?.fieldError('phone'),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]')),
                    LengthLimitingTextInputFormatter(17),
                  ],
                  onChanged: (_) =>
                      context.read<RegisterCubit>().clearFailure(),
                  validator: (v) => EgyptPhone.isValid(v ?? '')
                      ? null
                      : 'register.phone_invalid'.tr(),
                ),
                gap,
                GoalProInput(
                  label: 'register.academy_name'.tr(),
                  controller: _academy,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'register.academy_required'.tr()
                      : null,
                ),
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GoalProInput(
                        label: 'register.city'.tr(),
                        controller: _city,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'register.city_required'.tr()
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _LabeledDropdown(
                        label: 'register.players'.tr(),
                        value: _players,
                        items: _playerRanges,
                        onChanged: (v) => setState(() => _players = v),
                      ),
                    ),
                  ],
                ),
                gap,
                GoalProInput(
                  label: 'register.password'.tr(),
                  controller: _password,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  errorText: f?.fieldError('password'),
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      PasswordStrength.evaluate(v ?? '').isAcceptable
                      ? null
                      : 'register.password_weak'.tr(),
                ),
                const SizedBox(height: AppSpacing.sm),
                PasswordStrengthMeter(
                  strength: PasswordStrength.evaluate(_password.text),
                ),
                const SizedBox(height: AppSpacing.sm),
                CheckboxListTile(
                  value: _terms,
                  onChanged: (v) => setState(() {
                    _terms = v ?? false;
                    _termsError = false;
                  }),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text('register.terms'.tr(), style: t.bodySmall),
                  subtitle: _termsError
                      ? Text(
                          'register.terms_required'.tr(),
                          style: t.bodySmall?.copyWith(color: AppColors.error),
                        )
                      : null,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: SafeArea(
        top: false,
        child: BlocBuilder<RegisterCubit, RegisterState>(
          builder: (context, s) {
            final f = s.failure;
            Widget? alert;
            if (f != null) {
              if (f.isDuplicatePhone) {
                alert = AuthAlert(
                  title: 'register.duplicate_title'.tr(),
                  message: 'register.duplicate_message'.tr(
                    namedArgs: {'phone': EgyptPhone.display(_phone.text)},
                  ),
                  actionLabel: 'register.sign_in'.tr(),
                  onAction: () => context.go(AppRoutes.login),
                );
              } else {
                alert = AuthAlert(
                  message: (f.message?.isNotEmpty ?? false)
                      ? f.message!
                      : f.localizedMessage,
                );
              }
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (alert != null) ...[
                  alert,
                  const SizedBox(height: AppSpacing.md),
                ],
                GoalProButton(
                  label: 'register.submit'.tr(),
                  onPressed: _submit,
                  isLoading: s.sendingOtp,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      color: AppColors.obsidian,
      child: Stack(
        children: [
          Positioned(
            left: MediaQuery.sizeOf(context).width / 4,
            width: 100,
            child: ClipRect(child: Image.asset('assets/register.png')),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.lg,
              MediaQuery.paddingOf(context).top + AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const GoalProLogo(size: 28),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.electricMint,
                      ),
                      child: Text('register.login'.tr()),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'register.title'.tr(),
                  style: t.headlineSmall?.copyWith(
                    color: AppColors.pearl,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'register.subtitle'.tr(),
                  style: t.bodyMedium?.copyWith(color: AppColors.slate400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledDropdown extends StatelessWidget {
  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          items: [
            for (final i in items)
              DropdownMenuItem(
                value: i,
                child: Text(i, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}
