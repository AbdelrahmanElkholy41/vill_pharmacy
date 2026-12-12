import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';

/// تابات "في الطريق / تم التوصيل" مع العدّاد — بتتحط في AppBar.bottom.
class DeliveryTabBar extends StatelessWidget implements PreferredSizeWidget {
  final int onTheWayCount;
  final int deliveredCount;

  const DeliveryTabBar({
    super.key,
    required this.onTheWayCount,
    required this.deliveredCount,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) {
    return TabBar(
      labelColor: AppColors.primary,
      unselectedLabelColor: AppColors.textSecondary,
      indicatorColor: AppColors.primary,
      indicatorWeight: 3,
      dividerColor: AppColors.border,
      labelStyle: const TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: const TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      tabs: [
        Tab(text: 'في الطريق (${Fmt.digits(onTheWayCount)})'),
        Tab(text: 'تم التوصيل (${Fmt.digits(deliveredCount)})'),
      ],
    );
  }
}
