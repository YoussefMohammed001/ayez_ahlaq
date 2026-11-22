import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/show_confirm_dialog.dart';
import '../../../../../generated/l10n.dart';
import '../manager/booking_flow_state.dart';
import 'booking_summary_card.dart';
import 'same_day_booking_warning.dart';

class BookingConfirmDialog {
  const BookingConfirmDialog._();

  static Future<bool> show(
    BuildContext context, {
    required BookingFlowState state,
    required bool hasSameDayBooking,
    required bool serviceFree,
  }) {
    return showConfirmDialog(
      context,
      title: S().confirmBooking,
      message: S().confirmBookingMessage,
      confirmLabel: hasSameDayBooking
          ? S().sameDayBookingConfirmLabel
          : S().confirmBooking,
      icon: Icons.event_available_rounded,
      isDestructive: false,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasSameDayBooking) ...[
            SameDayBookingWarning(date: state.date ?? ''),
            SizedBox(height: 10.h),
          ],
          BookingSummaryCard(state: state, serviceFree: serviceFree),
        ],
      ),
    );
  }
}
