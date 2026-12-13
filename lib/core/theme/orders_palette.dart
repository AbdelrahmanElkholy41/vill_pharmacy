import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ألوان حالات الطلب — نفس المعنى في شاشات العميل والصيدلي.
class OrdersPalette {
  OrdersPalette._();

  static const primary = AppColors.primary;
  static const background = AppColors.background;
  static const card = Colors.white;
  static const border = AppColors.border;
  static const textDark = AppColors.textPrimary;
  static const textMuted = AppColors.textMuted;
  static const orange = AppColors.orange;

  // جاري البحث — أزرق
  static const searching = AppColors.info;
  static const searchingBg = AppColors.infoBg;

  // بيتجهز — أخضر البراند
  static const preparing = AppColors.primary;
  static const preparingBg = AppColors.primaryLight;

  // في الطريق — كهرماني
  static const onTheWay = AppColors.warning;
  static const onTheWayBg = AppColors.warningBg;

  // تم التوصيل — أخضر
  static const delivered = AppColors.success;
  static const deliveredBg = AppColors.successBg;

  // مرفوض — أحمر
  static const rejected = AppColors.danger;
  static const rejectedBg = AppColors.dangerBg;
}
