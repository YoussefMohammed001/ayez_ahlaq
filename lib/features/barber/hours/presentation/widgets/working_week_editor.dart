import 'package:flutter/material.dart';
import '../../domain/entities/working_day.dart';
import 'apply_hours_to_all_card.dart';
import 'working_day_row.dart';

class WorkingWeekEditor extends StatelessWidget {
  final List<WorkingDay> days;
  final void Function(int dayOfWeek, WorkingDay Function(WorkingDay) update)
  onUpdateDay;
  final void Function(String openTime, String closeTime) onApplyToAll;

  const WorkingWeekEditor({
    super.key,
    required this.days,
    required this.onUpdateDay,
    required this.onApplyToAll,
  });

  WorkingDay? get _reference =>
      days.where((day) => day.isOpen).firstOrNull ?? days.firstOrNull;

  @override
  Widget build(BuildContext context) {
    final reference = _reference;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (reference != null)
          ApplyHoursToAllCard(
            initialOpenTime: reference.openTime,
            initialCloseTime: reference.closeTime,
            onApply: onApplyToAll,
          ),
        for (final day in days)
          WorkingDayRow(
            day: day,
            onToggle: (value) =>
                onUpdateDay(day.dayOfWeek, (d) => d.copyWith(isOpen: value)),
            onOpenTimeChanged: (value) =>
                onUpdateDay(day.dayOfWeek, (d) => d.copyWith(openTime: value)),
            onCloseTimeChanged: (value) =>
                onUpdateDay(day.dayOfWeek, (d) => d.copyWith(closeTime: value)),
          ),
      ],
    );
  }
}
