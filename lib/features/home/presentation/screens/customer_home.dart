import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacy_app/core/helpers/extensions.dart';
import 'package:pharmacy_app/features/auth/domain/entities/user_entity.dart';

import '../../../../core/helpers/location_helper.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../cubit/pharmacy_near_cubit.dart';
import '../widgets/header.dart';
import '../widgets/my_orders_tile.dart';
import '../widgets/nearby_pharmacies_section.dart';
import '../widgets/order_buttom.dart';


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
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  bool _isGettingLocation = false;
  LocationOutcome? _failure;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() {
      _isGettingLocation = true;
      _failure = null;
    });

    final outcome = await LocationHelper.getCurrent(
      deniedMessage: 'نحتاج إلى صلاحية الموقع لعرض الصيدليات القريبة منك.',
    );

    if (!mounted) return;

    if (outcome.ok) {
      await context
          .read<PharmacyNearCubit>()
          .getNearbyPharmacies(outcome.lat!, outcome.lng!);
    }

    if (!mounted) return;
    setState(() {
      _isGettingLocation = false;
      _failure = outcome.ok ? null : outcome;
    });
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
                NearbyPharmaciesSection(
                  isGettingLocation: _isGettingLocation,
                  locationMessage: _failure?.message,
                  needsSettings: _failure?.needsSettings ?? false,
                  onRetry: _getCurrentLocation,
                  onOpenSettings: () {
                    final f = _failure;
                    if (f != null) LocationHelper.openSettings(f);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
