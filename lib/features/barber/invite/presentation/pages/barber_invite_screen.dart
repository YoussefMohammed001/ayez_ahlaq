import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/helpers/show_confirm_dialog.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/list_skeleton.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/widgets/busy_error_listener.dart';
import '../manager/barber_invite_cubit.dart';
import '../manager/barber_invite_state.dart';
import '../widgets/invite_code_display.dart';
import '../widgets/invite_share_actions.dart';
import '../widgets/invite_steps_card.dart';

class BarberInviteScreen extends StatelessWidget {
  const BarberInviteScreen({super.key});

  Future<void> _regenerate(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: S().regenerateInviteTitle,
      message: S().regenerateInviteConfirm,
      confirmLabel: S().regenerateInviteTitle,
      icon: Icons.refresh_rounded,
    );

    if (!confirmed || !context.mounted) return;

    final cubit = context.read<BarberInviteCubit>();
    final regenerated = await cubit.regenerate();

    if (!context.mounted || !regenerated) return;

    showSuccess(S().inviteRegenerated);
  }

  @override
  Widget build(BuildContext context) {
    return BusyErrorListener<BarberInviteCubit, BarberInviteState>(
      isBusy: (state) => state.isRegenerating,
      errorMessage: (state) => state.errorMessage,
      child: Scaffold(
        appBar: AppTopBar(title: S().inviteTitle),
        body: BlocBuilder<BarberInviteCubit, BarberInviteState>(
          builder: (context, state) {
            final invite = state.invite;

            if (state.status == BarberInviteStatus.loading && invite == null) {
              return const ListSkeleton();
            }

            if (state.status == BarberInviteStatus.failure && invite == null) {
              return AppErrorState(
                message: state.errorMessage,
                onRetry: context.read<BarberInviteCubit>().loadInvite,
              );
            }

            if (invite == null) return const SizedBox.shrink();

            return ListView(
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
              children: [
                Text(
                  S().inviteNote,
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    height: 1.8,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 16.h),
                InviteCodeDisplay(code: invite.code),
                SizedBox(height: 14.h),
                InviteShareActions(code: invite.code),
                SizedBox(height: 18.h),
                const InviteStepsCard(),
                SizedBox(height: 18.h),
                Text(
                  S().inviteCustomersCount(invite.favoriteCount),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 22.h),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.fromHeight(48.h),
                    foregroundColor: context.semantic.warning,
                    side: BorderSide(color: context.semantic.warning),
                  ),
                  onPressed: state.isRegenerating
                      ? null
                      : () => _regenerate(context),
                  child: Text(S().regenerateInviteTitle),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
