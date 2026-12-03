import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:goal_pro/core/router/app_router.dart';
import 'package:goal_pro/design_system/tokens/app_colors.dart';
import 'package:goal_pro/design_system/tokens/app_spacing.dart';
import 'package:goal_pro/features/splash/presentation/widgets/goalpro_logo.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.buttonText,
    required this.authTitle,
    required this.authSubtitle,
    required this.route,
  });
  final String buttonText;
  final String authTitle;
  final String authSubtitle;
  final String route;

  void _toggleLocale(BuildContext context) {
    final next = context.locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    context.setLocale(next);
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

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
                    if (route == AppRoutes.login)
                      TextButton(
                        onPressed: () => context.go(route),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.electricMint,
                        ),
                        child: Text(buttonText.tr()),
                      ),
                    if (route == AppRoutes.register)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: () => _toggleLocale(context),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withAlpha(20),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            minimumSize: const Size(0, 38),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(isArabic ? 'English' : 'العربية'),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  authTitle.tr(),
                  style: t.headlineSmall?.copyWith(
                    color: AppColors.pearl,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  authSubtitle.tr(),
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
