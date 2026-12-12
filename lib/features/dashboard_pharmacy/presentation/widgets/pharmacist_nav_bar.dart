import 'package:flutter/material.dart';

import '../../../../core/helpers/extensions.dart';
import '../../../../core/routing/routes.dart';

/// شريط التنقل السفلي للصيدلي: الوارد / التوصيل / الصيدلية.
class PharmacistNavBar extends StatelessWidget {
  const PharmacistNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: 0,
      onDestinationSelected: (index) {
        switch (index) {
          case 0:
            // إحنا بالفعل في الوارد
            break;
          case 1:
            context.pushNamed(Routes.deliveryTrackingScreen);
            break;
          case 2:
            context.pushNamed(Routes.pharmacyProfile);
            break;
        }
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.inbox_outlined),
          selectedIcon: Icon(Icons.inbox_rounded),
          label: 'الوارد',
        ),
        NavigationDestination(
          icon: Icon(Icons.delivery_dining_outlined),
          selectedIcon: Icon(Icons.delivery_dining_rounded),
          label: 'التوصيل',
        ),
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront_rounded),
          label: 'الصيدلية',
        ),
      ],
    );
  }
}
