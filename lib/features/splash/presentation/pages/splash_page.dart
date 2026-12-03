import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_pro/core/router/app_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../design_system/design_system.dart';
import '../../../../design_system/preview/ui_kit_gallery_page.dart';
import '../../../localization/domain/entities/app_locale.dart';
import '../../../localization/presentation/bloc/locale_bloc.dart';
import '../widgets/floodlight_background.dart';
import '../widgets/goalpro_logo.dart';
import '../widgets/language_toggle.dart';

/// Midnight Floodlight Splash (MOB_V2_01 - frame 01).
/// Route: /splash -> /login | /home  (navigation wired in the Auth ticket).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LocaleBloc>().add(
        LocaleInitialized(AppLocale.fromCode(context.locale.languageCode)),
      );
    });
  }

  void _openUiKit() => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const UiKitGalleryPage()));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final headline = t.displaySmall?.copyWith(
      fontSize: 36,
      height: 1.15,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: AppColors.pearl,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: BlocListener<LocaleBloc, LocaleState>(
        listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
        listener: (context, state) {
          final f = state.failure!;
          // Pre-login a 401 is expected (no token yet) - stay silent.
          if (f.type == FailureType.unauthorized) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(f.localizedMessage)));
        },
        child: Scaffold(
          body: Stack(
            children: [
              const Positioned.fill(child: FloodlightBackground()),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - AppSpacing.md * 2,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Dev shortcut: long-press the logo (debug builds only).
                                GestureDetector(
                                  onLongPress: kDebugMode ? _openUiKit : null,
                                  child: const GoalProLogo(),
                                ),
                                const LanguageToggle(),
                              ],
                            ),
                            const Spacer(flex: 2),
                            const _BrandChip(),
                            const SizedBox(height: AppSpacing.lg),
                            Text.rich(
                              TextSpan(
                                style: headline,
                                children: [
                                  TextSpan(text: 'splash.headline_a'.tr()),
                                  const TextSpan(text: ' '),
                                  TextSpan(
                                    text: 'splash.headline_accent'.tr(),
                                    style: const TextStyle(
                                      color: AppColors.electricMint,
                                    ),
                                  ),
                                  const TextSpan(text: ' '),
                                  TextSpan(text: 'splash.headline_b'.tr()),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'splash.subtitle'.tr(),
                              style: t.bodyLarge?.copyWith(
                                color: AppColors.slate400,
                                height: 1.5,
                              ),
                            ),
                            const Spacer(),
                            const SizedBox(height: AppSpacing.lg),
                            GoalProButton(
                              label: 'splash.sign_in'.tr(),
                              onPressed: () => context.go(AppRoutes.login),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            GoalProButton(
                              label: 'splash.start_trial'.tr(),
                              variant: GoalProButtonVariant.dark,
                              onPressed: () {
                                // TODO(GT-2): trial / sign-up flow.
                              },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md - 2,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.electricMint.withAlpha(22),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.electricMint.withAlpha(120)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 16,
            color: AppColors.electricMint,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              'splash.chip'.tr(),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AppColors.electricMint,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
