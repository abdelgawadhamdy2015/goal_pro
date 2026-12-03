import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/error/failure.dart';
import '../../../design_system/design_system.dart';
import '../application/me_notifier.dart';

/// Minimal login used to exercise the network layer (GT-109).
/// The full Auth UI replaces this in the Auth ticket; the 422 -> field mapping
/// below is the pattern to reuse.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  Failure? _failure;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failure = null;
    });
    final failure = await getIt<MeNotifier>().login(
      phone: _phone.text.trim(),
      password: _password.text,
    );
    // On success the router already replaced this page.
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failure = failure;
    });
  }

  String? get _generalError {
    final f = _failure;
    if (f == null) return null;
    if (f.type == FailureType.validation && f.hasFieldErrors) return null;
    if (f.type == FailureType.unauthorized) {
      return 'login.invalid_credentials'.tr();
    }
    return f.localizedMessage;
  }

  @override
  Widget build(BuildContext context) {
    final general = _generalError;
    return Scaffold(
      appBar: AppBar(title: Text('login.title'.tr())),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            GoalProInput(
              label: 'login.phone'.tr(),
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              errorText: _failure?.fieldError('phone'),
            ),
            const SizedBox(height: AppSpacing.md),
            GoalProInput(
              label: 'login.password'.tr(),
              controller: _password,
              obscureText: true,
              textInputAction: TextInputAction.done,
              errorText: _failure?.fieldError('password'),
              onSubmitted: (_) => _submit(),
            ),
            if (general != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                general,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            GoalProButton(
              label: 'login.submit'.tr(),
              onPressed: _submit,
              isLoading: _loading,
            ),
          ],
        ),
      ),
    );
  }
}
