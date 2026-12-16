import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../generated/l10n.dart';
import '../manager/booking_flow_cubit.dart';
import '../manager/booking_flow_state.dart';
import '../widgets/slot_date_button.dart';
import '../widgets/slots_grid.dart';
import '../widgets/slot_service_duration_note.dart';

class ChooseTimeScreen extends StatefulWidget {
  const ChooseTimeScreen({super.key});

  @override
  State<ChooseTimeScreen> createState() => _ChooseTimeScreenState();
}

class _ChooseTimeScreenState extends State<ChooseTimeScreen> {
  late DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  void _loadSlots() {
    final formatted = DateFormat('yyyy-MM-dd', 'en').format(_selectedDate);
    context.read<BookingFlowCubit>().loadSlots(formatted);
  }

  void _onDatePicked(DateTime picked) {
    setState(() => _selectedDate = picked);
    _loadSlots();
  }

  void _onSlotSelected(String slot) {
    context.read<BookingFlowCubit>().selectSlotTime(slot);
    context.push(Routes.customerBookingSummaryScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().chooseTimeTitle),
      body: Column(
        children: [
          SlotDateButton(date: _selectedDate, onPicked: _onDatePicked),
          Expanded(
            child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
              builder: (context, state) {
                if (state.status == BookingFlowStatus.loadingSlots) {
                  return const Center(child: CircularProgressIndicator());
                }

                final perBarber = state.slots?.perBarber ?? const [];
                final barber = perBarber
                    .where((b) => b.barberId == state.barberId)
                    .firstOrNull;
                final slots = state.autoSelect
                    ? state.slots?.anyBarberSlots ?? const []
                    : barber?.slots ?? const [];
                final durations = state.autoSelect
                    ? perBarber.map((b) => b.durationMinutes).toSet()
                    : {?barber?.durationMinutes};
                final serviceMinutes = durations.length == 1
                    ? durations.first
                    : null;

                return Column(
                  children: [
                    if (slots.isNotEmpty && serviceMinutes != null)
                      SlotServiceDurationNote(minutes: serviceMinutes),
                    Expanded(
                      child: SlotsGrid(
                        slots: slots,
                        selected: state.slotTime,
                        onSelect: _onSlotSelected,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
