import 'package:ayez_ahlaq/core/cache/secure_storage/secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemorySecureStorage extends Fake implements SecureStorage {
  final Map<SecureStorageKeys, String> values;

  InMemorySecureStorage([Map<SecureStorageKeys, String>? initial])
    : values = {...?initial};

  @override
  Future<String?> read(SecureStorageKeys key) async => values[key];

  @override
  Future<void> write(SecureStorageKeys key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(SecureStorageKeys key) async {
    values.remove(key);
  }
}
