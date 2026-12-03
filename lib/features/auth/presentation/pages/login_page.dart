import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../design_system/design_system.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController(), _password = TextEditingController();
  bool _visible = false;
  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(
      AuthLoginRequested(phone: _phone.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('login.title'.tr())),
    body: SafeArea(
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, s) {
          final f = s.failure;
          return ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              GoalProInput(
                label: 'login.phone'.tr(),
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                errorText: f?.fieldError('phone'),
              ),
              const SizedBox(height: AppSpacing.md),
              GoalProInput(
                label: 'login.password'.tr(),
                controller: _password,
                obscureText: !_visible,
                textInputAction: TextInputAction.done,
                errorText: f?.fieldError('password'),
                onSubmitted: (_) => _submit(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton(
                  onPressed: () => setState(() => _visible = !_visible),
                  icon: Icon(
                    _visible ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
              if (f != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  f.type == FailureType.unauthorized
                      ? 'login.invalid_credentials'.tr()
                      : f.localizedMessage,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              GoalProButton(
                label: 'login.submit'.tr(),
                onPressed: s.status == AuthStatus.loading ? null : _submit,
                isLoading: s.status == AuthStatus.loading,
              ),
            ],
          );
        },
      ),
    ),
  );
}
