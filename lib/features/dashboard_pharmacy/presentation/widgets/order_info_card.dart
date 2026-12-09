import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import 'info_tile.dart';

/// بطاقة بيانات العميل (الاسم، رقم الطلب، الهاتف، العنوان).
class OrderInfoCard extends StatelessWidget {
  final String customerName;
  final String orderNumber;
  final String phone;
  final String address;

  const OrderInfoCard({
    super.key,
    required this.customerName,
    required this.orderNumber,
    required this.phone,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionTitle('بيانات العميل'),
          const SizedBox(height: 14),
          InfoTile(
            icon: Icons.person_outline_rounded,
            label: 'اسم العميل',
            value: customerName.isEmpty ? 'غير متوفر' : customerName,
          ),
          const Divider(height: 24),
          InfoTile(
            icon: Icons.tag_rounded,
            label: 'رقم الطلب',
            value: Fmt.orderNo(orderNumber),
          ),
          const Divider(height: 24),
          InfoTile(
            icon: Icons.phone_outlined,
            label: 'رقم الهاتف',
            value: phone.isEmpty ? 'غير متوفر' : Fmt.digits(phone),
            trailing: phone.isEmpty
                ? null
                : IconButton(
                    tooltip: 'نسخ الرقم',
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: phone));
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text('تم نسخ الرقم')),
                        );
                    },
                  ),
          ),
          const Divider(height: 24),
          InfoTile(
            icon: Icons.location_on_outlined,
            label: 'العنوان',
            value: address.isEmpty ? 'العنوان غير متوفر' : address,
            muted: address.isEmpty,
          ),
        ],
      ),
    );
  }
}
