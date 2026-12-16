import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/di/sl.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/helpers/show_confirm_dialog.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../profile/presentation/manager/barber_profile_cubit.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/booking_settle_decision.dart';
import '../manager/booking_settle_cubit.dart';
import '../manager/booking_settle_state.dart';
import '../manager/bookings_cubit.dart';

class BookingSettleActions extends StatefulWidget {
  final Booking booking;

  const BookingSettleActions({super.key, required this.booking});

  @override
  State<BookingSettleActions> createState() => _BookingSettleActionsState();
}

class _BookingSettleActionsState extends State<BookingSettleActions> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndSubmit(
    BuildContext context,
    BookingSettleDecision decision,
  ) async {
    final done = decision == BookingSettleDecision.approve;
    final confirmed = await showConfirmDialog(
      context,
      title: S().settleConfirmTitle,
      message: done
          ? S().settleConfirmDoneMessage
          : S().settleConfirmNotDoneMessage,
      icon: done ? Icons.task_alt_rounded : Icons.event_busy_rounded,
      isDestructive: !done,
    );
    if (!confirmed || !context.mounted) return;

    context.read<BookingSettleCubit>().submit(
      widget.booking.id,
      decision,
      reason: done ? null : _reasonController.text,
    );
  }

  void _onResult(BuildContext context, BookingSettleState state) {
    if (state.status == BookingSettleStatus.success) {
      showSuccess(S().settleSuccess);
      context.read<BookingsCubit>().refreshBooking(widget.booking.id);
      context.pop();
    }
    if (state.status == BookingSettleStatus.failure &&
        state.errorMessage != null) {
      showError(state.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canClose = context.select<BarberProfileCubit, bool>(
      (cubit) => cubit.state.profile?.canCloseBookings ?? false,
    );
    if (!canClose) return const SizedBox.shrink();

    return BlocProvider(
      create: (_) => sl<BookingSettleCubit>(),
      child: BlocConsumer<BookingSettleCubit, BookingSettleState>(
        listener: _onResult,
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryCtaButton(
                label: S().settleApprove,
                isLoading: state.isSubmitting,
                onPressed: () =>
                    _confirmAndSubmit(context, BookingSettleDecision.approve),
              ),
              SizedBox(height: 16.h),
              AppTextField(
                controller: _reasonController,
                hint: S().settleCancelReasonHint,
              ),
              SizedBox(height: 10.h),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(48.h),
                  foregroundColor: context.semantic.warning,
                  side: BorderSide(color: context.semantic.warning),
                ),
                onPressed: state.isSubmitting
                    ? null
                    : () => _confirmAndSubmit(
                        context,
                        BookingSettleDecision.cancel,
                      ),
                child: Text(S().settleCancel),
              ),
            ],
          );
        },
      ),
    );
  }
}
