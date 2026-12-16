import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/customer_booking.dart';

class BookingRescheduleButton extends StatelessWidget {
  final CustomerBooking booking;
  final ValueChanged<CustomerBooking> onRescheduled;

  const BookingRescheduleButton({
    super.key,
    required this.booking,
    required this.onRescheduled,
  });

  Future<void> _open(BuildContext context) async {
    final updated = await context.push<CustomerBooking>(
      Routes.customerRescheduleBookingScreen,
      extra: booking,
    );
    if (updated != null) onRescheduled(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: Size.fromHeight(52.h)),
        onPressed: () => _open(context),
        icon: const Icon(Icons.event_repeat_rounded),
        label: Text(S().rescheduleBooking),
      ),
    );
  }
}
