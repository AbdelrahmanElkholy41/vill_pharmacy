import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/location_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/toast_message.dart';
import '../../data/models/pharmacy_modal.dart';
import '../Cubit/register_pharmacy_cubit.dart';
import '../Cubit/register_pharmacy_state.dart';
import '../widgets/logout_buttom.dart';
import '../widgets/pharmacy_address_section.dart';
import '../widgets/pharmacy_info_section.dart';
import '../widgets/pharmacy_location_card.dart';
import '../widgets/register_bottom_bar.dart';
import '../widgets/register_intro.dart';

/// تسجيل بيانات الصيدلية (أول مرة بعد إنشاء حساب صيدلي).
/// الشاشة بتدير الفورم والموقع وبتجمّع الأقسام من widgets/.
class PharmacyRegisterScreen extends StatefulWidget {
  /// بيتنادى بعد نجاح التسجيل. لو null الشاشة بتقفل نفسها.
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

  LocationStatus _locationStatus = LocationStatus.loading;
  LocationOutcome? _location;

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

  Future<void> _getCurrentLocation() async {
    setState(() => _locationStatus = LocationStatus.loading);

    final outcome = await LocationHelper.getCurrent(
      deniedMessage: 'محتاجين إذن الموقع عشان نحدد مكان الصيدلية.',
    );

    if (!mounted) return;
    setState(() {
      _location = outcome;
      _locationStatus =
          outcome.ok ? LocationStatus.ready : LocationStatus.failed;
    });
  }

  void _registerPharmacy() {
    if (!_formKey.currentState!.validate()) return;

    final location = _location;
    if (location == null || !location.ok) {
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
      location: PharmacyLocation(lat: location.lat!, lng: location.lng!),
    );

    context.read<PharmacyCubit>().registerPharmacy(pharmacy);
  }

  void _onState(BuildContext context, PharmacyState state) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PharmacyCubit, PharmacyState>(
        listener: _onState,
        builder: (context, state) {
          final saving = state is PharmacyLoading;

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: const Text('تسجيل الصيدلية'),
              actions: [
                // الشاشة دي أول شاشة للصيدلي، فلازم يقدر يخرج منها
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
                      const RegisterIntro(),
                      const SizedBox(height: 16),
                      PharmacyInfoSection(
                        nameArController: _nameArController,
                        nameEnController: _nameEnController,
                        phoneController: _phoneController,
                      ),
                      const SizedBox(height: 16),
                      PharmacyAddressSection(
                        areaController: _areaController,
                        addressArController: _addressArController,
                        addressEnController: _addressEnController,
                      ),
                      const SizedBox(height: 16),
                      PharmacyLocationCard(
                        status: _locationStatus,
                        lat: _location?.lat,
                        lng: _location?.lng,
                        message: _location?.message,
                        needsSettings: _location?.needsSettings ?? false,
                        onRetry: _getCurrentLocation,
                        onOpenSettings: () {
                          final l = _location;
                          if (l != null) LocationHelper.openSettings(l);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: RegisterBottomBar(
              locationReady: _locationStatus == LocationStatus.ready,
              saving: saving,
              onSubmit: _registerPharmacy,
            ),
          );
        },
      ),
    );
  }
}
