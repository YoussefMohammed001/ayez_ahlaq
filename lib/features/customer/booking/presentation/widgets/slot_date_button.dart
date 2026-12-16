import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class SlotDateButton extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onPicked;

  const SlotDateButton({super.key, required this.date, required this.onPicked});

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 4.h),
      child: OutlinedButton.icon(
        onPressed: () => _pick(context),
        icon: const Icon(Icons.calendar_today_rounded),
        label: Text(DateFormat('yyyy-MM-dd', 'en').format(date)),
      ),
    );
  }
}
