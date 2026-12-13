import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// Bottom Sheet لتأكيد تسليم الطلب للعميل.
/// [onConfirm] بترجع null لو نجح، أو رسالة خطأ بتظهر جوه الـ sheet
/// (والـ sheet بتفضل مفتوحة عشان الصيدلي يجرب تاني).
/// بترجع `true` لو التسليم اتأكد.
Future<bool?> showConfirmDeliveredSheet(
  BuildContext context, {
  required String orderNumber,
  required String customerName,
  required double? price,
  required Future<String?> Function() onConfirm,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: ConfirmDeliveredSheet(
        orderNumber: orderNumber,
        customerName: customerName,
        price: price,
        onConfirm: onConfirm,
      ),
    ),
  );
}

class ConfirmDeliveredSheet extends StatefulWidget {
  final String orderNumber;
  final String customerName;
  final double? price;
  final Future<String?> Function() onConfirm;

  const ConfirmDeliveredSheet({
    super.key,
    required this.orderNumber,
    required this.customerName,
    required this.price,
    required this.onConfirm,
  });

  @override
  State<ConfirmDeliveredSheet> createState() => _ConfirmDeliveredSheetState();
}

class _ConfirmDeliveredSheetState extends State<ConfirmDeliveredSheet> {
  bool _submitting = false;
  String? _error;

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final error = await widget.onConfirm();
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _submitting = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'تأكيد تسليم الطلب',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'اتأكد إن العميل استلم طلبه. الإجراء ده مش بيترجع.',
            style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _Row(label: 'رقم الطلب', value: Fmt.orderNo(widget.orderNumber)),
                const SizedBox(height: 8),
                _Row(label: 'العميل', value: widget.customerName),
                if (widget.price != null) ...[
                  const SizedBox(height: 8),
                  _Row(
                    label: 'المبلغ المطلوب تحصيله',
                    value: Fmt.price(widget.price),
                    bold: true,
                  ),
                ],
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: AppColors.danger, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                          fontSize: 13.5, color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                  child: const Text('رجوع'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: AppButton(
                  label: 'نعم، تم التسليم',
                  icon: Icons.check_circle_outline_rounded,
                  loading: _submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row({required this.label, required this.value, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13.5, color: AppColors.textSecondary)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
