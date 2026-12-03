import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/connectivity/connectivity_cubit.dart';
import 'core/connectivity/offline_banner.dart';
import 'core/di/injection.dart';
import 'core/network/interceptors/locale_interceptor.dart';
import 'design_system/design_system.dart';
import 'features/localization/presentation/bloc/locale_bloc.dart';

class GoalProApp extends StatelessWidget {
  const GoalProApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Reading context.locale subscribes this widget -> theme font + direction rebuild instantly.
    final isArabic = context.locale.languageCode == 'ar';
    // Feeds the Accept-Language interceptor (ar | en).
    LocaleHolder.code = context.locale.languageCode;

    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleBloc>(create: (_) => getIt<LocaleBloc>()),
        BlocProvider<ConnectivityCubit>.value(
          value: getIt<ConnectivityCubit>(),
        ),
      ],
      child: MaterialApp.router(
        title: 'GoalPro',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: AppTheme.light(isArabic: isArabic),
        darkTheme: AppTheme.dark(isArabic: isArabic),
        themeMode: ThemeMode.dark, // Midnight Floodlight by default
        routerConfig: getIt<GoRouter>(),
        builder: (context, child) => _AppShell(child: child),
      ),
    );
  }
}

/// Offline banner above every route. The widget structure is constant so the
/// Navigator keeps its state when the banner appears / disappears.
class _AppShell extends StatelessWidget {
  const _AppShell({required this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, bool>(
      builder: (context, online) => Column(
        children: [
          OfflineBanner(visible: !online),
          Expanded(
            // While the banner is shown it already consumes the status-bar
            // inset, so the page below must not add it again.
            child: MediaQuery.removePadding(
              context: context,
              removeTop: !online,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}
