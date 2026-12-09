import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pharmacy_app/core/helpers/extensions.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widget/app_widgets.dart';
import '../../../../core/widget/toast_message.dart';

import 'package:pharmacy_app/features/auth/domain/entities/user_entity.dart';

import '../../../../core/routing/routes.dart';
import '../cubit/pharmacy_near_cubit.dart';
import '../cubit/pharmacy_near_state.dart';
import '../widgets/my_orders_tile.dart';
import '../widgets/header.dart';
import '../widgets/order_buttom.dart';
import '../widgets/parmacy_card.dart';

class CustomerHomeScreen extends StatefulWidget {
  final VoidCallback onDashboard;
  final VoidCallback onNewOrder;
  final VoidCallback onTrack;
  final UserRole userRole;
  final UserEntity user;

  const CustomerHomeScreen({
    super.key,
    required this.onDashboard,
    required this.onNewOrder,
    required this.onTrack,
    required this.userRole,
    required this.user,
  });

  @override
  State<CustomerHomeScreen> createState() => _PharmacyHomeScreenState();
}

class _PharmacyHomeScreenState extends State<CustomerHomeScreen> {
  bool _isGettingLocation = false;
  bool _locationServiceDisabled = false;
  bool _permissionPermanentlyDenied = false;
  String? _locationMessage;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
      _locationMessage = null;
      _locationServiceDisabled = false;
      _permissionPermanentlyDenied = false;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showLocationError(
          'خدمة الموقع غير مفعلة. من فضلك فعل الموقع من إعدادات الهاتف.',
          serviceDisabled: true,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showLocationError(
          'نحتاج إلى صلاحية الموقع لعرض الصيدليات القريبة منك.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationError(
          'صلاحية الموقع مرفوضة نهائيًا. يمكنك تفعيلها من إعدادات التطبيق.',
          permanentlyDenied: true,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      await context.read<PharmacyNearCubit>().getNearbyPharmacies(
        position.latitude,
        position.longitude,
      );
    } on LocationServiceDisabledException {
      _showLocationError(
        'خدمة الموقع غير مفعلة. من فضلك فعل الموقع من إعدادات الهاتف.',
        serviceDisabled: true,
      );
    } on PermissionDeniedException {
      _showLocationError('لم نتمكن من الوصول إلى موقعك. راجع صلاحيات التطبيق.');
    } catch (_) {
      _showLocationError('حدث خطأ أثناء تحديد موقعك. حاول مرة أخرى.');
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  void _showLocationError(
    String message, {
    bool serviceDisabled = false,
    bool permanentlyDenied = false,
  }) {
    if (!mounted) return;

    setState(() {
      _locationMessage = message;
      _locationServiceDisabled = serviceDisabled;
      _permissionPermanentlyDenied = permanentlyDenied;
    });
  }

  Future<void> _openLocationSettings() async {
    if (_locationServiceDisabled) {
      await Geolocator.openLocationSettings();
    } else if (_permissionPermanentlyDenied) {
      await Geolocator.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _getCurrentLocation,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Header(
                  name: widget.user.name,
                  onProfile: () => context.pushNamed(
                    Routes.UserProfile,
                    arguments: widget.user,
                  ),
                ),
                const SizedBox(height: 20),
                const OrderButton(),
                const SizedBox(height: 12),
                const MyOrdersTile(),
                const SizedBox(height: 28),
                _buildNearbySection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNearbySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'صيدليات قريبة منك',
          trailing: _isGettingLocation
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  tooltip: 'تحديث الصيدليات',
                  onPressed: _getCurrentLocation,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.primary,
                  ),
                ),
        ),
        const SizedBox(height: 8),
        if (_locationMessage != null) _buildLocationError(),
        if (_isGettingLocation && _locationMessage == null)
          const _PharmacySkeleton(),
        if (!_isGettingLocation && _locationMessage == null)
          BlocBuilder<PharmacyNearCubit, PharmacyNearState>(
            builder: (context, state) {
              if (state is PharmacyNearLoading) {
                return const _PharmacySkeleton();
              }

              if (state is PharmacyNearSuccess) {
                final pharmacies = state.pharmacies;

                if (pharmacies.isEmpty) {
                  return const EmptyState(
                    icon: Icons.storefront_outlined,
                    title: 'مفيش صيدليات قريبة منك',
                    subtitle: 'جرّب تحدّث الموقع، أو ابعت طلبك وهيوصل لأي صيدلية متاحة.',
                  );
                }

                return Column(
                  children: [
                    for (final pharmacy in pharmacies) ...[
                      PharmacyCard(pharmacy: pharmacy),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              }

              if (state is PharmacyNearError) {
                return ErrorState(
                  message: AppToast.getErrorMessage(state.message),
                  onRetry: _getCurrentLocation,
                );
              }

              return EmptyState(
                icon: Icons.my_location_rounded,
                title: 'حدّد موقعك',
                subtitle: 'عشان نعرض لك أقرب الصيدليات.',
                actionLabel: 'تحديد الموقع',
                onAction: _getCurrentLocation,
              );
            },
          ),
      ],
    );
  }

  Widget _buildLocationError() {
    final needsSettings =
        _locationServiceDisabled || _permissionPermanentlyDenied;
    return AppCard(
      borderColor: AppColors.warning.withOpacity(0.3),
      color: AppColors.warningBg,
      child: Column(
        children: [
          const Icon(
            Icons.location_off_outlined,
            color: AppColors.warning,
            size: 32,
          ),
          const SizedBox(height: 10),
          Text(
            _locationMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isGettingLocation
                  ? null
                  : needsSettings
                  ? _openLocationSettings
                  : _getCurrentLocation,
              child: Text(needsSettings ? 'فتح الإعدادات' : 'إعادة المحاولة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PharmacySkeleton extends StatelessWidget {
  const _PharmacySkeleton();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      child: SkeletonList(count: 3, itemHeight: 72),
    );
  }
}
