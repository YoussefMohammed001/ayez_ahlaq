import 'package:dio/dio.dart';
import '../../cache/secure_storage/secure_storage.dart';
import '../../cache/preferences_storage/preferences_storage.dart';
import '../../cache/preferences_storage/preferences_storage_keys.dart';
import '../constants/http_headers.dart';
import '../constants/http_codes.dart';
import '../../../shared/user_type.dart';
import '../auth/i_token_refresher.dart';
import '../auth/refresh_result.dart';

class AuthorizationInterceptor extends Interceptor {
  final SecureStorage storage;
  final PreferencesStorage preferences;
  final void Function() onUnauthorized;
  final void Function()? onForbidden;
  final ITokenRefresher? tokenRefresher;
  Dio? _dio;

  static const _retriedKey = 'authRetried';

  AuthorizationInterceptor(
    this.storage,
    this.preferences,
    this.onUnauthorized, [
    this.onForbidden,
    this.tokenRefresher,
  ]);

  void attachTo(Dio dio) => _dio = dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storage.read(SecureStorageKeys.userToken);

    if (token != null && token.isNotEmpty) {
      options.headers[HttpHeadersKeys.authorization] = 'Bearer $token';
    }

    options.headers[HttpHeadersKeys.locale] = preferences.getCurrentLanguage();

    final skipClientHeader =
        options.extra[HttpHeadersKeys.skipClientHeaderExtraKey] == true;
    final userType = preferences.getString(key: PreferencesKeys.userType);
    if (!skipClientHeader &&
        (userType == UserType.barber.name ||
            userType == UserType.customer.name)) {
      options.headers[HttpHeadersKeys.client] = 'MOBILE';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final hadToken = err.requestOptions.headers.containsKey(
      HttpHeadersKeys.authorization,
    );
    final status = err.response?.statusCode;
    if (hadToken && status == HttpCodes.unauthorized) {
      if (_canRefresh(err)) {
        _refreshThenRetry(err, handler);
        return;
      }
      onUnauthorized();
    }
    if (hadToken && status == HttpCodes.forbidden) {
      onForbidden?.call();
    }
    handler.next(err);
  }

  bool _canRefresh(DioException err) =>
      tokenRefresher != null &&
      _dio != null &&
      err.requestOptions.extra[_retriedKey] != true;

  Future<void> _refreshThenRetry(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final result = await tokenRefresher!.refresh();

    switch (result) {
      case RefreshResult.refreshed:
        await _retry(err, handler);
      case RefreshResult.unavailable:
        handler.next(err);
      case RefreshResult.noRefreshToken || RefreshResult.rejected:
        onUnauthorized();
        handler.next(err);
    }
  }

  Future<void> _retry(DioException err, ErrorInterceptorHandler handler) async {
    final original = err.requestOptions;
    final data = original.data;
    final options = original.copyWith(
      extra: {...original.extra, _retriedKey: true},
      data: data is FormData ? data.clone() : data,
    );

    try {
      handler.resolve(await _dio!.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
