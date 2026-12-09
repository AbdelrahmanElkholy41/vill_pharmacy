import 'package:flutter/material.dart';

import 'section_card.dart';
import 'setting_row.dart';

/// إعدادات الصيدلية.
/// - "فتح الصيدلية" مربوط بالـ backend.
/// - باقي القيم محلية فقط لحد ما تتربط (إشعارات / اهتزاز).
class SettingsCard extends StatelessWidget {
  final bool newOrderNotifications;
  final bool vibrateOnNewOrder;
  final ValueChanged<bool> onNewOrderNotificationsChanged;
  final ValueChanged<bool> onVibrateChanged;
  final bool pharmacyOpen;
  final ValueChanged<bool> onPharmacyOpenChanged;

  const SettingsCard({
    super.key,
    required this.newOrderNotifications,
    required this.vibrateOnNewOrder,
    required this.onNewOrderNotificationsChanged,
    required this.onVibrateChanged,
    required this.pharmacyOpen,
    required this.onPharmacyOpenChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'الإعدادات',
      child: Column(
        children: [
          SettingRow(
            label: 'إشعارات الطلبات الجديدة',
            value: newOrderNotifications,
            onChanged: onNewOrderNotificationsChanged,
            icon: Icons.notifications_none_rounded,
          ),
          const InfoDivider(),
          SettingRow(
            label: 'الاهتزاز عند طلب جديد',
            value: vibrateOnNewOrder,
            onChanged: onVibrateChanged,
            icon: Icons.vibration_rounded,
          ),
        ],
      ),
    );
  }
}

class InfoDivider extends StatelessWidget {
  const InfoDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(height: 1);
}
