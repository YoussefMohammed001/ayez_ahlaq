import '../../../../../core/cache/preferences_storage/preferences_storage.dart';
import '../../../../../core/cache/preferences_storage/preferences_storage_keys.dart';
import '../../../../../core/network/dio/network_service.dart';
import '../../../../../shared/user_type.dart';
import '../../../../merchant/attendance/data/apis/merchant_attendance_api.dart';
import '../../../../merchant/attendance/data/repos/merchant_attendance_repo.dart';
import '../../../../merchant/auth/domain/entities/merchant_account_kind.dart';
import '../../../attendance/data/apis/barber_attendance_api.dart';
import '../../../attendance/data/repos/barber_attendance_repo.dart';
import '../../../attendance/domain/repos/i_barber_attendance_repo.dart';

class AutoAttendanceRepoSelector {
  const AutoAttendanceRepoSelector._();

  static bool isSubMerchant(PreferencesStorage preferences) =>
      preferences.getString(key: PreferencesKeys.userType) ==
          UserType.merchant.name &&
      preferences.getString(key: PreferencesKeys.merchantAccountKind) ==
          MerchantAccountKind.subMerchant.name;

  static IBarberAttendanceRepo forNetwork(
    NetworkService network,
    PreferencesStorage preferences,
  ) => isSubMerchant(preferences)
      ? MerchantAttendanceRepo(MerchantAttendanceApi(network))
      : BarberAttendanceRepo(BarberAttendanceApi(network));
}
