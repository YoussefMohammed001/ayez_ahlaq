import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/loyalty_refresh_source.dart';
import '../../domain/use_cases/get_loyalty_cards_use_case.dart';
import 'loyalty_cards_state.dart';

class LoyaltyCardsCubit extends Cubit<LoyaltyCardsState> {
  final GetLoyaltyCardsUseCase _getCards;
  StreamSubscription<void>? _refreshSubscription;

  LoyaltyCardsCubit(this._getCards, [LoyaltyRefreshSource? refreshSource])
    : super(const LoyaltyCardsState()) {
    _refreshSubscription = refreshSource?.changes.listen(
      (_) => load(silent: true),
    );
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(state.copyWith(status: LoyaltyCardsStatus.loading));

    final result = await _getCards();
    if (isClosed) return;

    result.fold(
      (failure) {
        if (silent) return;
        emit(
          state.copyWith(
            status: LoyaltyCardsStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (cards) => emit(
        state.copyWith(status: LoyaltyCardsStatus.success, cards: cards),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _refreshSubscription?.cancel();
    return super.close();
  }
}
