import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../design_system/design_system.dart';
import '../../auth/presentation/bloc/auth_bloc.dart';

/// Landing page after login (shows the hydrated /me data).
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final authBloc = getIt<AuthBloc>();

    return Scaffold(
      appBar: AppBar(title: Text('app.name'.tr())),
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          bloc: authBloc,
          builder: (context, state) {
            if (state.status == AuthStatus.loading ||
                state.status == AuthStatus.unknown) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status != AuthStatus.authenticated || state.me == null) {
              return Center(child: Text('home.session_expired'.tr()));
            }

            final me = state.me!;

            return ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              children: [
                Text(
                  'home.welcome'.tr(namedArgs: {'name': me.user.name ?? ''}),
                  style: t.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),

                if (me.user.role != null)
                  StatusBadge(label: me.user.role!, status: BadgeStatus.info),

                const SizedBox(height: AppSpacing.md),

                Text(
                  'home.memberships'.tr(
                    namedArgs: {'count': '${me.memberships.length}'},
                  ),
                  style: t.bodyLarge,
                ),

                Text(
                  'home.children'.tr(
                    namedArgs: {'count': '${me.children.length}'},
                  ),
                  style: t.bodyLarge,
                ),

                const SizedBox(height: AppSpacing.xl),

                GoalProButton(
                  label: 'home.logout'.tr(),
                  variant: GoalProButtonVariant.secondary,
                  onPressed: () {
                    authBloc.add(const AuthLogoutRequested());
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
