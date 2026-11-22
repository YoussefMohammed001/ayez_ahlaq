import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:ayez_ahlaq/shared/auth/data/local/auth_local_data_source.dart';
import 'package:ayez_ahlaq/shared/auth/data/models/auth_session_model.dart';
import 'package:ayez_ahlaq/shared/auth/domain/entities/auth_session.dart';
import 'package:ayez_ahlaq/shared/user_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/in_memory_secure_storage.dart';

Future<(AuthLocalDataSource, InMemorySecureStorage)> _source() async {
  SharedPreferences.setMockInitialValues({});
  final storage = InMemorySecureStorage();
  final source = AuthLocalDataSource(
    storage,
    PreferencesStorage(await SharedPreferences.getInstance()),
  );
  return (source, storage);
}

AuthSession _session(String refreshToken) => AuthSession(
  token: 'access',
  refreshToken: refreshToken,
  role: 'CUSTOMER',
  actorId: 1,
  displayName: 'Sameer',
);

void main() {
  test('the login answer carries the refresh token', () {
    final session = AuthSessionModel.fromJson({
      'token': 'access',
      'refreshToken': 'refresh',
      'role': 'BARBER',
      'actorId': 5,
      'displayName': 'Men',
    });

    expect(session.refreshToken, 'refresh');
  });

  test('an older answer without a refresh token still parses', () {
    final session = AuthSessionModel.fromJson({'token': 'access'});

    expect(session.refreshToken, isEmpty);
  });

  test(
    'saving a session keeps the refresh token next to the access token',
    () async {
      final (source, storage) = await _source();

      await source.saveSession(_session('refresh'), '010', UserType.customer);

      expect(storage.values[SecureStorageKeys.userToken], 'access');
      expect(storage.values[SecureStorageKeys.refreshToken], 'refresh');
    },
  );

  test('a session without a refresh token clears a stale one', () async {
    final (source, storage) = await _source();
    await source.saveSession(_session('refresh'), '010', UserType.customer);

    await source.saveSession(_session(''), '010', UserType.customer);

    expect(storage.values.containsKey(SecureStorageKeys.refreshToken), isFalse);
  });

  test('logging out removes both tokens', () async {
    final (source, storage) = await _source();
    await source.saveSession(_session('refresh'), '010', UserType.customer);

    await source.clearSession();

    expect(storage.values, isEmpty);
  });
}
