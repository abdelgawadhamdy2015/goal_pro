import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'design_system/design_system.dart';
import 'features/localization/presentation/bloc/locale_bloc.dart';
import 'features/splash/presentation/pages/splash_page.dart';

class GoalProApp extends StatelessWidget {
  const GoalProApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Reading context.locale subscribes this widget -> theme font + direction rebuild instantly.
    final isArabic = context.locale.languageCode == 'ar';

    return BlocProvider<LocaleBloc>(
      create: (_) => getIt<LocaleBloc>(),
      child: MaterialApp(
        title: 'GoalPro',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        theme: AppTheme.light(isArabic: isArabic),
        darkTheme: AppTheme.dark(isArabic: isArabic),
        themeMode: ThemeMode.dark, // Midnight Floodlight by default
        home: const SplashPage(),
      ),
    );
  }
}
