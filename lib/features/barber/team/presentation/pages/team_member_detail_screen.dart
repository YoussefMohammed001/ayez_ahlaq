import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/avatar_circle.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/widgets/busy_error_listener.dart';
import '../../../../../shared/widgets/unsaved_changes_guard.dart';
import '../../../salary/presentation/widgets/member_salary_section.dart';
import '../manager/barber_team_cubit.dart';
import '../manager/member_hours_cubit.dart';
import '../manager/member_hours_state.dart';
import '../manager/team_member_detail_cubit.dart';
import '../manager/team_member_detail_state.dart';
import '../widgets/member_detail_sheets.dart';
import '../widgets/member_actions_menu.dart';
import '../widgets/member_clients_section.dart';
import '../widgets/member_earnings_section.dart';
import '../widgets/member_hours_section.dart';
import '../widgets/member_info_card.dart';
import '../widgets/member_permissions_section.dart';
import '../widgets/member_services_section.dart';

class TeamMemberDetailScreen extends StatelessWidget {
  const TeamMemberDetailScreen({super.key});

  Future<void> _block(BuildContext context) async {
    final cubit = context.read<TeamMemberDetailCubit>();
    await cubit.blockMember();
    if (context.mounted && cubit.state.errorMessage == null) {
      showSuccess(S().memberBlocked);
    }
  }

  Future<void> _activate(BuildContext context) async {
    final cubit = context.read<TeamMemberDetailCubit>();
    await cubit.activateMember();
    if (context.mounted && cubit.state.errorMessage == null) {
      showSuccess(S().memberActivated);
    }
  }

  Future<void> _deletePermanently(BuildContext context) async {
    final deleted = await context
        .read<TeamMemberDetailCubit>()
        .deleteMemberPermanently();
    if (!context.mounted) return;

    if (deleted) {
      showSuccess(S().memberDeletedPermanently);
      context.read<BarberTeamCubit>().loadTeam();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BusyErrorListener<TeamMemberDetailCubit, TeamMemberDetailState>(
      isBusy: (state) => state.isSubmitting,
      errorMessage: (state) => state.errorMessage,
      child: BlocSelector<MemberHoursCubit, MemberHoursState, bool>(
        selector: (state) => state.hasUnsavedChanges,
        builder: (context, hasChanges) => UnsavedChangesGuard(
          hasChanges: hasChanges,
          builder: (context, onBack) => Scaffold(
            appBar: AppTopBar(title: S().memberDetailTitle, onBack: onBack),
            body: BlocBuilder<TeamMemberDetailCubit, TeamMemberDetailState>(
              builder: (context, state) {
                final cubit = context.read<TeamMemberDetailCubit>();
                final member = state.member;

                if (state.status == TeamMemberDetailStatus.loading &&
                    member == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == TeamMemberDetailStatus.failure &&
                    member == null) {
                  return AppErrorState(
                    message: state.errorMessage,
                    onRetry: cubit.reload,
                  );
                }

                if (member == null) return const SizedBox.shrink();

                return ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
                  children: [
                    Center(
                      child: AvatarCircle(
                        initials: member.name.isEmpty
                            ? ''
                            : member.name.substring(0, 1),
                        size: 72.r,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Center(
                      child: Text(
                        member.name,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    MemberInfoCard(
                      member: member,
                      onAvailabilityChanged: cubit.setAvailability,
                    ),
                    MemberPermissionsSection(
                      permissions: member.permissions,
                      onChanged: cubit.setPermissions,
                    ),
                    MemberActionsMenu(
                      member: member,
                      onEdit: () => MemberDetailSheets.edit(context, member),
                      onResetPassword: () =>
                          MemberDetailSheets.resetPassword(context),
                      onBlock: () => _block(context),
                      onActivate: () => _activate(context),
                      onDeletePermanently: () => _deletePermanently(context),
                    ),
                    const MemberSalarySection(),
                    const MemberHoursSection(),
                    const MemberServicesSection(),
                    const MemberEarningsSection(),
                    const MemberClientsSection(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
