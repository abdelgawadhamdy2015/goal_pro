import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/error/failure.dart';
import '../design_system.dart';

/// "UI Kit Components" - Component Library & States (MOB_V2_01 - frame 02).
/// Always rendered on the Pearl/white light theme.
class UiKitGalleryPage extends StatelessWidget {
  const UiKitGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    const gap = SizedBox(height: AppSpacing.md);

    return Theme(
      data: AppTheme.light(isArabic: isArabic),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text('ui_kit.title'.tr()),
            actions: [
              Center(
                child: Text(
                  'ThemeData v1',
                  style: AppTypography.mono(
                    size: 12,
                    color: AppColors.pitchEmerald,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              children: [
                _KitCard('ui_kit.buttons'.tr(), [
                  GoalProButton(label: 'ui_kit.primary_cta'.tr(), onPressed: () {}),
                  gap,
                  GoalProButton(
                    label: 'ui_kit.dark_action'.tr(),
                    variant: GoalProButtonVariant.dark,
                    onPressed: () {},
                  ),
                  gap,
                  GoalProButton(
                    label: 'ui_kit.secondary_outline'.tr(),
                    variant: GoalProButtonVariant.secondary,
                    onPressed: () {},
                  ),
                  gap,
                  GoalProButton(label: 'ui_kit.disabled'.tr(), onPressed: null),
                  gap,
                  GoalProButton(
                    label: 'ui_kit.loading'.tr(),
                    onPressed: () {},
                    isLoading: true,
                  ),
                ]),
                _KitCard('ui_kit.inputs'.tr(), [
                  GoalProInput(
                    label: 'ui_kit.phone'.tr(),
                    initialValue: '+20 10 1234 5678',
                    isValid: true,
                    keyboardType: TextInputType.phone,
                  ),
                  gap,
                  GoalProInput(
                    label: 'ui_kit.phone'.tr(),
                    initialValue: '01099',
                    errorText: 'ui_kit.phone_error'.tr(),
                    keyboardType: TextInputType.phone,
                  ),
                  gap,
                  GoalProInput(
                    label: 'ui_kit.disabled'.tr(),
                    initialValue: '+20 10 0000 0000',
                    enabled: false,
                  ),
                ]),
                _KitCard('ui_kit.badges'.tr(), [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      StatusBadge(label: 'ui_kit.active'.tr(), status: BadgeStatus.success),
                      StatusBadge(label: 'ui_kit.pending'.tr(), status: BadgeStatus.warning),
                      StatusBadge(label: 'ui_kit.overdue'.tr(), status: BadgeStatus.error),
                      StatusBadge(label: 'ui_kit.coach'.tr(), status: BadgeStatus.info),
                    ],
                  ),
                  gap,
                  const ShimmerSkeleton.line(width: 260),
                  const SizedBox(height: AppSpacing.sm),
                  const ShimmerSkeleton.line(width: 160),
                ]),
                _KitCard('ui_kit.states'.tr(), [
                  SizedBox(
                    height: 260,
                    child: EmptyStateView(
                      title: 'empty.title'.tr(),
                      message: 'empty.message'.tr(),
                    ),
                  ),
                  SizedBox(
                    height: 240,
                    child: ErrorStateView(
                      message:
                          const Failure(type: FailureType.forbidden).localizedMessage,
                      retryLabel: 'common.retry'.tr(),
                      onRetry: () {},
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KitCard extends StatelessWidget {
  const _KitCard(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.slate600,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}
