import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/helpers/show_confirm_dialog.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/customer_booking.dart';
import '../manager/reschedule_booking_cubit.dart';
import '../manager/reschedule_booking_state.dart';
import '../widgets/reschedule_confirm_summary.dart';
import '../widgets/slot_date_button.dart';
import '../widgets/slots_grid.dart';

class RescheduleBookingScreen extends StatefulWidget {
  final CustomerBooking booking;

  const RescheduleBookingScreen({super.key, required this.booking});

  @override
  State<RescheduleBookingScreen> createState() =>
      _RescheduleBookingScreenState();
}

class _RescheduleBookingScreenState extends State<RescheduleBookingScreen> {
  late DateTime _selectedDate =
      DateTime.tryParse(widget.booking.bookingDate) ?? DateTime.now();

  String get _formattedDate =>
      DateFormat('yyyy-MM-dd', 'en').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  void _loadSlots() {
    context.read<RescheduleBookingCubit>().loadSlots(
      widget.booking,
      _formattedDate,
    );
  }

  void _onDatePicked(DateTime picked) {
    setState(() => _selectedDate = picked);
    _loadSlots();
  }

  Future<void> _onSlotSelected(String slot) async {
    final cubit = context.read<RescheduleBookingCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: S().confirmReschedule,
      message: S().confirmRescheduleMessage,
      icon: Icons.event_repeat_rounded,
      isDestructive: false,
      content: RescheduleConfirmSummary(
        currentDate: widget.booking.bookingDate,
        currentTime: widget.booking.slotTime,
        newDate: _formattedDate,
        newTime: slot,
      ),
    );
    if (!confirmed || !mounted) return;

    final result = await cubit.reschedule(
      booking: widget.booking,
      date: _formattedDate,
      slotTime: slot,
    );
    if (!mounted) return;

    if (result == null) {
      showError(cubit.state.errorMessage ?? S().somethingWentWrong);
      return;
    }
    final (updated, message) = result;
    showSuccess(message.isEmpty ? S().rescheduleSuccess : message);
    context.pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().rescheduleBooking),
      body: Column(
        children: [
          SlotDateButton(date: _selectedDate, onPicked: _onDatePicked),
          Expanded(
            child: BlocBuilder<RescheduleBookingCubit, RescheduleBookingState>(
              builder: (context, state) {
                if (state.status == RescheduleBookingStatus.loadingSlots ||
                    state.isSubmitting) {
                  return const Center(child: CircularProgressIndicator());
                }

                return SlotsGrid(slots: state.slots, onSelect: _onSlotSelected);
              },
            ),
          ),
        ],
      ),
    );
  }
}
