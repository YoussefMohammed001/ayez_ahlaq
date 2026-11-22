import 'refresh_result.dart';

abstract class ITokenRefresher {
  Future<RefreshResult> refresh();
}
