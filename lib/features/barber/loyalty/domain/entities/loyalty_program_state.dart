enum LoyaltyProgramState {
  none,
  active,
  other;

  static LoyaltyProgramState fromApi(String? value) => switch (value) {
    'ACTIVE' => LoyaltyProgramState.active,
    'NONE' || null || '' => LoyaltyProgramState.none,
    _ => LoyaltyProgramState.other,
  };
}
