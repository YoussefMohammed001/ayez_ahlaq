import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage.dart';
import 'package:ayez_ahlaq/core/cache/preferences_storage/preferences_storage_keys.dart';
import 'package:ayez_ahlaq/features/barber/auto_attendance/data/services/auto_attendance_repo_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PreferencesStorage> _storage(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return PreferencesStorage(await SharedPreferences.getInstance());
}

void main() {
  final userType = PreferencesKeys.userType.name;
  final kind = PreferencesKeys.merchantAccountKind.name;

  test('a sub-merchant uses the merchant attendance endpoints', () async {
    final storage = await _storage({userType: 'merchant', kind: 'subMerchant'});

    expect(AutoAttendanceRepoSelector.isSubMerchant(storage), isTrue);
  });

  test('a merchant owner is not treated as a team member', () async {
    final storage = await _storage({userType: 'merchant', kind: 'owner'});

    expect(AutoAttendanceRepoSelector.isSubMerchant(storage), isFalse);
  });

  test('a barber keeps the barber endpoints even with a stale kind', () async {
    final storage = await _storage({userType: 'barber', kind: 'subMerchant'});

    expect(AutoAttendanceRepoSelector.isSubMerchant(storage), isFalse);
  });

  test('nothing saved falls back to the barber endpoints', () async {
    final storage = await _storage({});

    expect(AutoAttendanceRepoSelector.isSubMerchant(storage), isFalse);
  });
}
