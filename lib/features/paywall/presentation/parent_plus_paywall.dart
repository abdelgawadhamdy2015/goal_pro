import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../design_system/design_system.dart';

/// Shown when the API answers 402 PARENT_PLUS_REQUIRED.
/// Blurred preview of the locked content with an upgrade card on top.
class ParentPlusPaywall extends StatelessWidget {
  const ParentPlusPaywall({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: const _LockedPreview(),
              ),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: AppColors.obsidian.withAlpha(140)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                child: _PaywallCard(
                  onUpgrade: () {
                    // TODO(billing): start Parent Plus purchase flow.
                  },
                  onClose: () => _close(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LockedPreview extends StatelessWidget {
  const _LockedPreview();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      itemCount: 10,
      itemBuilder: (_, __) => const SkeletonListTile(),
    );
  }
}

class _PaywallCard extends StatelessWidget {
  const _PaywallCard({required this.onUpgrade, required this.onClose});
  final VoidCallback onUpgrade;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget benefit(String key) => Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_rounded,
                  size: 20, color: AppColors.electricMint),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(key.tr(), style: t.bodyMedium)),
            ],
          ),
        );

    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.navyElevated,
        borderRadius: BorderRadius.circular(AppRadius.lg + 4),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline_rounded,
              size: 40, color: AppColors.electricMint),
          const SizedBox(height: AppSpacing.md),
          Text('parent_plus.title'.tr(),
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'parent_plus.subtitle'.tr(),
            style: t.bodyMedium?.copyWith(color: AppColors.slate400),
          ),
          const SizedBox(height: AppSpacing.md),
          benefit('parent_plus.benefit_1'),
          benefit('parent_plus.benefit_2'),
          benefit('parent_plus.benefit_3'),
          const SizedBox(height: AppSpacing.md),
          GoalProButton(label: 'parent_plus.cta'.tr(), onPressed: onUpgrade),
          const SizedBox(height: AppSpacing.sm),
          GoalProButton(
            label: 'parent_plus.close'.tr(),
            variant: GoalProButtonVariant.ghost,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
