import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/use_cases/get_barber_loyalty_use_case.dart';
import 'barber_loyalty_state.dart';

class BarberLoyaltyCubit extends Cubit<BarberLoyaltyState> {
  final GetBarberLoyaltyUseCase _getStatus;

  BarberLoyaltyCubit(this._getStatus) : super(const BarberLoyaltyState());

  Future<void> load() async {
    emit(state.copyWith(status: BarberLoyaltyStatusKind.loading));

    final result = await _getStatus();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: BarberLoyaltyStatusKind.failure,
          errorMessage: failure.message,
        ),
      ),
      (loyalty) => emit(
        state.copyWith(
          status: BarberLoyaltyStatusKind.success,
          loyalty: loyalty,
        ),
      ),
    );
  }
}
