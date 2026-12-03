import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../design_system/design_system.dart';

const _shieldSvg = '''
<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
  <path d="M32 5 L53 12.5 V30 C53 43.5 44.5 53 32 59 C19.5 53 11 43.5 11 30 V12.5 Z"
        fill="none" stroke="#F8FAFC" stroke-width="4" stroke-linejoin="round"/>
  <circle cx="32" cy="31" r="9" fill="none" stroke="#00DC82" stroke-width="3.5"/>
  <circle cx="32" cy="31" r="3" fill="#00DC82"/>
</svg>
''';

class GoalProLogo extends StatelessWidget {
  const GoalProLogo({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontSize: size * 0.95,
          fontWeight: FontWeight.w800,
          color: AppColors.pearl,
          letterSpacing: -0.5,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.string(_shieldSvg, width: size, height: size),
        const SizedBox(width: AppSpacing.sm),
        // Brand name stays Latin in both languages (per design).
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text.rich(
            TextSpan(
              text: 'Goal',
              style: style,
              children: [
                TextSpan(
                  text: 'Pro',
                  style: style?.copyWith(color: AppColors.electricMint),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
