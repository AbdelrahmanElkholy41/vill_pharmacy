import 'package:flutter/material.dart';

class NewOrderBadge extends StatelessWidget {
  const NewOrderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1769AA);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF3FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC9DFF2)),
      ),
      child: const Row(
        children: [
          Icon(Icons.hourglass_top_rounded, color: color, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'طلب جديد — بانتظار قرارك',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
