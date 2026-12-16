import 'dart:async';
import 'dart:io';

class ConnectionChecker {
  static const _lookupTimeout = Duration(seconds: 5);

  static Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(_lookupTimeout);
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on TimeoutException {
      return true;
    } catch (_) {
      return false;
    }
  }
}
