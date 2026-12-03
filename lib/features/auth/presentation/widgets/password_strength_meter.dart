import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../domain/password_strength.dart';

/// 4-bar live meter (Weak -> Strong).
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.strength});
  final PasswordStrength strength;

  static Color _color(StrengthLevel l) => switch (l) {
    StrengthLevel.empty => AppColors.lightBorder,
    StrengthLevel.weak => AppColors.error,
    StrengthLevel.fair => AppColors.warning,
    StrengthLevel.good => const Color(0xFF84CC16),
    StrengthLevel.strong => AppColors.pitchEmerald,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _color(strength.level);
    final label = 'password_strength.${strength.level.name}'.tr();

    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(4, (i) {
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 4,
                    margin: EdgeInsetsDirectional.only(
                      end: i < 3 ? AppSpacing.xs : 0,
                    ),
                    decoration: BoxDecoration(
                      color: i < strength.bars ? color : theme.dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                );
              }),
            ),
            if (strength.level != StrengthLevel.empty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
