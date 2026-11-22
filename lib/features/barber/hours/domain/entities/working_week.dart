import 'working_day.dart';

extension WorkingWeek on List<WorkingDay> {
  bool get isValid => every((day) => !day.isOpen || !day.hasSameOpenAndClose);

  List<WorkingDay> withSameHours(String openTime, String closeTime) => [
    for (final day in this)
      day.copyWith(isOpen: true, openTime: openTime, closeTime: closeTime),
  ];
}
