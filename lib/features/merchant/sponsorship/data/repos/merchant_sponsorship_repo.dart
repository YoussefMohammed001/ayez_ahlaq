import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../../../../../shared/sponsorship/sponsorship.dart';
import '../../../../../shared/sponsorship/sponsorship_model.dart';
import '../../domain/repos/i_merchant_sponsorship_repo.dart';
import '../apis/merchant_sponsorship_api.dart';
import '../../../../../core/error/safe_either.dart';

class MerchantSponsorshipRepo implements IMerchantSponsorshipRepo {
  final MerchantSponsorshipApi _api;

  MerchantSponsorshipRepo(this._api);

  @override
  Future<Either<Failure, Sponsorship>> getSponsorship() async {
    final result = await _api.getSponsorship();
    return result.mapSafe(_mapOne);
  }

  @override
  Future<Either<Failure, Sponsorship>> buySponsorship() async {
    final result = await _api.buySponsorship();
    return result.mapSafe(_mapOne);
  }

  Sponsorship _mapOne(dynamic response) {
    return SponsorshipModel.fromJson(
      response['data'] as Map<String, dynamic>? ?? const {},
    );
  }
}
