import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// سطر معلومة صغير: أيقونة + نص.
class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  final bool bold;

  const InfoLine({
    super.key,
    required this.icon,
    required this.text,
    this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: c),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: c,
            ),
          ),
        ),
      ],
    );
  }
}
