import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:ayez_ahlaq/core/di/services_locator.dart';
import 'package:ayez_ahlaq/core/helpers/safe_print.dart';
import 'package:ayez_ahlaq/core/helpers/user_helpers.dart';
import 'package:ayez_ahlaq/features/barber/device_token/presentation/services/barber_device_token_sync_service.dart';
import 'package:ayez_ahlaq/features/customer/device_token/presentation/services/customer_device_token_sync_service.dart';
import 'package:ayez_ahlaq/features/merchant/device_token/presentation/services/merchant_device_token_sync_service.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';

class FcmTokenRegistrar {
  static const int _apnsMaxAttempts = 25;
  static const Duration _apnsRetryDelay = Duration(milliseconds: 200);

  bool _listening = false;

  void listenToRefresh() {
    if (_listening) return;
    _listening = true;
    FirebaseMessaging.instance.onTokenRefresh.listen((_) => register());
  }

  Future<void> register() async {
    try {
      if (Platform.isIOS && await _waitForApnsToken() == null) return;
      final token = await FirebaseMessaging.instance.getToken();
      safePrint('FCM token ready: ${token != null}');
      if (token == null || await UserHelpers.isGuest()) return;
      await _syncFor(UserHelpers.userType, token);
    } catch (error) {
      safePrint('device token registration failed: $error');
    }
  }

  Future<void> _syncFor(UserType type, String token) {
    switch (type) {
      case UserType.merchant:
        return sl<MerchantDeviceTokenSyncService>().syncToken(token);
      case UserType.barber:
        return sl<BarberDeviceTokenSyncService>().syncToken(token);
      case UserType.customer:
        return sl<CustomerDeviceTokenSyncService>().syncToken(token);
    }
  }

  Future<String?> _waitForApnsToken() async {
    for (var attempt = 0; attempt < _apnsMaxAttempts; attempt++) {
      final token = await FirebaseMessaging.instance.getAPNSToken();
      if (token != null) return token;
      await Future.delayed(_apnsRetryDelay);
    }
    return null;
  }
}
