import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';

/// Inline error banner (422 duplicate phone, invalid invite, API errors).
class AuthAlert extends StatelessWidget {
  const AuthAlert({
    super.key,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final t = Theme.of(context).textTheme;
    final fg = isDark ? AppColors.error : AppColors.errorBadgeText;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.error.withAlpha(28) : AppColors.errorBg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.error.withAlpha(90)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 20, color: fg),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      title!,
                      style: t.titleSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            if (title != null) const SizedBox(height: AppSpacing.xs),
            Text(message, style: t.bodyMedium?.copyWith(color: fg)),
            if (actionLabel != null && onAction != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: fg,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(actionLabel!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
