import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:ayez_ahlaq/core/network/auth/refresh_result.dart';
import 'package:ayez_ahlaq/core/network/auth/token_refresher.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../helpers/in_memory_secure_storage.dart';
import '../../helpers/scripted_http_adapter.dart';

Dio _client(ScriptedHttpAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://example.test/api/'))
      ..httpClientAdapter = adapter;

InMemorySecureStorage _storage() => InMemorySecureStorage({
  SecureStorageKeys.userToken: 'old-access',
  SecureStorageKeys.refreshToken: 'old-refresh',
});

ScriptedHttpAdapter _accepting() => ScriptedHttpAdapter(
  (_) => ScriptedHttpAdapter.json(200, {
    'status': true,
    'data': {'token': 'new-access', 'refreshToken': 'new-refresh'},
  }),
);

void main() {
  test('a valid refresh token swaps both stored tokens', () async {
    final storage = _storage();
    final adapter = _accepting();

    final result = await TokenRefresher(
      storage,
      () => _client(adapter),
    ).refresh();

    expect(result, RefreshResult.refreshed);
    expect(storage.values[SecureStorageKeys.userToken], 'new-access');
    expect(storage.values[SecureStorageKeys.refreshToken], 'new-refresh');
    expect(adapter.requests.single.path, 'auth/refresh');
    expect(adapter.requests.single.data, {'refreshToken': 'old-refresh'});
  });

  test(
    'keeps the old refresh token when the server sends no new one',
    () async {
      final storage = _storage();
      final adapter = ScriptedHttpAdapter(
        (_) => ScriptedHttpAdapter.json(200, {
          'data': {'token': 'new-access'},
        }),
      );

      await TokenRefresher(storage, () => _client(adapter)).refresh();

      expect(storage.values[SecureStorageKeys.userToken], 'new-access');
      expect(storage.values[SecureStorageKeys.refreshToken], 'old-refresh');
    },
  );

  test('without a stored refresh token it does not call the server', () async {
    final adapter = _accepting();
    final storage = InMemorySecureStorage({SecureStorageKeys.userToken: 'a'});

    final result = await TokenRefresher(
      storage,
      () => _client(adapter),
    ).refresh();

    expect(result, RefreshResult.noRefreshToken);
    expect(adapter.requests, isEmpty);
  });

  test(
    'a refused refresh token is rejected and nothing is overwritten',
    () async {
      final storage = _storage();
      final adapter = ScriptedHttpAdapter(
        (_) => ScriptedHttpAdapter.json(401, {'status': false}),
      );

      final result = await TokenRefresher(
        storage,
        () => _client(adapter),
      ).refresh();

      expect(result, RefreshResult.rejected);
      expect(storage.values[SecureStorageKeys.userToken], 'old-access');
      expect(storage.values[SecureStorageKeys.refreshToken], 'old-refresh');
    },
  );

  test('an answer without a token is rejected', () async {
    final adapter = ScriptedHttpAdapter(
      (_) => ScriptedHttpAdapter.json(200, {'data': <String, dynamic>{}}),
    );

    final result = await TokenRefresher(
      _storage(),
      () => _client(adapter),
    ).refresh();

    expect(result, RefreshResult.rejected);
  });

  test('a server error or a lost connection is only unavailable', () async {
    final failing = ScriptedHttpAdapter(
      (_) => ScriptedHttpAdapter.json(500, {'status': false}),
    );
    final offline = ScriptedHttpAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      ),
    );

    expect(
      await TokenRefresher(_storage(), () => _client(failing)).refresh(),
      RefreshResult.unavailable,
    );
    expect(
      await TokenRefresher(_storage(), () => _client(offline)).refresh(),
      RefreshResult.unavailable,
    );
  });

  test('refreshes asked at the same time share one request', () async {
    final adapter = _accepting();
    final refresher = TokenRefresher(_storage(), () => _client(adapter));

    final results = await Future.wait([
      refresher.refresh(),
      refresher.refresh(),
      refresher.refresh(),
    ]);

    expect(results, everyElement(RefreshResult.refreshed));
    expect(adapter.requests, hasLength(1));
  });

  test('a later refresh after the first one finished calls again', () async {
    final adapter = _accepting();
    final refresher = TokenRefresher(_storage(), () => _client(adapter));

    await refresher.refresh();
    await refresher.refresh();

    expect(adapter.requests, hasLength(2));
  });
}
