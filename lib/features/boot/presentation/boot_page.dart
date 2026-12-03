import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/error/failure.dart';
import '../../../design_system/design_system.dart';
import '../../auth/application/me_notifier.dart';

/// Initial route. Hydrates the session from the stored token; the router
/// redirects to /home or /splash as soon as the status settles.
class BootPage extends StatefulWidget {
  const BootPage({super.key});

  @override
  State<BootPage> createState() => _BootPageState();
}

class _BootPageState extends State<BootPage> {
  final _me = getIt<MeNotifier>();

  @override
  void initState() {
    super.initState();
    // After first frame so LocaleHolder (Accept-Language) is already set.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _me.status == MeStatus.unknown) _me.bootstrap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _me,
          builder: (context, _) {
            if (_me.status == MeStatus.failed) {
              return ErrorStateView(
                message: (_me.failure ??
                        const Failure(type: FailureType.unknown))
                    .localizedMessage,
                retryLabel: 'common.retry'.tr(),
                onRetry: _me.bootstrap,
              );
            }
            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
