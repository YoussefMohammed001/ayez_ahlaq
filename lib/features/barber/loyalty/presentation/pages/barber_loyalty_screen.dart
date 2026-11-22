import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/list_skeleton.dart';
import '../../../../../core/widgets/refreshable_state_view.dart';
import '../../../../../generated/l10n.dart';
import '../manager/barber_loyalty_cubit.dart';
import '../manager/barber_loyalty_state.dart';
import '../widgets/barber_loyalty_details.dart';
import '../widgets/barber_loyalty_header.dart';

class BarberLoyaltyScreen extends StatelessWidget {
  const BarberLoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().barberLoyaltyTitle),
      body: BlocBuilder<BarberLoyaltyCubit, BarberLoyaltyState>(
        builder: (context, state) {
          final cubit = context.read<BarberLoyaltyCubit>();
          final loyalty = state.loyalty;

          if (loyalty == null &&
              state.status != BarberLoyaltyStatusKind.failure) {
            return const ListSkeleton(showLeading: false);
          }

          if (loyalty == null) {
            return RefreshableStateView(
              onRefresh: cubit.load,
              child: AppErrorState(
                message: state.errorMessage,
                onRetry: cubit.load,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
              children: [
                BarberLoyaltyHeader(loyalty: loyalty),
                if (loyalty.isRunning) ...[
                  SizedBox(height: 14.h),
                  BarberLoyaltyDetails(loyalty: loyalty),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
