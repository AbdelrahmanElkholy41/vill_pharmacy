import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/helpers/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';
import '../../data/models/pharmacy_modal.dart';
import '../Cubit/register_pharmacy_cubit.dart';
import '../Cubit/register_pharmacy_state.dart';
import '../widgets/Text_field.dart';
import '../widgets/logout_buttom.dart';
import '../widgets/section_card.dart';

enum _LocationStatus { loading, ready, failed }

class PharmacyRegisterScreen extends StatefulWidget {
  final VoidCallback? onRegistered;

  const PharmacyRegisterScreen({super.key, this.onRegistered});

  @override
  State<PharmacyRegisterScreen> createState() => _PharmacyRegisterScreenState();
}

class _PharmacyRegisterScreenState extends State<PharmacyRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameArController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _addressArController = TextEditingController();
  final _addressEnController = TextEditingController();
  final _areaController = TextEditingController();
  final _phoneController = TextEditingController();

  _LocationStatus _locationStatus = _LocationStatus.loading;
  double? _lat;
  double? _lng;
  String? _locationMessage;
  bool _serviceDisabled = false;
  bool _permissionPermanentlyDenied = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _addressArController.dispose();
    _addressEnController.dispose();
    _areaController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // ── Location ─────────────────────────────────────────────

  void _failLocation(
    String message, {
    bool serviceDisabled = false,
    bool permanentlyDenied = false,
  }) {
    if (!mounted) return;
    setState(() {
      _locationStatus = _LocationStatus.failed;
      _locationMessage = message;
      _serviceDisabled = serviceDisabled;
      _permissionPermanentlyDenied = permanentlyDenied;
    });
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _locationStatus = _LocationStatus.loading;
      _locationMessage = null;
      _serviceDisabled = false;
      _permissionPermanentlyDenied = false;
    });

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _failLocation('خدمة الموقع مقفولة. فعّلها من إعدادات الموبايل.',
          serviceDisabled: true);
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _failLocation('محتاجين إذن الموقع عشان نحدد مكان الصيدلية.');
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _failLocation(
        'إذن الموقع مرفوض بشكل دائم. فعّله من إعدادات التطبيق.',
        permanentlyDenied: true,
      );
      return;
    }

    try {
      final position = await Geolocator.getCurrentPosition()
          .timeout(const Duration(seconds: 20));
      if (!mounted) return;
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
        _locationStatus = _LocationStatus.ready;
      });
    } on TimeoutException {
      _failLocation('استغرق تحديد الموقع وقت طويل. جرّب تاني في مكان مفتوح.');
    } catch (_) {
      _failLocation('حصل خطأ أثناء تحديد موقعك. حاول مرة أخرى.');
    }
  }

  Future<void> _openLocationSettings() async {
    if (_serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  // ── Submit ───────────────────────────────────────────────

  void _registerPharmacy() {
    if (!_formKey.currentState!.validate()) return;

    final lat = _lat;
    final lng = _lng;
    if (lat == null || lng == null) {
      AppToast.show(
        context,
        message: 'لم يتم تحديد موقع الصيدلية',
        type: ToastType.warning,
      );
      return;
    }

    final pharmacy = RegisterPharmacyRequest(
      name: PharmacyLocalizedText(
        ar: _nameArController.text.trim(),
        en: _nameEnController.text.trim(),
      ),
      address: PharmacyLocalizedText(
        ar: _addressArController.text.trim(),
        en: _addressEnController.text.trim(),
      ),
      area: _areaController.text.trim(),
      phone: _phoneController.text.trim(),
      location: PharmacyLocation(lat: lat, lng: lng),
    );

    context.read<PharmacyCubit>().registerPharmacy(pharmacy);
  }

  String? _phoneValidator(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'مطلوب';
    if (!RegExp(r'^[0-9+]{8,15}$').hasMatch(v)) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  // ── UI ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PharmacyCubit, PharmacyState>(
        listener: (context, state) {
          if (state is PharmacySuccess) {
            AppToast.show(context, message: 'تم تسجيل الصيدلية بنجاح');
            if (widget.onRegistered != null) {
              widget.onRegistered!.call();
            } else {
              Navigator.of(context).maybePop();
            }
          }

          if (state is PharmacyError) {
            AppToast.show(
              context,
              message: AppToast.getErrorMessage(state.message),
              type: ToastType.error,
            );
          }
        },
        builder: (context, state) {
          final saving = state is PharmacyLoading;
          final locationReady = _locationStatus == _LocationStatus.ready;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text('تسجيل الصيدلية'),
              actions: [
                // الشاشة دي بتتفتح كأول شاشة للصيدلي، فلازم يقدر يخرج منها
                IconButton(
                  tooltip: 'تسجيل الخروج',
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: saving
                      ? null
                      : () => LogoutButton.confirmAndLogout(context),
                ),
              ],
            ),
            body: SafeArea(
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                behavior: HitTestBehavior.opaque,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: [
                      const _Intro(),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: 'بيانات الصيدلية',
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            LabeledField(
                              label: 'اسم الصيدلية بالعربي',
                              controller: _nameArController,
                              icon: Icons.storefront_outlined,
                              hint: 'مثال: صيدلية النور',
                            ),
                            const SizedBox(height: 16),
                            LabeledField(
                              label: 'اسم الصيدلية بالإنجليزي',
                              controller: _nameEnController,
                              icon: Icons.storefront_outlined,
                              hint: 'Example: Al-Nour Pharmacy',
                              textDirection: TextDirection.ltr,
                            ),
                            const SizedBox(height: 16),
                            LabeledField(
                              label: 'رقم الهاتف',
                              controller: _phoneController,
                              icon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textDirection: TextDirection.ltr,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9+]')),
                              ],
                              validator: _phoneValidator,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SectionCard(
                        title: 'العنوان',
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            LabeledField(
                              label: 'المنطقة',
                              controller: _areaController,
                              icon: Icons.map_outlined,
                              hint: 'مثال: وسط البلد',
                            ),
                            const SizedBox(height: 16),
                            LabeledField(
                              label: 'العنوان بالعربي',
                              controller: _addressArController,
                              icon: Icons.location_on_outlined,
                              maxLines: 2,
                              hint: 'الشارع، أقرب علامة مميزة',
                            ),
                            const SizedBox(height: 16),
                            LabeledField(
                              label: 'العنوان بالإنجليزي',
                              controller: _addressEnController,
                              icon: Icons.location_on_outlined,
                              maxLines: 2,
                              textDirection: TextDirection.ltr,
                              hint: 'Street, nearest landmark',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _LocationCard(
                        status: _locationStatus,
                        lat: _lat,
                        lng: _lng,
                        message: _locationMessage,
                        needsSettings:
                            _serviceDisabled || _permissionPermanentlyDenied,
                        onRetry: _getCurrentLocation,
                        onOpenSettings: _openLocationSettings,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!locationReady)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'لازم نحدد موقع الصيدلية قبل التسجيل',
                        style: TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'تسجيل الصيدلية',
                      icon: Icons.check_rounded,
                      loading: saving,
                      onPressed: locationReady ? _registerPharmacy : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primaryBg,
      borderColor: AppColors.primary.withOpacity(0.2),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_pharmacy_rounded,
                color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'كمّل بيانات صيدليتك',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'بعد التسجيل هتظهر للعملاء القريبين وتستقبل الطلبات.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  final _LocationStatus status;
  final double? lat;
  final double? lng;
  final String? message;
  final bool needsSettings;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  const _LocationCard({
    required this.status,
    required this.lat,
    required this.lng,
    required this.message,
    required this.needsSettings,
    required this.onRetry,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'موقع الصيدلية',
      child: switch (status) {
        _LocationStatus.loading => const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
                SizedBox(width: 14),
                Text('بنحدد موقعك...'),
              ],
            ),
          ),
        _LocationStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppColors.success),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'تم تحديد موقع الصيدلية',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('تحديث'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'يفضّل تسجّل وإنت واقف في الصيدلية عشان الموقع يبقى دقيق.',
                style: TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppColors.textSecondary),
              ),
              if (lat != null && lng != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${Fmt.digits(lat!.toStringAsFixed(5))} ، ${Fmt.digits(lng!.toStringAsFixed(5))}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        _LocationStatus.failed => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_off_outlined,
                      color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message ?? 'تعذر تحديد الموقع',
                      style: const TextStyle(fontSize: 14, height: 1.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: needsSettings ? onOpenSettings : onRetry,
                  icon: Icon(
                    needsSettings
                        ? Icons.settings_outlined
                        : Icons.refresh_rounded,
                    size: 18,
                  ),
                  label: Text(needsSettings ? 'فتح الإعدادات' : 'إعادة المحاولة'),
                ),
              ),
              if (needsSettings) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onRetry,
                    child: const Text('رجعت من الإعدادات — حاول تاني'),
                  ),
                ),
              ],
            ],
          ),
      },
    );
  }
}
