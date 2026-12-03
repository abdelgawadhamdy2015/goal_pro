import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_pro/core/di/injection.dart';
import 'package:goal_pro/core/router/app_router.dart';
import 'package:goal_pro/design_system/components/goalpro_button.dart';
import 'package:goal_pro/design_system/components/goalpro_input.dart';
import 'package:goal_pro/design_system/components/shimmer_skeleton.dart';
import 'package:goal_pro/design_system/components/state_views.dart';
import 'package:goal_pro/design_system/components/status_badge.dart';
import 'package:goal_pro/design_system/theme/app_theme.dart';
import 'package:goal_pro/design_system/tokens/app_colors.dart';
import 'package:goal_pro/design_system/tokens/app_spacing.dart';
import 'package:goal_pro/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:goal_pro/features/auth/domain/repositories/auth_repository_contract.dart';
import 'package:goal_pro/features/auth/domain/password_strength.dart';
import 'package:goal_pro/features/auth/presentation/bloc/staff_invite_bloc.dart';
import 'package:goal_pro/features/auth/presentation/widgets/auth_alert.dart';
import 'package:goal_pro/features/auth/presentation/widgets/password_strength_meter.dart';

String _cap(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();

/// Deep-link accept screen. Route: /staff-invites/:token
class StaffInviteAcceptPage extends StatelessWidget {
  const StaffInviteAcceptPage({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => StaffInviteBloc(getIt<AuthRepositoryContract>(), token)..add(const InviteLoadRequested()),
    child: const _InviteView(),
  );
}

class _InviteView extends StatefulWidget {
  const _InviteView();

  @override
  State<_InviteView> createState() => _InviteViewState();
}

class _InviteViewState extends State<_InviteView> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void initState() {
    super.initState();
    _password.addListener(_refresh);
    _confirm.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final cubit = context.read<StaffInviteBloc>();
    if (cubit.state.status != InviteStatus.ready) return;
    if (!_formKey.currentState!.validate()) return;
    cubit.add(InviteAccepted(password: _password.text, confirmation: _confirm.text));
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    return Theme(
      data: AppTheme.light(isArabic: isAr),
      child: Builder(
        builder: (context) => BlocConsumer<StaffInviteBloc, InviteState>(
          listenWhen: (p, c) => !p.done && c.done,
          listener: (ctx, s) {
            if (s.signedIn) {
              getIt<AuthBloc>().add(const AuthRefreshRequested()); // router -> /home
            } else {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(content: Text('invite.accepted_login'.tr())),
              );
              ctx.go(AppRoutes.login);
            }
          },
          builder: (context, s) {
            final role = _cap(s.invite?.role ?? 'coach');
            return Scaffold(
              appBar: AppBar(
                centerTitle: false,
                title: Text('invite.title'.tr()),
                actions: [
                  if (s.invite != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.md,
                      ),
                      child: Center(
                        child: StatusBadge(
                          label: 'invite.role_badge'.tr(
                            namedArgs: {'role': role},
                          ),
                          status: BadgeStatus.info,
                        ),
                      ),
                    ),
                ],
              ),
              body: SafeArea(child: _body(context, s, role)),
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, InviteState s, String role) {
    switch (s.status) {
      case InviteStatus.loading:
        return const Padding(
          padding: EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            children: [
              ShimmerSkeleton.card(height: 110),
              SizedBox(height: AppSpacing.md),
              ShimmerSkeleton.card(height: 260),
            ],
          ),
        );
      case InviteStatus.loadFailed:
        return ErrorStateView(
          message: s.failure!.localizedMessage,
          retryLabel: 'common.retry'.tr(),
          onRetry: () => context.read<StaffInviteBloc>().add(const InviteLoadRequested()),
        );
      case InviteStatus.invalid:
        return Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Align(
            alignment: Alignment.topCenter,
            child: AuthAlert(
              title: 'invite.invalid_title'.tr(),
              message: 'invite.invalid_message'.tr(),
              actionLabel: 'invite.go_login'.tr(),
              onAction: () => context.go(AppRoutes.login),
            ),
          ),
        );
      case InviteStatus.ready:
      case InviteStatus.submitting:
      case InviteStatus.done:
        return _form(context, s, role);
    }
  }

  Widget _form(BuildContext context, InviteState s, String role) {
    final invite = s.invite!;
    final f = s.failure;
    final t = Theme.of(context).textTheme;
    final strength = PasswordStrength.evaluate(
      _password.text,
      confirm: _confirm.text,
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            children: [
              _InviteCard(invite: invite),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.lg + 4),
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'invite.set_password'
                            .tr(namedArgs: {'role': role})
                            .toUpperCase(),
                        style: t.labelMedium?.copyWith(
                          color: AppColors.slate600,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GoalProInput(
                        label: 'invite.password'.tr(),
                        controller: _password,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                        errorText: f?.fieldError('password'),
                        validator: (v) =>
                            PasswordStrength.evaluate(v ?? '').isAcceptable
                            ? null
                            : 'register.password_weak'.tr(),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      PasswordStrengthMeter(strength: strength),
                      const SizedBox(height: AppSpacing.md),
                      GoalProInput(
                        label: 'invite.confirm'.tr(),
                        controller: _confirm,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        isValid:
                            _confirm.text.isNotEmpty &&
                            _confirm.text == _password.text,
                        onSubmitted: (_) => _submit(),
                        validator: (v) =>
                            v == _password.text ? null : 'invite.mismatch'.tr(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      GoalProButton(
                        label: 'invite.activate'.tr(namedArgs: {'role': role}),
                        onPressed: _submit,
                        isLoading: s.status == InviteStatus.submitting,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (f != null)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: AuthAlert(
              message: (f.message?.isNotEmpty ?? false)
                  ? f.message!
                  : f.localizedMessage,
            ),
          ),
      ],
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.invite});
  final dynamic invite; // StaffInvite

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final by = invite.invitedBy as String?;
    final groups = invite.groups as List<String>;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.obsidian,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.electricMint, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (by == null
                    ? 'invite.invited'.tr()
                    : 'invite.invited_by'.tr(namedArgs: {'name': by}))
                .toUpperCase(),
            style: t.labelMedium?.copyWith(
              color: AppColors.electricMint,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            invite.academyName as String,
            style: t.titleLarge?.copyWith(
              color: AppColors.pearl,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (groups.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'invite.groups'.tr(namedArgs: {'groups': groups.join(', ')}),
              style: t.bodyMedium?.copyWith(color: AppColors.slate400),
            ),
          ],
        ],
      ),
    );
  }
}
