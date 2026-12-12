import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// نتيجة محاولة تحديد الموقع: نجاح (lat/lng) أو فشل برسالة عربي جاهزة للعرض.
class LocationOutcome {
  final double? lat;
  final double? lng;
  final String? message;
  final bool serviceDisabled;
  final bool permanentlyDenied;

  const LocationOutcome.success(double this.lat, double this.lng)
      : message = null,
        serviceDisabled = false,
        permanentlyDenied = false;

  const LocationOutcome.failure(
    String this.message, {
    this.serviceDisabled = false,
    this.permanentlyDenied = false,
  })  : lat = null,
        lng = null;

  bool get ok => lat != null && lng != null;

  /// المستخدم لازم يروح للإعدادات (خدمة الموقع مقفولة أو الإذن مرفوض نهائيًا).
  bool get needsSettings => serviceDisabled || permanentlyDenied;
}

/// منطق تحديد الموقع في مكان واحد (كان مكرر في الهوم وتسجيل الصيدلية).
class LocationHelper {
  LocationHelper._();

  static Future<LocationOutcome> getCurrent({
    String deniedMessage = 'نحتاج إلى صلاحية الموقع للمتابعة.',
    Duration timeout = const Duration(seconds: 20),
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationOutcome.failure(
          'خدمة الموقع غير مفعلة. من فضلك فعل الموقع من إعدادات الهاتف.',
          serviceDisabled: true,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        return LocationOutcome.failure(deniedMessage);
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationOutcome.failure(
          'صلاحية الموقع مرفوضة نهائيًا. يمكنك تفعيلها من إعدادات التطبيق.',
          permanentlyDenied: true,
        );
      }

      final position = await Geolocator.getCurrentPosition().timeout(timeout);
      return LocationOutcome.success(position.latitude, position.longitude);
    } on LocationServiceDisabledException {
      return const LocationOutcome.failure(
        'خدمة الموقع غير مفعلة. من فضلك فعل الموقع من إعدادات الهاتف.',
        serviceDisabled: true,
      );
    } on PermissionDeniedException {
      return const LocationOutcome.failure(
        'لم نتمكن من الوصول إلى موقعك. راجع صلاحيات التطبيق.',
      );
    } on TimeoutException {
      return const LocationOutcome.failure(
        'استغرق تحديد الموقع وقتًا طويلًا. جرّب مرة أخرى في مكان مفتوح.',
      );
    } catch (_) {
      return const LocationOutcome.failure(
        'حدث خطأ أثناء تحديد موقعك. حاول مرة أخرى.',
      );
    }
  }

  /// بيفتح إعدادات الموقع لو الخدمة مقفولة، وإلا إعدادات التطبيق.
  static Future<void> openSettings(LocationOutcome outcome) async {
    if (outcome.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
