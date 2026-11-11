import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/sl.dart';
import '../../../../../generated/l10n.dart';
import '../../../../barber/auto_attendance/domain/use_cases/sync_auto_attendance_zone_use_case.dart';
import '../../../../../shared/widgets/blocking_gate.dart';
import '../../../team/presentation/manager/my_merchant_member_cubit.dart';
import '../../../team/presentation/manager/my_merchant_member_state.dart';
import '../../../team/presentation/pages/member_force_change_password_screen.dart';
import '../widgets/sub_merchant_permission_refresher.dart';
import '../widgets/sub_merchant_tabs.dart';

class SubMerchantShell extends StatefulWidget {
  final Future<void> Function() onLogout;
  final int initialIndex;

  const SubMerchantShell({
    super.key,
    required this.onLogout,
    this.initialIndex = 0,
  });

  @override
  State<SubMerchantShell> createState() => _SubMerchantShellState();
}

class _SubMerchantShellState extends State<SubMerchantShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MyMerchantMemberCubit>().load();
      sl<SyncAutoAttendanceZoneUseCase>()().catchError((_) {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return SubMerchantPermissionRefresher(
      child: BlocBuilder<MyMerchantMemberCubit, MyMerchantMemberState>(
        buildWhen: (previous, current) =>
            previous.mustChangePassword != current.mustChangePassword,
        builder: (context, state) => BlockingGate(
          isBlocked: state.mustChangePassword,
          title: S().forceChangePasswordTitle,
          onLogout: widget.onLogout,
          blockedBuilder: (_) => const MemberForceChangePasswordScreen(),
          builder: (_) => SubMerchantTabs(
            onLogout: widget.onLogout,
            initialIndex: widget.initialIndex,
          ),
        ),
      ),
    );
  }
}
