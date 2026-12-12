import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Skeleton (لودينج على شكل كروت) بدل الدايرة.
class SkeletonList extends StatefulWidget {
  final int count;
  final double itemHeight;
  const SkeletonList({super.key, this.count = 4, this.itemHeight = 120});

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: widget.count,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, __) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Container(
          height: widget.itemHeight,
          decoration: BoxDecoration(
            color: Color.lerp(
              const Color(0xFFE9EEEB),
              const Color(0xFFF3F6F4),
              _c.value,
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          ),
        ),
      ),
    );
  }
}
