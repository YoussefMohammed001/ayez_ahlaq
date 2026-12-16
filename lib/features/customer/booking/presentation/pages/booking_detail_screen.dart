import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/list_skeleton.dart';
import '../../../../../core/widgets/refreshable_state_view.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/customer_booking_status.dart';
import '../manager/booking_detail_cubit.dart';
import '../manager/booking_detail_state.dart';
import '../widgets/booking_reschedule_button.dart';
import '../widgets/customer_booking_detail_card.dart';
import '../widgets/rate_booking_sheet.dart';

class BookingDetailScreen extends StatefulWidget {
  final int bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BookingDetailCubit>().loadBooking(widget.bookingId);
  }

  Future<void> _cancel() async {
    final cubit = context.read<BookingDetailCubit>();
    final success = await cubit.cancelBooking(widget.bookingId);
    if (!mounted) return;
    if (success) {
      showSuccess(S().bookingCancelledMessage);
    } else if (cubit.state.errorMessage != null) {
      showError(cubit.state.errorMessage!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().bookingDetailsTitle),
      body: BlocBuilder<BookingDetailCubit, BookingDetailState>(
        builder: (context, state) {
          final cubit = context.read<BookingDetailCubit>();
          Future<void> reload() =>
              cubit.loadBooking(widget.bookingId, isRefresh: true);

          if (state.status == BookingDetailStatus.loading &&
              state.booking == null) {
            return const ListSkeleton();
          }

          final booking = state.booking;
          if (state.status == BookingDetailStatus.failure && booking == null) {
            return RefreshableStateView(
              onRefresh: reload,
              child: AppErrorState(
                message: state.errorMessage,
                onRetry: reload,
              ),
            );
          }

          if (booking == null) return const SizedBox.shrink();

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
              children: [
                CustomerBookingDetailCard(booking: booking),
                if (booking.isSlotMissed) ...[
                  SizedBox(height: 20.h),
                  Text(
                    S().bookingSlotPassedMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (booking.canReschedule && !booking.hasStarted)
                  BookingRescheduleButton(
                    booking: booking,
                    onRescheduled: cubit.applyBooking,
                  ),
                if (booking.canCancel) ...[
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.semantic.warning,
                      foregroundColor:
                          context.colorScheme.surfaceContainerLowest,
                      minimumSize: Size.fromHeight(52.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: state.isCancelling ? null : _cancel,
                    child: state.isCancelling
                        ? SizedBox(
                            width: 18.r,
                            height: 18.r,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.colorScheme.surfaceContainerLowest,
                            ),
                          )
                        : Text(S().cancelBooking),
                  ),
                ],
                if (booking.status == CustomerBookingStatus.done &&
                    (!booking.ratedBarber || !booking.ratedShop)) ...[
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () => RateBookingSheet.show(context, booking),
                    child: Text(S().rateBooking),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
