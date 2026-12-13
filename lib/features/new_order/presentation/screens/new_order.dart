import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../data/models/order_modal.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widget/PrescriptionUploadTile.dart';
import '../widget/destination_selector.dart';
import '../widget/image_source_sheet.dart';
import '../widget/medicine_field.dart';
import '../widget/missing_address_notice.dart';
import '../widget/new_order_bottom_bar.dart';

/// شاشة طلب جديد — بتدير الحالة وبتجمّع الـ widgets فقط.
class NewOrderScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback? onOrderSent;

  const NewOrderScreen({super.key, required this.onBack, this.onOrderSent});

  @override
  State<NewOrderScreen> createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends State<NewOrderScreen> {
  final _controller = TextEditingController();
  final _imagePicker = ImagePicker();

  String? _selectedPharmacyId;
  bool _sendToAll = true;
  File? _prescriptionImage;

  bool get _hasContent =>
      _controller.text.trim().isNotEmpty || _prescriptionImage != null;

  // لو اختار "صيدلية بعينها" لازم يحدد واحدة
  bool get _canSubmit =>
      _hasContent && (_sendToAll || _selectedPharmacyId != null);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickPrescriptionImage() async {
    final source = await showImageSourceSheet(context);
    if (source == null) return;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null) return;

      setState(() => _prescriptionImage = File(picked.path));
    } catch (_) {
      if (!mounted) return;
      AppToast.show(
        context,
        message: 'تعذر فتح الكاميرا أو المعرض',
        type: ToastType.error,
      );
    }
  }

  void _submitOrder(BuildContext context) {
    if (!_canSubmit) return;

    context.read<OrderCubit>().createOrder(
          CreateOrderRequestModel(
            details: _controller.text.trim(),
            pharmacyId: _sendToAll ? null : _selectedPharmacyId,
            prescriptionImage: _prescriptionImage,
          ),
        );
  }

  void _onOrderState(BuildContext context, OrderState state) {
    if (state is OrderSuccess) {
      AppToast.show(context, message: 'تم إرسال الطلب بنجاح');

      if (widget.onOrderSent != null) {
        widget.onOrderSent!.call();
      } else {
        Navigator.of(context).maybePop();
      }
    } else if (state is OrderError) {
      AppToast.show(
        context,
        message: AppToast.getErrorMessage(state.message),
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderState>(
      listener: _onOrderState,
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('طلب جديد'),
              leading: IconButton(
                tooltip: 'رجوع',
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              ),
            ),
            body: SafeArea(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                behavior: HitTestBehavior.opaque,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    const MissingAddressNotice(),
                    const SectionTitle('الدواء المطلوب'),
                    const SizedBox(height: 10),
                    MedicineField(
                      controller: _controller,
                      onChanged: () => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    PrescriptionUploadTile(
                      image: _prescriptionImage,
                      onTap: _pickPrescriptionImage,
                      onRemove: () => setState(() => _prescriptionImage = null),
                    ),
                    const SizedBox(height: 28),
                    const SectionTitle('ابعت الطلب لـ'),
                    const SizedBox(height: 10),
                    DestinationSelector(
                      sendToAll: _sendToAll,
                      selectedPharmacyId: _selectedPharmacyId,
                      onSendToAllChanged: (all) => setState(() {
                        _sendToAll = all;
                        if (all) _selectedPharmacyId = null;
                      }),
                      onPharmacySelected: (id) =>
                          setState(() => _selectedPharmacyId = id),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: NewOrderBottomBar(
              hasContent: _hasContent,
              needsPharmacy: !_sendToAll && _selectedPharmacyId == null,
              loading: state is OrderLoading,
              canSubmit: _canSubmit,
              onSubmit: () => _submitOrder(context),
            ),
          ),
        );
      },
    );
  }
}
