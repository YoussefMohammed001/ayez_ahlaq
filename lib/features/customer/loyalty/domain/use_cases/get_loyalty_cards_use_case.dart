import 'package:dartz/dartz.dart';
import '../../../../../core/error/failure.dart';
import '../entities/loyalty_card.dart';
import '../repos/i_loyalty_repo.dart';

class GetLoyaltyCardsUseCase {
  final ILoyaltyRepo _repo;

  GetLoyaltyCardsUseCase(this._repo);

  Future<Either<Failure, List<LoyaltyCard>>> call() => _repo.getCards();
}
