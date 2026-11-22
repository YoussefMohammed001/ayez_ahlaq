import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/sl.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../generated/l10n.dart';
import '../manager/unresolved_bookings_cubit.dart';
import 'unresolved_bookings_view.dart';

class UnresolvedBookingsScreen extends StatelessWidget {
  const UnresolvedBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().bookingsUnresolvedTab),
      body: BlocProvider(
        create: (_) => sl<UnresolvedBookingsCubit>(),
        child: const UnresolvedBookingsView(),
      ),
    );
  }
}
