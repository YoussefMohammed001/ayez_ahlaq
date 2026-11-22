import 'package:equatable/equatable.dart';
import '../../domain/entities/barber_loyalty_status.dart';

enum BarberLoyaltyStatusKind { initial, loading, success, failure }

class BarberLoyaltyState extends Equatable {
  final BarberLoyaltyStatusKind status;
  final BarberLoyaltyStatus? loyalty;
  final String? errorMessage;

  const BarberLoyaltyState({
    this.status = BarberLoyaltyStatusKind.initial,
    this.loyalty,
    this.errorMessage,
  });

  BarberLoyaltyState copyWith({
    BarberLoyaltyStatusKind? status,
    BarberLoyaltyStatus? loyalty,
    String? errorMessage,
  }) {
    return BarberLoyaltyState(
      status: status ?? this.status,
      loyalty: loyalty ?? this.loyalty,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, loyalty, errorMessage];
}
