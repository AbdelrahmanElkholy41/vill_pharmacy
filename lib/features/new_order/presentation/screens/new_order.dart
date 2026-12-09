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

import '../../../home/presentation/cubit/pharmacy_near_cubit.dart';
import '../../../home/presentation/cubit/pharmacy_near_state.dart';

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
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('التقاط صورة بالكاميرا'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: AppColors.primary,
                ),
                title: const Text('اختيار من المعرض'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (picked == null) return;

      setState(() {
        _prescriptionImage = File(picked.path);
      });
    } catch (e) {
      if (!mounted) return;

      AppToast.show(
        context,
        message: 'تعذر فتح الكاميرا أو المعرض',
        type: ToastType.error,
      );
    }
  }

  void _removeImage() {
    setState(() {
      _prescriptionImage = null;
    });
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

  Widget _buildDestination() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DestinationOption(
          icon: Icons.storefront_rounded,
          title: 'كل الصيدليات القريبة',
          subtitle: 'أسرع طريقة — أول صيدلية تقبل هتجهز طلبك',
          selected: _sendToAll,
          onTap: () => setState(() {
            _sendToAll = true;
            _selectedPharmacyId = null;
          }),
        ),
        const SizedBox(height: 10),
        _DestinationOption(
          icon: Icons.person_pin_circle_outlined,
          title: 'صيدلية بعينها',
          subtitle: 'لو بتتعامل مع صيدلية معينة',
          selected: !_sendToAll,
          onTap: () => setState(() => _sendToAll = false),
        ),
        if (!_sendToAll) ...[
          const SizedBox(height: 12),
          _buildPharmaciesList(),
        ],
      ],
    );
  }

  Widget _buildPharmaciesList() {
    return BlocBuilder<PharmacyNearCubit, PharmacyNearState>(
      builder: (context, state) {
        if (state is PharmacyNearLoading) {
          return const SizedBox(
            height: 160,
            child: SkeletonList(count: 2, itemHeight: 64),
          );
        }

        if (state is PharmacyNearError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              AppToast.getErrorMessage(state.message),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
          );
        }

        final pharmacies = state is PharmacyNearSuccess
            ? state.pharmacies
            : const [];

        if (pharmacies.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'مفيش صيدليات قريبة منك دلوقتي',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return Column(
          children: [
            for (final p in pharmacies) ...[
              _PharmacyOption(
                name: p.name.ar,
                area: p.area,
                isOpen: p.isOpen,
                selected: _selectedPharmacyId == p.id,
                onTap: p.isOpen
                    ? () => setState(() => _selectedPharmacyId = p.id)
                    : null,
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderState>(
      listener: (context, state) {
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
      },
      builder: (context, state) {
        final isSubmitting = state is OrderLoading;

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
                    const SectionTitle('الدواء المطلوب'),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _controller,
                      maxLines: 4,
                      minLines: 3,
                      maxLength: 400,
                      textInputAction: TextInputAction.newline,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'مثال: بانادول اكسترا، علبتين',
                        helperText: 'اكتب الاسم والكمية لو تعرفها',
                      ),
                    ),
                    const SizedBox(height: 12),
                    PrescriptionUploadTile(
                      image: _prescriptionImage,
                      onTap: _pickPrescriptionImage,
                      onRemove: _removeImage,
                    ),
                    const SizedBox(height: 28),
                    const SectionTitle('ابعت الطلب لـ'),
                    const SizedBox(height: 10),
                    _buildDestination(),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_hasContent)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'اكتب اسم الدواء أو ارفع صورة الروشتة عشان تبعت الطلب',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else if (!_sendToAll && _selectedPharmacyId == null)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'اختار الصيدلية اللي هتبعتلها الطلب',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'إرسال الطلب',
                      icon: Icons.send_rounded,
                      loading: isSubmitting,
                      onPressed: _canSubmit
                          ? () => _submitOrder(context)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DestinationOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _DestinationOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AppCard(
        onTap: onTap,
        color: selected ? AppColors.primaryBg : AppColors.surface,
        borderColor: selected ? AppColors.primary : AppColors.border,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PharmacyOption extends StatelessWidget {
  final String name;
  final String area;
  final bool isOpen;
  final bool selected;
  final VoidCallback? onTap;

  const _PharmacyOption({
    required this.name,
    required this.area,
    required this.isOpen,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: AppCard(
        onTap: onTap,
        color: selected ? AppColors.primaryBg : AppColors.surface,
        borderColor: selected ? AppColors.primary : AppColors.border,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (area.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      area,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusPill(
              label: isOpen ? 'مفتوح' : 'مغلق',
              color: isOpen ? AppColors.success : AppColors.danger,
              background: isOpen ? AppColors.successBg : AppColors.dangerBg,
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? AppColors.primary : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
