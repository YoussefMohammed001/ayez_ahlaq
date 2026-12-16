import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../core/network/response_guard.dart';
import '../../domain/entities/notification_page.dart';
import '../../domain/repos/i_merchant_notifications_repo.dart';
import '../apis/merchant_notifications_api.dart';
import '../models/notification_page_model.dart';
import '../../../../../core/error/safe_either.dart';

class MerchantNotificationsRepo implements IMerchantNotificationsRepo {
  final MerchantNotificationsApi _api;

  MerchantNotificationsRepo(this._api);

  @override
  Future<Either<Failure, NotificationPage>> getNotifications({
    required int page,
    required int size,
  }) async {
    final result = await _api.getNotifications(page: page, size: size);
    return result.flatMapSafe(
      (response) =>
          requireDataMap(response).map(NotificationPageModel.fromJson),
    );
  }

  @override
  Future<Either<Failure, int>> getUnseenCount() async {
    final result = await _api.getUnseenCount();
    return result.flatMapSafe(
      (response) => requireDataMap(
        response,
      ).map((data) => (data['count'] as num?)?.toInt() ?? 0),
    );
  }

  @override
  Future<Either<Failure, Unit>> markAllSeen() async {
    final result = await _api.markAllSeen();
    return result.mapSafe((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> markSeen(int id) async {
    final result = await _api.markSeen(id);
    return result.mapSafe((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> markClicked(int id) async {
    final result = await _api.markClicked(id);
    return result.mapSafe((_) => unit);
  }
}
