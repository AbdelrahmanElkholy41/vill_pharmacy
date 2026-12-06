
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/notification/data/datasource/notification_remote_datasource.dart';
import 'device_id_service.dart';

class NotificationService {
  final FirebaseMessaging _messaging;
  final DeviceIdService _deviceIdService;
  final NotificationRemoteDataSource _remoteDataSource;

  StreamSubscription<String>? _tokenRefreshSubscription;

  NotificationService({
    FirebaseMessaging? messaging,
    DeviceIdService? deviceIdService,
    required NotificationRemoteDataSource remoteDataSource,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _deviceIdService = deviceIdService ?? DeviceIdService(),
        _remoteDataSource = remoteDataSource;

  Future<void> registerDevice() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('Notification permission denied');
      return;
    }

    final token = await _messaging.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('FCM token is unavailable');
    }

    await _registerToken(token);

    listenToTokenRefresh();

    debugPrint('Device registration completed');
  }

  Future<void> _registerToken(String token) async {
    final deviceId = await _deviceIdService.getDeviceId();

    await _remoteDataSource.registerDevice(
      token: token,
      deviceId: deviceId,
      platform: defaultTargetPlatform == TargetPlatform.iOS
          ? 'ios'
          : 'android',
    );
  }

  void listenToTokenRefresh() {
    if (_tokenRefreshSubscription != null) return;

    _tokenRefreshSubscription = _messaging.onTokenRefresh.listen(
          (newToken) async {
        try {
          await _registerToken(newToken);
          debugPrint('FCM token refreshed and registered');
        } catch (e) {
          debugPrint(
            'FCM token refresh registration failed: ${e.runtimeType}',
          );
        }
      },
    );
  }

  Future<void> unregisterDevice() async {
    final deviceId = await _deviceIdService.getDeviceId();

    await _remoteDataSource.unregisterDevice(
      deviceId: deviceId,
    );

    debugPrint('Device unregistration completed');
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = null;
  }
}
