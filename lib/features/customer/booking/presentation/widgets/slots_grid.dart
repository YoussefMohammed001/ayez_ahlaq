import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/app_empty_state.dart';
import '../../../../../generated/l10n.dart';
import 'slot_chip.dart';

class SlotsGrid extends StatelessWidget {
  final List<String> slots;
  final String? selected;
  final ValueChanged<String> onSelect;

  const SlotsGrid({
    super.key,
    required this.slots,
    required this.onSelect,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return AppEmptyState(
        icon: Icons.event_busy_rounded,
        title: S().noSlotsAvailable,
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 16.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10.h,
        crossAxisSpacing: 10.w,
        childAspectRatio: 2.2,
      ),
      itemCount: slots.length,
      itemBuilder: (_, index) {
        final slot = slots[index];
        return SlotChip(
          time: slot,
          selected: selected == slot,
          onTap: () => onSelect(slot),
        );
      },
    );
  }
}
