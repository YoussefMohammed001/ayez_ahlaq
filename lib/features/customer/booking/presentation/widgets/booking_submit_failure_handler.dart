import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/helpers/show_retry_dialog.dart';
import '../manager/booking_flow_cubit.dart';
import '../manager/booking_flow_state.dart';

class BookingSubmitFailureHandler {
  const BookingSubmitFailureHandler._();

  static Future<void> handle(
    BuildContext context,
    BookingFlowState state, {
    required bool useLoyaltyReward,
  }) async {
    final message = state.errorMessage;
    if (state.status != BookingFlowStatus.failure || message == null) return;

    if (!state.errorRetryable) {
      showError(message);
      return;
    }

    final retry = await showRetryDialog(context, message: message);
    if (!retry || !context.mounted) return;
    context.read<BookingFlowCubit>().submit(useLoyaltyReward: useLoyaltyReward);
  }
}
