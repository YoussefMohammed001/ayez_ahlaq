import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:ayez_ahlaq/core/network/auth/i_token_refresher.dart';
import 'package:ayez_ahlaq/core/network/auth/refresh_result.dart';
import 'package:ayez_ahlaq/core/network/auth/token_refresher.dart';
import 'package:ayez_ahlaq/core/network/interceptors/authorization_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/in_memory_secure_storage.dart';
import '../../helpers/scripted_http_adapter.dart';

class _FixedRefresher implements ITokenRefresher {
  final RefreshResult result;
  final InMemorySecureStorage storage;
  int calls = 0;

  _FixedRefresher(this.result, this.storage);

  @override
  Future<RefreshResult> refresh() async {
    calls++;
    if (result == RefreshResult.refreshed) {
      storage.values[SecureStorageKeys.userToken] = 'new-access';
    }
    return result;
  }
}

class _Setup {
  final Dio dio;
  final ScriptedHttpAdapter api;
  final List<String> unauthorized;

  _Setup(this.dio, this.api, this.unauthorized);

  List<String?> get tokensSent =>
      api.requests.map((r) => r.headers['Authorization'] as String?).toList();
}

Future<_Setup> _setup(
  ITokenRefresher Function(InMemorySecureStorage storage) refresher, {
  bool withToken = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  final storage = InMemorySecureStorage({
    if (withToken) SecureStorageKeys.userToken: 'old-access',
    SecureStorageKeys.refreshToken: 'old-refresh',
  });
  final unauthorized = <String>[];
  final interceptor = AuthorizationInterceptor(
    storage,
    PreferencesStorage(await SharedPreferences.getInstance()),
    () => unauthorized.add('unauthorized'),
    null,
    refresher(storage),
  );
  final api = ScriptedHttpAdapter(
    (options) => options.headers['Authorization'] == 'Bearer new-access'
        ? ScriptedHttpAdapter.json(200, {'status': true})
        : ScriptedHttpAdapter.json(401, {'status': false}),
  );
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/'))
    ..httpClientAdapter = api;
  dio.interceptors.add(interceptor);
  interceptor.attachTo(dio);
  return _Setup(dio, api, unauthorized);
}

void main() {
  test('an expired token is refreshed and the request is repeated', () async {
    late _FixedRefresher refresher;
    final setup = await _setup(
      (storage) =>
          refresher = _FixedRefresher(RefreshResult.refreshed, storage),
    );

    final response = await setup.dio.get<dynamic>('items');

    expect(response.statusCode, 200);
    expect(setup.tokensSent, ['Bearer old-access', 'Bearer new-access']);
    expect(refresher.calls, 1);
    expect(setup.unauthorized, isEmpty);
  });

  test('a file upload is repeated with a fresh copy of its body', () async {
    final setup = await _setup(
      (storage) => _FixedRefresher(RefreshResult.refreshed, storage),
    );

    final response = await setup.dio.post<dynamic>(
      'upload',
      data: FormData.fromMap({'name': 'photo'}),
    );

    expect(response.statusCode, 200);
    expect(setup.api.requests, hasLength(2));
  });

  test('requests failing together trigger a single refresh call', () async {
    final refreshApi = ScriptedHttpAdapter(
      (_) => ScriptedHttpAdapter.json(200, {
        'data': {'token': 'new-access', 'refreshToken': 'new-refresh'},
      }),
    );
    final setup = await _setup(
      (storage) => TokenRefresher(
        storage,
        () =>
            Dio(BaseOptions(baseUrl: 'https://example.test/api/'))
              ..httpClientAdapter = refreshApi,
      ),
    );

    final responses = await Future.wait([
      setup.dio.get<dynamic>('a'),
      setup.dio.get<dynamic>('b'),
      setup.dio.get<dynamic>('c'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(refreshApi.requests, hasLength(1));
    expect(setup.unauthorized, isEmpty);
  });

  test('a refused refresh token logs the user out once', () async {
    final setup = await _setup(
      (storage) => _FixedRefresher(RefreshResult.rejected, storage),
    );

    await expectLater(
      setup.dio.get<dynamic>('items'),
      throwsA(isA<DioException>()),
    );

    expect(setup.unauthorized, ['unauthorized']);
    expect(setup.api.requests, hasLength(1));
  });

  test('an old session without a refresh token logs out like before', () async {
    final setup = await _setup(
      (storage) => _FixedRefresher(RefreshResult.noRefreshToken, storage),
    );

    await expectLater(
      setup.dio.get<dynamic>('items'),
      throwsA(isA<DioException>()),
    );

    expect(setup.unauthorized, ['unauthorized']);
  });

  test(
    'when the refresh cannot reach the server the user stays signed in',
    () async {
      final setup = await _setup(
        (storage) => _FixedRefresher(RefreshResult.unavailable, storage),
      );

      await expectLater(
        setup.dio.get<dynamic>('items'),
        throwsA(isA<DioException>()),
      );

      expect(setup.unauthorized, isEmpty);
    },
  );

  test(
    'a token that is still refused after refreshing logs out without looping',
    () async {
      final setup = await _setup(
        (storage) => _FixedRefresher(RefreshResult.refreshed, storage),
      );
      setup.api.requests.clear();
      final alwaysRefused = ScriptedHttpAdapter(
        (_) => ScriptedHttpAdapter.json(401, {'status': false}),
      );
      setup.dio.httpClientAdapter = alwaysRefused;

      await expectLater(
        setup.dio.get<dynamic>('items'),
        throwsA(isA<DioException>()),
      );

      expect(alwaysRefused.requests, hasLength(2));
      expect(setup.unauthorized, ['unauthorized']);
    },
  );

  test('a request sent without a token never tries to refresh', () async {
    late _FixedRefresher refresher;
    final setup = await _setup(
      (storage) =>
          refresher = _FixedRefresher(RefreshResult.refreshed, storage),
      withToken: false,
    );

    await expectLater(
      setup.dio.post<dynamic>('login'),
      throwsA(isA<DioException>()),
    );

    expect(refresher.calls, 0);
    expect(setup.unauthorized, isEmpty);
  });
}
