import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../design_system/design_system.dart';
import '../../../localization/domain/entities/app_locale.dart';
import '../../../localization/presentation/bloc/locale_bloc.dart';

/// Single pill showing the OTHER language ("العربية" in EN, "EN" in AR).
/// Tapping flips direction + font instantly, then syncs PATCH /api/v1/me.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  Future<void> _toggle(BuildContext context, AppLocale target) async {
    final bloc = context.read<LocaleBloc>();
    await context.setLocale(Locale(target.code));
    bloc.add(LocaleChanged(target));
  }

  @override
  Widget build(BuildContext context) {
    final isAr = context.locale.languageCode == 'ar';
    final target = isAr ? AppLocale.en : AppLocale.ar;
    final label = isAr ? 'EN' : 'العربية';
    final style = isAr
        ? AppTypography.mono(
            size: 14, color: AppColors.pearl, weight: FontWeight.w700)
        : AppTypography.arabicLabel(
            size: 15, color: AppColors.pearl, weight: FontWeight.w700);

    return Semantics(
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: () => _toggle(context, target),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouch,
                minWidth: AppSpacing.minTouch,
              ),
              child: Center(
                widthFactor: 1,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.md + 4,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navyElevated.withAlpha(200),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: Text(label, style: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
