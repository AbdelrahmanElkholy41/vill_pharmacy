import 'package:flutter/material.dart';

import '../../../../core/widget/app_widgets.dart';

/// Skeleton لقايمة الصيدليات وقت التحميل.
class PharmacySkeleton extends StatelessWidget {
  const PharmacySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      child: SkeletonList(count: 3, itemHeight: 72),
    );
  }
}
