import '../../domain/entities/barber_loyalty_status.dart';
import '../../domain/entities/loyalty_program_state.dart';

class BarberLoyaltyStatusModel extends BarberLoyaltyStatus {
  const BarberLoyaltyStatusModel({
    required super.enabled,
    required super.state,
    required super.message,
    required super.visitsRequired,
    required super.startDate,
    required super.endDate,
    required super.daysLeft,
    required super.autoRenew,
    required super.customersTracked,
  });

  factory BarberLoyaltyStatusModel.fromJson(Map<String, dynamic> json) {
    return BarberLoyaltyStatusModel(
      enabled: json['enabled'] as bool? ?? false,
      state: LoyaltyProgramState.fromApi(json['state'] as String?),
      message: json['message'] as String?,
      visitsRequired: (json['visitsRequired'] as num?)?.toInt() ?? 0,
      startDate: DateTime.tryParse(json['startDate'] as String? ?? ''),
      endDate: DateTime.tryParse(json['endDate'] as String? ?? ''),
      daysLeft: (json['daysLeft'] as num?)?.toInt(),
      autoRenew: json['autoRenew'] as bool? ?? false,
      customersTracked: (json['customersTracked'] as num?)?.toInt() ?? 0,
    );
  }
}
