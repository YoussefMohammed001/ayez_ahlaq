import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/loyalty_refresh_source.dart';
import '../../domain/use_cases/get_shop_loyalty_use_case.dart';
import 'shop_loyalty_state.dart';

class ShopLoyaltyCubit extends Cubit<ShopLoyaltyState> {
  final GetShopLoyaltyUseCase _getShop;
  StreamSubscription<void>? _refreshSubscription;
  int? _shopId;

  ShopLoyaltyCubit(this._getShop, [LoyaltyRefreshSource? refreshSource])
    : super(const ShopLoyaltyState()) {
    _refreshSubscription = refreshSource?.changes.listen((_) {
      final shopId = _shopId;
      if (shopId != null) load(shopId, silent: true);
    });
  }

  Future<void> load(int shopId, {bool silent = false}) async {
    _shopId = shopId;
    if (!silent) {
      emit(
        ShopLoyaltyState(
          status: ShopLoyaltyStatus.loading,
          loyalty: state.loyalty,
        ),
      );
    }

    final result = await _getShop(shopId);
    if (isClosed) return;

    result.fold(
      (_) {
        if (silent) return;
        emit(
          ShopLoyaltyState(
            status: ShopLoyaltyStatus.failure,
            loyalty: state.loyalty,
          ),
        );
      },
      (loyalty) => emit(
        ShopLoyaltyState(status: ShopLoyaltyStatus.success, loyalty: loyalty),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _refreshSubscription?.cancel();
    return super.close();
  }
}
