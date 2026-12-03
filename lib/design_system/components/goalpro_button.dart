import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

/// primary   -> Emerald CTA (Mint on dark)
/// dark      -> "Dark Obsidian Action" (navy + border on dark backgrounds)
/// secondary -> Secondary Outline
enum GoalProButtonVariant { primary, dark, secondary, ghost }

class GoalProButton extends StatelessWidget {
  const GoalProButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GoalProButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
  });

  final String label;

  /// `null` => disabled state.
  final VoidCallback? onPressed;
  final GoalProButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null;
    // While loading keep the "enabled" look, but swallow taps.
    final VoidCallback? handler = !enabled
        ? null
        : (isLoading ? () {} : onPressed);

    final child = isLoading
        ? Builder(
            builder: (ctx) => SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: DefaultTextStyle.of(ctx).style.color,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    final button = switch (variant) {
      GoalProButtonVariant.primary => FilledButton(
        onPressed: handler,
        child: child,
      ),
      GoalProButtonVariant.dark => FilledButton(
        onPressed: handler,
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.navyElevated : AppColors.obsidian,
          foregroundColor: isDark ? AppColors.pearl : AppColors.pitchEmerald,
          side: isDark
              ? const BorderSide(color: AppColors.darkBorder, width: 1.5)
              : null,
        ),
        child: child,
      ),
      GoalProButtonVariant.secondary => OutlinedButton(
        onPressed: handler,
        child: child,
      ),
      GoalProButtonVariant.ghost => TextButton(
        onPressed: handler,
        child: child,
      ),
    };

    return Semantics(
      container: true,
      label: label,
      button: true,
      enabled: enabled && !isLoading,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouch,
            minWidth: AppSpacing.minTouch,
          ),
          child: expand
              ? SizedBox(width: double.infinity, child: button)
              : button,
        ),
      ),
    );
  }
}
