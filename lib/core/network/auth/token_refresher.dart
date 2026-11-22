import 'package:dio/dio.dart';
import '../../cache/secure_storage/secure_storage.dart';
import '../../constants/strings.dart';
import '../constants/content_types.dart';
import '../constants/endpoints.dart';
import '../constants/http_headers.dart';
import 'i_token_refresher.dart';
import 'refresh_result.dart';

class TokenRefresher implements ITokenRefresher {
  static const _timeout = Duration(seconds: 20);
  static const _rejectedStatuses = {400, 401, 403};

  final SecureStorage _storage;
  final Dio Function() _client;
  Future<RefreshResult>? _inFlight;

  TokenRefresher(this._storage, [Dio Function()? client])
    : _client = client ?? _defaultClient;

  static Dio _defaultClient() => Dio(
    BaseOptions(
      baseUrl: AppStrings.baseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
      headers: {HttpHeadersKeys.contentType: ContentTypes.json},
    ),
  );

  @override
  Future<RefreshResult> refresh() =>
      _inFlight ??= _run().whenComplete(() => _inFlight = null);

  Future<RefreshResult> _run() async {
    final stored = await _storage.read(SecureStorageKeys.refreshToken);
    if (stored == null || stored.isEmpty) return RefreshResult.noRefreshToken;

    try {
      final response = await _client().post(
        EndPoints.authRefresh,
        data: {'refreshToken': stored},
      );
      return await _save(response.data);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      return _rejectedStatuses.contains(status)
          ? RefreshResult.rejected
          : RefreshResult.unavailable;
    } catch (_) {
      return RefreshResult.unavailable;
    }
  }

  Future<RefreshResult> _save(Object? body) async {
    final data = body is Map ? body['data'] : null;
    final token = data is Map ? data['token'] : null;
    if (token is! String || token.isEmpty) return RefreshResult.rejected;

    await _storage.write(SecureStorageKeys.userToken, token);
    final next = data['refreshToken'];
    if (next is String && next.isNotEmpty) {
      await _storage.write(SecureStorageKeys.refreshToken, next);
    }
    return RefreshResult.refreshed;
  }
}
