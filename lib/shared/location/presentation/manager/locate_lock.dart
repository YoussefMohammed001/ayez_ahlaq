import '../../domain/entities/geo_point.dart';

class LocateLock {
  static const _window = Duration(seconds: 3);
  static const _nearKm = 0.05;

  final DateTime Function() _now;
  GeoPoint? _point;
  DateTime? _until;

  LocateLock([DateTime Function()? now]) : _now = now ?? DateTime.now;

  void hold(GeoPoint point) {
    _point = point;
    _until = _now().add(_window);
  }

  bool rejects(GeoPoint moved) {
    final point = _point;
    final until = _until;
    if (point == null || until == null) return false;
    if (_now().isAfter(until)) return false;
    return point.distanceKmTo(moved) > _nearKm;
  }
}
