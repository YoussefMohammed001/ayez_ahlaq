import 'package:geolocator/geolocator.dart';
import '../../../core/helpers/safe_print.dart';
import '../domain/entities/geo_point.dart';
import 'position_gateway.dart';

class DevicePositionSource {
  static const _timeout = Duration(seconds: 10);
  static const _maxLastKnownAge = Duration(seconds: 30);
  static const _preciseWindow = Duration(seconds: 10);
  static const _maxFixAge = Duration(seconds: 15);
  static const _goodAccuracyMeters = 10.0;

  final PositionGateway _gateway;
  final DateTime Function() _now;

  DevicePositionSource({PositionGateway? gateway, DateTime Function()? now})
    : _gateway = gateway ?? GeolocatorPositionGateway(),
      _now = now ?? DateTime.now;

  Future<GeoPoint?> resolve() async {
    try {
      final position = await _gateway
          .current(timeLimit: _timeout)
          .timeout(_timeout);
      if (position != null) {
        return GeoPoint(position.latitude, position.longitude);
      }
    } catch (error) {
      safePrint('current position failed: $error');
    }

    return _recentLastKnown();
  }

  Future<GeoPoint?> resolvePrecise() async {
    final best = await _bestFix();
    if (best == null) return null;
    final age = _now().difference(best.timestamp).inSeconds;
    safePrint(
      'precise fix lat=${best.latitude} lng=${best.longitude} '
      'accuracy=${best.accuracy} age=${age}s',
    );
    return GeoPoint(best.latitude, best.longitude);
  }

  Future<Position?> _bestFix() async {
    Position? best;
    final deadline = _now().add(_preciseWindow);
    try {
      final fixes = _gateway.stream().timeout(
        _preciseWindow,
        onTimeout: (sink) => sink.close(),
      );
      await for (final fix in fixes) {
        if (_now().difference(fix.timestamp) > _maxFixAge) continue;
        if (best == null || fix.accuracy < best.accuracy) best = fix;
        if (best.accuracy <= _goodAccuracyMeters) break;
        if (!_now().isBefore(deadline)) break;
      }
    } catch (error) {
      safePrint('precise position failed: $error');
    }
    return best;
  }

  Future<GeoPoint?> _recentLastKnown() async {
    try {
      final position = await _gateway.lastKnown();
      if (position == null) return null;
      if (_now().difference(position.timestamp) > _maxLastKnownAge) return null;
      return GeoPoint(position.latitude, position.longitude);
    } catch (_) {
      return null;
    }
  }
}
