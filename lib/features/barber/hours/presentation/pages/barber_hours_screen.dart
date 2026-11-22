import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/widgets/unsaved_changes_guard.dart';
import '../../../../../shared/widgets/busy_error_listener.dart';
import '../../domain/entities/working_week.dart';
import '../manager/barber_hours_cubit.dart';
import '../manager/barber_hours_state.dart';
import '../widgets/working_week_editor.dart';

class BarberHoursScreen extends StatelessWidget {
  const BarberHoursScreen({super.key});

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<BarberHoursCubit>();
    final saved = await cubit.saveHours();

    if (!context.mounted) return;

    if (saved) showSuccess(S().hoursSaved);
  }

  @override
  Widget build(BuildContext context) {
    return BusyErrorListener<BarberHoursCubit, BarberHoursState>(
      isBusy: (state) => state.isSubmitting,
      errorMessage: (state) => state.errorMessage,
      child: BlocSelector<BarberHoursCubit, BarberHoursState, bool>(
        selector: (state) => state.hasUnsavedChanges,
        builder: (context, hasChanges) => UnsavedChangesGuard(
          hasChanges: hasChanges,
          builder: (context, onBack) => Scaffold(
            appBar: AppTopBar(title: S().workingHoursTitle, onBack: onBack),
            body: BlocBuilder<BarberHoursCubit, BarberHoursState>(
              builder: (context, state) {
                if (state.status == BarberHoursStatus.loading &&
                    state.days.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.status == BarberHoursStatus.failure &&
                    state.days.isEmpty) {
                  return AppErrorState(
                    message: state.errorMessage,
                    onRetry: context.read<BarberHoursCubit>().loadHours,
                  );
                }

                final cubit = context.read<BarberHoursCubit>();

                return ListView(
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
                  children: [
                    WorkingWeekEditor(
                      days: state.days,
                      onUpdateDay: cubit.updateDay,
                      onApplyToAll: cubit.applyToAllDays,
                    ),
                    SizedBox(height: 12.h),
                    PrimaryCtaButton(
                      label: S().save,
                      isLoading: state.isSubmitting,
                      onPressed: state.days.isValid
                          ? () => _submit(context)
                          : null,
                    ),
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
