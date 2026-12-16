import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/routes/scoped_cubits/customer_scoped_cubits.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/widgets/success_screen_args.dart';
import '../../../loyalty/presentation/manager/shop_loyalty_cubit.dart';
import '../../../loyalty/presentation/widgets/booking_loyalty_reward_tile.dart';
import '../../../loyalty/presentation/widgets/loyalty_load_gate.dart';
import '../manager/booking_flow_cubit.dart';
import '../manager/booking_flow_state.dart';
import '../manager/my_bookings_state.dart';
import '../widgets/booking_confirm_dialog.dart';
import '../widgets/booking_submit_failure_handler.dart';
import '../widgets/booking_summary_card.dart';
import '../widgets/booking_summary_options.dart';

class BookingSummaryScreen extends StatefulWidget {
  const BookingSummaryScreen({super.key});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  final _noteController = TextEditingController();
  bool _checking = false;
  bool _useReward = true;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool _rewardApplies(BuildContext context, BookingFlowState state) {
    if (!_useReward) return false;
    final loyalty = context.read<ShopLoyaltyCubit>().state;
    final card = loyalty.rewardCardFor(state.barberId);
    return card?.rewardCovers(state.serviceTypeId) ?? false;
  }

  Future<void> _confirmAndSubmit(
    BuildContext context,
    BookingFlowCubit cubit,
  ) async {
    final known = myBookingsCubit.state;
    final loaded = known.status == MyBookingsStatus.success
        ? known.bookings
        : null;

    setState(() => _checking = loaded == null);
    final hasSameDayBooking = await cubit.hasSameDayBooking(loaded: loaded);
    if (!context.mounted) return;
    setState(() => _checking = false);

    final useReward = _rewardApplies(context, cubit.state);
    final confirmed = await BookingConfirmDialog.show(
      context,
      state: cubit.state,
      hasSameDayBooking: hasSameDayBooking,
      serviceFree: useReward,
    );
    if (!confirmed) return;

    cubit.setNote(_noteController.text.trim());
    cubit.submit(useLoyaltyReward: useReward);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().bookingSummaryTitle),
      body: LoyaltyLoadGate(
        enabled: context
            .read<BookingFlowCubit>()
            .state
            .shopDetail!
            .shop
            .loyaltyEnabled,
        builder: (_) => BlocConsumer<BookingFlowCubit, BookingFlowState>(
          listener: _onFlowChanged,
          builder: (context, state) => _content(context, state),
        ),
      ),
    );
  }

  void _onFlowChanged(BuildContext context, BookingFlowState state) {
    if (state.status == BookingFlowStatus.success) {
      context.go(
        Routes.successScreen,
        extra: SuccessScreenArgs(
          message: state.successMessage ?? S().bookingCreatedMessage,
          doneRoute: Routes.customerShell,
        ),
      );
    }
    BookingSubmitFailureHandler.handle(
      context,
      state,
      useLoyaltyReward: _rewardApplies(context, state),
    );
  }

  Widget _content(BuildContext context, BookingFlowState state) {
    final cubit = context.read<BookingFlowCubit>();
    context.watch<ShopLoyaltyCubit>();
    final free = _rewardApplies(context, state);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
            children: [
              BookingLoyaltyRewardTile(
                barberId: state.barberId,
                serviceTypeId: state.serviceTypeId,
                useReward: _useReward,
                onChanged: (value) => setState(() => _useReward = value),
              ),
              BookingSummaryCard(state: state, serviceFree: free),
              BookingSummaryOptions(
                state: state,
                cubit: cubit,
                serviceFree: free,
                noteController: _noteController,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
          child: PrimaryCtaButton(
            label: S().confirmBooking,
            isLoading:
                _checking || state.status == BookingFlowStatus.submitting,
            onPressed: () => _confirmAndSubmit(context, cubit),
          ),
        ),
      ],
    );
  }
}
