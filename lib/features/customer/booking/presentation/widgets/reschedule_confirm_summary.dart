import 'package:flutter/material.dart';
import '../../../../../core/helpers/app_date_time.dart';
import '../../../../../core/widgets/info_row.dart';
import '../../../../../generated/l10n.dart';

class RescheduleConfirmSummary extends StatelessWidget {
  final String currentDate;
  final String currentTime;
  final String newDate;
  final String newTime;

  const RescheduleConfirmSummary({
    super.key,
    required this.currentDate,
    required this.currentTime,
    required this.newDate,
    required this.newTime,
  });

  String _format(String date, String time) =>
      '$date · ${AppDateTime.formatHour(time)}';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InfoRow(
          icon: Icons.event_rounded,
          label: S().currentAppointment,
          value: _format(currentDate, currentTime),
        ),
        InfoRow(
          icon: Icons.event_repeat_rounded,
          label: S().newAppointment,
          value: _format(newDate, newTime),
          showDivider: false,
        ),
      ],
    );
  }
}
