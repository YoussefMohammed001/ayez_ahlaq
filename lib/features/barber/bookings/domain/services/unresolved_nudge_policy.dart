class UnresolvedNudgePolicy {
  const UnresolvedNudgePolicy._();

  static const int startHour = 10;

  static bool shouldShow({
    required DateTime now,
    required int unresolvedCount,
  }) => unresolvedCount > 0 && now.hour >= startHour;
}
