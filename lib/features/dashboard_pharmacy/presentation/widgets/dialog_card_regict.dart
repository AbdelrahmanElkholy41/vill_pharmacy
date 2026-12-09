import 'package:flutter/material.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';

/// Bottom Sheet لرفض الطلب (مع أسباب جاهزة).
/// بترجع `true` لو تم الرفض.
Future<bool?> showRejectOrderSheet(
  BuildContext context, {
  required String orderNumber,
  required Future<void> Function(String reason) onConfirm,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: RejectOrderSheet(orderNumber: orderNumber, onConfirm: onConfirm),
    ),
  );
}

class RejectOrderSheet extends StatefulWidget {
  final String orderNumber;
  final Future<void> Function(String reason) onConfirm;

  const RejectOrderSheet({
    super.key,
    required this.orderNumber,
    required this.onConfirm,
  });

  @override
  State<RejectOrderSheet> createState() => _RejectOrderSheetState();
}

class _RejectOrderSheetState extends State<RejectOrderSheet> {
  static const _reasons = [
    'الدواء غير متوفر',
    'الكمية المطلوبة غير متوفرة',
    'الصيدلية هتقفل قريب',
    'أخرى',
  ];
  static const _other = 'أخرى';

  final _controller = TextEditingController();
  String? _selected;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _reason {
    if (_selected == null) return null;
    if (_selected == _other) {
      final t = _controller.text.trim();
      return t.isEmpty ? null : t;
    }
    return _selected;
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null || _submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm(reason);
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
            Text(
              'رفض الطلب ${Fmt.orderNo(widget.orderNumber)}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'اختار السبب — العميل هيشوفه.',
              style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in _reasons)
                  ChoiceChip(
                    label: Text(r),
                    selected: _selected == r,
                    onSelected: (_) => setState(() => _selected = r),
                  ),
              ],
            ),
            if (_selected == _other) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                maxLines: 3,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(hintText: 'اكتب السبب'),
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
                    child: const Text('رجوع'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: AppButton(
                    label: 'تأكيد الرفض',
                    danger: true,
                    loading: _submitting,
                    onPressed: _reason == null ? null : _submit,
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
