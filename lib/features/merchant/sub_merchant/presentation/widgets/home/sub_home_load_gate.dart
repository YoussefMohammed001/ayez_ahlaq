import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/widgets/latched_loading_switch.dart';
import '../../../../attendance/presentation/manager/member_attendance_cubit.dart';
import '../../../../orders/presentation/manager/merchant_orders_cubit.dart';
import '../../../../products/presentation/manager/merchant_products_cubit.dart';
import '../../../../team/presentation/manager/my_merchant_member_cubit.dart';
import '../../../../team/presentation/manager/my_schedule_cubit.dart';
import '../../helpers/sub_home_load_status.dart';
import 'sub_home_loading_placeholder.dart';

class SubHomeLoadGate extends StatelessWidget {
  final Widget child;

  const SubHomeLoadGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final waiting = SubHomeLoadStatus.isWaiting(
      member: context.watch<MyMerchantMemberCubit>().state,
      attendance: context.watch<MemberAttendanceCubit>().state,
      orders: context.watch<MerchantOrdersCubit>().state,
      products: context.watch<MerchantProductsCubit>().state,
      schedule: context.watch<MyScheduleCubit>().state,
    );

    return LatchedLoadingSwitch(
      waiting: waiting,
      placeholder: const SubHomeLoadingPlaceholder(),
      child: child,
    );
  }
}
