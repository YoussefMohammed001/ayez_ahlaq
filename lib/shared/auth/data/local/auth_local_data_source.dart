import '../../../../core/cache/preferences_storage/preferences_storage.dart';
import '../../../../core/cache/preferences_storage/preferences_storage_keys.dart';
import '../../../../core/cache/secure_storage/secure_storage.dart';
import '../../../../features/merchant/auth/domain/entities/merchant_account_kind.dart';
import '../../../user_type.dart';
import '../../domain/entities/auth_session.dart';

class AuthLocalDataSource {
  final SecureStorage _secureStorage;
  final PreferencesStorage _preferencesStorage;

  final void Function()? _onSessionSaved;

  AuthLocalDataSource(
    this._secureStorage,
    this._preferencesStorage, {
    void Function()? onSessionSaved,
  }) : _onSessionSaved = onSessionSaved;

  Future<void> saveSession(
    AuthSession session,
    String phone,
    UserType userType,
  ) async {
    await _secureStorage.write(SecureStorageKeys.userToken, session.token);
    await _saveRefreshToken(session.refreshToken);
    await _preferencesStorage.putInt(
      key: PreferencesKeys.userId,
      value: session.actorId,
    );
    await _preferencesStorage.putString(
      key: PreferencesKeys.phone,
      value: phone,
    );
    await _preferencesStorage.putString(
      key: PreferencesKeys.name,
      value: session.displayName,
    );
    await _preferencesStorage.putString(
      key: PreferencesKeys.userType,
      value: userType.name,
    );
    await _preferencesStorage.putString(
      key: PreferencesKeys.fcmToken,
      value: '',
    );
    _onSessionSaved?.call();
  }

  Future<void> _saveRefreshToken(String refreshToken) {
    return refreshToken.isEmpty
        ? _secureStorage.delete(SecureStorageKeys.refreshToken)
        : _secureStorage.write(SecureStorageKeys.refreshToken, refreshToken);
  }

  Future<void> saveMerchantAccountKind(MerchantAccountKind kind) {
    return _preferencesStorage.putString(
      key: PreferencesKeys.merchantAccountKind,
      value: kind.name,
    );
  }

  Future<bool> isLoggedIn() async {
    final token = await _secureStorage.read(SecureStorageKeys.userToken);
    return token != null && token.isNotEmpty;
  }

  ({String name, String phone}) getCachedIdentity() {
    return (
      name: _preferencesStorage.getString(key: PreferencesKeys.name),
      phone: _preferencesStorage.getString(key: PreferencesKeys.phone),
    );
  }

  Future<void> clearSession() async {
    await _secureStorage.delete(SecureStorageKeys.userToken);
    await _secureStorage.delete(SecureStorageKeys.refreshToken);
    await _preferencesStorage.putInt(key: PreferencesKeys.userId, value: 0);
    await _preferencesStorage.putString(key: PreferencesKeys.name, value: '');
    await saveMerchantAccountKind(MerchantAccountKind.owner);
  }
}
