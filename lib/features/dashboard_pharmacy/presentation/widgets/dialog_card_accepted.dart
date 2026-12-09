import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// Bottom Sheet واحدة لقبول الطلب (بتتفتح من القايمة ومن التفاصيل).
///
/// بترجع `true` لو الصيدلي أكّد وتم التنفيذ، وإلا null.
/// [onConfirm] بيتم انتظاره والـ sheet بتبان فيها loading لحد ما يخلص.
Future<bool?> showAcceptOrderSheet(
  BuildContext context, {
  required String orderNumber,
  required String summary,
  required Future<void> Function(double price, int deliveryMinutes) onConfirm,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AcceptOrderSheet(
        orderNumber: orderNumber,
        summary: summary,
        onConfirm: onConfirm,
      ),
    ),
  );
}

class AcceptOrderSheet extends StatefulWidget {
  final String orderNumber;
  final String summary;
  final Future<void> Function(double price, int deliveryMinutes) onConfirm;

  const AcceptOrderSheet({
    super.key,
    required this.orderNumber,
    required this.summary,
    required this.onConfirm,
  });

  @override
  State<AcceptOrderSheet> createState() => _AcceptOrderSheetState();
}

class _AcceptOrderSheetState extends State<AcceptOrderSheet> {
  static const _presets = [15, 30, 45, 60];

  final _priceController = TextEditingController();
  final _customController = TextEditingController();

  int? _minutes; // القيمة المختارة من الـ chips
  bool _custom = false; // "وقت آخر"
  bool _submitting = false;

  @override
  void dispose() {
    _priceController.dispose();
    _customController.dispose();
    super.dispose();
  }

  double? get _price =>
      double.tryParse(_normalize(_priceController.text).replaceAll(',', '.'));

  int? get _deliveryMinutes =>
      _custom ? int.tryParse(_normalize(_customController.text)) : _minutes;

  /// بيحوّل الأرقام العربية لإنجليزي عشان parse (لو الكيبورد عربي).
  String _normalize(String input) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final b = StringBuffer();
    for (final ch in input.trim().split('')) {
      final i = ar.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return b.toString();
  }

  bool get _valid {
    final p = _price;
    final m = _deliveryMinutes;
    return p != null && p > 0 && m != null && m > 0;
  }

  Future<void> _submit() async {
    if (!_valid || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm(_price!, _deliveryMinutes!);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'قبول الطلب',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),

            // ملخص الطلب — عشان الصيدلي يفتكر بيسعّر إيه
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.medication_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.summary.isEmpty
                          ? 'طلب بصورة روشتة'
                          : widget.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    Fmt.orderNo(widget.orderNumber),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // السعر
            const Text(
              'السعر للعميل',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.,]')),
              ],
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: '0',
                suffixText: 'ج',
                suffixStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // وقت التوصيل
            const Text(
              'وقت التوصيل المتوقع',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in _presets)
                  ChoiceChip(
                    label: Text(Fmt.minutes(m)),
                    selected: !_custom && _minutes == m,
                    onSelected: (_) => setState(() {
                      _custom = false;
                      _minutes = m;
                    }),
                  ),
                ChoiceChip(
                  label: const Text('وقت آخر'),
                  selected: _custom,
                  onSelected: (_) => setState(() => _custom = true),
                ),
              ],
            ),
            if (_custom) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩]')),
                ],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  hintText: 'مثال: 20',
                  suffixText: 'دقيقة',
                ),
              ),
            ],
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: 'تأكيد وقبول الطلب',
                    loading: _submitting,
                    onPressed: _valid ? _submit : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
