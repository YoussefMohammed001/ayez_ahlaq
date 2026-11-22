import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/helpers/show_confirm_dialog.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/routes/scoped_cubits/barber_scoped_cubits.dart';
import '../../../../../generated/l10n.dart';

class UnresolvedBookingsNudge {
  const UnresolvedBookingsNudge._();

  static Future<void> checkAndShow(BuildContext context) async {
    final cubit = unresolvedNudgeCubit;
    await cubit.check();

    if (!context.mounted || !cubit.state.shouldShow) return;

    final count = cubit.state.count;
    if (!context.mounted) return;

    final settleNow = await showConfirmDialog(
      context,
      title: S().unresolvedNudgeTitle,
      message: S().unresolvedNudgeMessage(count),
      confirmLabel: S().unresolvedNudgeConfirm,
      cancelLabel: S().unresolvedNudgeLater,
      icon: Icons.fact_check_outlined,
      isDestructive: false,
    );

    if (settleNow && context.mounted) {
      context.push(Routes.barberUnresolvedBookingsScreen);
    }
  }
}
