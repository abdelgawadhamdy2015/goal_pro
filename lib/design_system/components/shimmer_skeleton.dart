import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../tokens/app_spacing.dart';

class ShimmerSkeleton extends StatelessWidget {
  const ShimmerSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = AppRadius.sm,
    this.isCircle = false,
  });

  const ShimmerSkeleton.line({super.key, this.width, this.height = 14})
      : radius = AppRadius.sm,
        isCircle = false;

  const ShimmerSkeleton.circle({super.key, double size = 48})
      : width = size,
        height = size,
        radius = 0,
        isCircle = true;

  const ShimmerSkeleton.card({super.key, this.width, this.height = 120})
      : radius = AppRadius.lg,
        isCircle = false;

  final double? width;
  final double height;
  final double radius;
  final bool isCircle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Shimmer.fromColors(
        baseColor: isDark ? const Color(0xFF0F1F3D) : const Color(0xFFE2E8F0),
        highlightColor:
            isDark ? const Color(0xFF1B3260) : const Color(0xFFF1F5F9),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : BorderRadius.circular(radius),
          ),
        ),
      ),
    );
  }
}

/// A ready-made list-row skeleton (avatar + two lines).
class SkeletonListTile extends StatelessWidget {
  const SkeletonListTile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          ShimmerSkeleton.circle(),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerSkeleton.line(),
                SizedBox(height: AppSpacing.sm),
                ShimmerSkeleton.line(width: 140),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
