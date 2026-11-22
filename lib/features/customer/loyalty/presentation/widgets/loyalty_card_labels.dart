import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';

extension LoyaltyCardLabels on LoyaltyCard {
  String get readyLabel {
    final service = rewardServiceName;
    return service == null
        ? S().loyaltyBarberFree
        : S().loyaltyBarberFreeFor(service);
  }
}
