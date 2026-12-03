import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:goal_pro/features/auth/presentation/bloc/register_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../design_system/design_system.dart';
import '../../domain/egypt_phone.dart';
import 'auth_alert.dart';

/// Bottom sheet shown after POST /auth/otp/send succeeds.
/// Closes itself on success or when the phone turns out to be a duplicate.
class OtpSheet extends StatefulWidget {
  const OtpSheet({super.key, required this.phone});
  final String phone;

  @override
  State<OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<OtpSheet> {
  static const _cooldown = 30;
  final _code = TextEditingController();
  Timer? _timer;
  int _left = _cooldown;
  bool _short = false;

  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    _timer?.cancel();
    _left = _cooldown;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _verify() {
    if (_code.text.length != 6) {
      setState(() => _short = true);
      return;
    }
    setState(() => _short = false);
    context.read<RegisterBloc>().add(RegisterOtpSubmitted(_code.text));
  }

  Future<void> _resend() async {
    context.read<RegisterBloc>().add(const RegisterOtpResent());
    if (mounted) setState(_tick);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return BlocListener<RegisterBloc, RegisterState>(
      listenWhen: (p, c) => (p.otpSent && !c.otpSent) || (!p.done && c.done),
      listener: (ctx, _) => Navigator.of(ctx).pop(),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: BlocBuilder<RegisterBloc, RegisterState>(
            builder: (context, s) {
              final f = s.otpFailure;
              final fieldErr = f?.type == FailureType.validation
                  ? (f!.fieldError('otp') ?? 'otp.invalid'.tr())
                  : null;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'otp.title'.tr(),
                    style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'otp.subtitle'.tr(
                      namedArgs: {'phone': EgyptPhone.display(widget.phone)},
                    ),
                    style: t.bodyMedium?.copyWith(color: AppColors.slate500),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  GoalProInput(
                    label: 'otp.code'.tr(),
                    controller: _code,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    errorText: _short ? 'otp.invalid'.tr() : fieldErr,
                    onChanged: (_) {
                      if (_short) setState(() => _short = false);
                    },
                    onSubmitted: (_) => _verify(),
                  ),
                  if (f != null && fieldErr == null) ...[
                    const SizedBox(height: AppSpacing.md),
                    AuthAlert(message: f.localizedMessage),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  GoalProButton(
                    label: 'otp.verify'.tr(),
                    onPressed: _verify,
                    isLoading: s.registering,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GoalProButton(
                    label: _left > 0
                        ? 'otp.resend_in'.tr(namedArgs: {'seconds': '$_left'})
                        : 'otp.resend'.tr(),
                    variant: GoalProButtonVariant.ghost,
                    onPressed: (_left > 0 || s.busy) ? null : _resend,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
