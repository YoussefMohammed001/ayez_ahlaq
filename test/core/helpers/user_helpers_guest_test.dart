import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:ayez_ahlaq/core/di/services_locator.dart';
import 'package:ayez_ahlaq/core/helpers/user_helpers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/in_memory_secure_storage.dart';

class FlakySecureStorage extends InMemorySecureStorage {
  int emptyReadsLeft;

  FlakySecureStorage(super.initial, this.emptyReadsLeft);

  @override
  Future<String?> read(SecureStorageKeys key) async {
    if (emptyReadsLeft > 0) {
      emptyReadsLeft--;
      return null;
    }
    return super.read(key);
  }
}

Future<void> _register(SecureStorage storage, int userId) async {
  SharedPreferences.setMockInitialValues({'userId': userId});
  final preferences = PreferencesStorage(await SharedPreferences.getInstance());
  await sl.reset();
  sl.registerSingleton<SecureStorage>(storage);
  sl.registerSingleton<PreferencesStorage>(preferences);
}

void main() {
  tearDown(() => sl.reset());

  test('no token and no saved session is a guest straight away', () async {
    await _register(InMemorySecureStorage(), 0);

    expect(await UserHelpers.isGuest(), isTrue);
  });

  test('a token means not a guest', () async {
    await _register(
      InMemorySecureStorage({SecureStorageKeys.userToken: 'abc'}),
      7,
    );

    expect(await UserHelpers.isGuest(), isFalse);
  });

  test('a flaky empty read with a saved session is retried', () async {
    final storage = FlakySecureStorage({SecureStorageKeys.userToken: 'abc'}, 2);
    await _register(storage, 7);

    expect(await UserHelpers.isGuest(), isFalse);
    expect(storage.emptyReadsLeft, 0);
  });

  test('a saved session without a token ends as a guest', () async {
    await _register(InMemorySecureStorage(), 7);

    expect(await UserHelpers.isGuest(), isTrue);
  });
}
