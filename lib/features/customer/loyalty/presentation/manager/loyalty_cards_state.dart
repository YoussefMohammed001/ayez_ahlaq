import 'package:equatable/equatable.dart';
import '../../domain/entities/loyalty_card.dart';

enum LoyaltyCardsStatus { initial, loading, success, failure }

class LoyaltyCardsState extends Equatable {
  final LoyaltyCardsStatus status;
  final List<LoyaltyCard> cards;
  final String? errorMessage;

  const LoyaltyCardsState({
    this.status = LoyaltyCardsStatus.initial,
    this.cards = const [],
    this.errorMessage,
  });

  LoyaltyCardsState copyWith({
    LoyaltyCardsStatus? status,
    List<LoyaltyCard>? cards,
    String? errorMessage,
  }) {
    return LoyaltyCardsState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, cards, errorMessage];
}
