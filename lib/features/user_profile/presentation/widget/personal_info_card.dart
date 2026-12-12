import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../setting_pharmacy/presentation/widgets/section_card.dart';
import 'info_item.dart';

/// كارت البيانات الشخصية (الهاتف والعنوان).
class PersonalInfoCard extends StatelessWidget {
  final UserEntity user;
  const PersonalInfoCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final hasAddress = user.address != null && user.address!.trim().isNotEmpty;
    return SectionCard(
      title: 'البيانات الشخصية',
      child: Column(
        children: [
          InfoItem(
            icon: Icons.phone_outlined,
            label: 'رقم الهاتف',
            value: Fmt.digits(user.phone),
          ),
          const Divider(height: 8),
          InfoItem(
            icon: Icons.location_on_outlined,
            label: 'العنوان',
            value: hasAddress ? user.address! : 'لم تضف عنوانًا بعد',
            muted: !hasAddress,
          ),
        ],
      ),
    );
  }
}
