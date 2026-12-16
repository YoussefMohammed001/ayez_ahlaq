import 'package:flutter/material.dart';
import '../../../../../shared/widgets/reject_reason_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../manager/bookings_cubit.dart';

class RejectBookingSheet extends StatefulWidget {
  final int bookingId;

  const RejectBookingSheet({super.key, required this.bookingId});

  static Future<void> show(BuildContext context, int bookingId) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BookingsCubit>(),
        child: RejectBookingSheet(bookingId: bookingId),
      ),
    );
  }

  @override
  State<RejectBookingSheet> createState() => _RejectBookingSheetState();
}

class _RejectBookingSheetState extends State<RejectBookingSheet> {
  final _controller = TextEditingController();
  bool _submitting = false;
  bool _showRequired = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _controller.text.trim();
    if (_submitting) return;
    if (reason.isEmpty) {
      setState(() => _showRequired = true);
      return;
    }

    setState(() => _submitting = true);

    await context.read<BookingsCubit>().rejectBooking(widget.bookingId, reason);

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        0,
        20.w,
        MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: S().rejectReason),
          RejectReasonField(
            controller: _controller,
            showRequired: _showRequired,
            onEdited: () {
              if (_showRequired) setState(() => _showRequired = false);
            },
          ),
          SizedBox(height: 16.h),
          PrimaryCtaButton(
            label: S().confirmReject,
            isLoading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
