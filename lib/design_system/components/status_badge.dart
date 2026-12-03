import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// success = Active, warning = Pending, error = Overdue, info = Coach.
enum BadgeStatus { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.status = BadgeStatus.neutral,
  });

  final String label;
  final BadgeStatus status;

  ({Color fg, Color bg}) _colors(bool dark) {
    Color tint(Color c) => c.withAlpha(36);
    return switch (status) {
      BadgeStatus.success => dark
          ? (fg: AppColors.electricMint, bg: tint(AppColors.electricMint))
          : (fg: AppColors.successText, bg: AppColors.successBg),
      BadgeStatus.warning => dark
          ? (fg: AppColors.warning, bg: tint(AppColors.warning))
          : (fg: AppColors.warningText, bg: AppColors.warningBg),
      BadgeStatus.error => dark
          ? (fg: AppColors.error, bg: tint(AppColors.error))
          : (fg: AppColors.errorBadgeText, bg: AppColors.errorBadgeBg),
      BadgeStatus.info => dark
          ? (fg: const Color(0xFF60A5FA), bg: tint(AppColors.info))
          : (fg: AppColors.info, bg: AppColors.infoBg),
      BadgeStatus.neutral => dark
          ? (fg: AppColors.slate400, bg: tint(AppColors.slate400))
          : (fg: AppColors.slate600, bg: AppColors.lightBorder),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors(Theme.of(context).brightness == Brightness.dark);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm - 2,
      ),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: c.fg,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
