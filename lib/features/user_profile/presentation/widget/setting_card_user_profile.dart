import 'package:flutter/material.dart';

import '../../../setting_pharmacy/presentation/widgets/section_card.dart';
import '../../../setting_pharmacy/presentation/widgets/setting_row.dart';

/// ملحوظة: القيم هنا محلية فقط (مش بتتحفظ ولا بتأثر على التطبيق).
/// اربطها بالـ backend / SharedPreferences قبل ما تبقى ظاهرة للمستخدم.
class SettingsCard extends StatefulWidget {
  const SettingsCard({super.key});

  @override
  State<SettingsCard> createState() => SettingsCardState();
}

class SettingsCardState extends State<SettingsCard> {
  bool notifications = false;
  bool shareLocation = false;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'الإعدادات',
      child: Column(
        children: [
          SettingRow(
            icon: Icons.notifications_none_rounded,
            label: 'الإشعارات',
            subtitle: 'تنبيه لما حالة طلبك تتغير',
            value: notifications,
            onChanged: (v) => setState(() => notifications = v),
          ),
          const Divider(height: 8),
          SettingRow(
            icon: Icons.location_on_outlined,
            label: 'مشاركة الموقع',
            subtitle: 'لعرض أقرب الصيدليات ليك',
            value: shareLocation,
            onChanged: (v) => setState(() => shareLocation = v),
          ),
        ],
      ),
    );
  }
}
