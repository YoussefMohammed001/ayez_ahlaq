import 'package:equatable/equatable.dart';
import 'loyalty_program_state.dart';

class BarberLoyaltyStatus extends Equatable {
  final bool enabled;
  final LoyaltyProgramState state;
  final String? message;
  final int visitsRequired;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? daysLeft;
  final bool autoRenew;
  final int customersTracked;

  const BarberLoyaltyStatus({
    required this.enabled,
    required this.state,
    required this.message,
    required this.visitsRequired,
    required this.startDate,
    required this.endDate,
    required this.daysLeft,
    required this.autoRenew,
    required this.customersTracked,
  });

  bool get isRunning => enabled && state == LoyaltyProgramState.active;

  @override
  List<Object?> get props => [
    enabled,
    state,
    message,
    visitsRequired,
    startDate,
    endDate,
    daysLeft,
    autoRenew,
    customersTracked,
  ];
}
