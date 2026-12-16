import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/services_locator.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../generated/l10n.dart';
import '../../../home_service_requests/presentation/widgets/home_service_requests_tab_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../home_service_requests/presentation/manager/home_service_requests_cubit.dart';
import '../manager/bookings_cubit.dart';
import '../manager/unresolved_bookings_cubit.dart';
import '../manager/unresolved_bookings_state.dart';
import '../widgets/walk_in_sheet_launcher.dart';
import 'history_bookings_view.dart';
import 'pending_bookings_view.dart';
import 'queue_bookings_view.dart';
import 'unresolved_bookings_view.dart';

class BookingsHomeScreen extends StatefulWidget {
  const BookingsHomeScreen({super.key});

  @override
  State<BookingsHomeScreen> createState() => _BookingsHomeScreenState();
}

class _BookingsHomeScreenState extends State<BookingsHomeScreen>
    with SingleTickerProviderStateMixin {
  static const _unresolvedTab = 2;

  late final _controller = TabController(length: 5, vsync: this)
    ..addListener(_onTabChanged);
  final _unresolved = sl<UnresolvedBookingsCubit>();
  int _lastIndex = 0;

  void _onTabChanged() {
    setState(() {});
    if (_controller.index == _lastIndex) return;
    _lastIndex = _controller.index;
    _reloadSelectedTab();
  }

  void _reloadSelectedTab() {
    final bookings = context.read<BookingsCubit>();
    switch (_lastIndex) {
      case 0:
        bookings.loadPending(reset: true);
      case 1:
        bookings.loadQueue(reset: true);
      case _unresolvedTab:
        if (_unresolved.state.status != UnresolvedBookingsStatus.loading) {
          _unresolved.load(reset: true);
        }
      case 3:
        bookings.loadHistory(reset: true);
      case 4:
        context.read<HomeServiceRequestsCubit>().loadPending(reset: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _unresolved.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        title: S().bookingsTitle,
        viewLeading: false,
        bottom: TabBar(
          controller: _controller,
          isScrollable: true,
          tabs: [
            Tab(text: S().bookingsPendingTab),
            Tab(text: S().bookingsQueueTab),
            Tab(text: S().bookingsUnresolvedTab),
            Tab(text: S().bookingsHistoryTab),
            Tab(text: S().homeServiceRequestsTab),
          ],
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: [
          const PendingBookingsView(),
          const QueueBookingsView(),
          BlocProvider.value(
            value: _unresolved,
            child: UnresolvedBookingsView(bottomClearance: 36.h),
          ),
          const HistoryBookingsView(),
          const HomeServiceRequestsTabView(),
        ],
      ),
      floatingActionButton:
          BlocBuilder<UnresolvedBookingsCubit, UnresolvedBookingsState>(
            bloc: _unresolved,
            buildWhen: (previous, current) =>
                previous.hasDecisions != current.hasDecisions,
            builder: (context, state) {
              final settling =
                  _controller.index == _unresolvedTab && state.hasDecisions;
              if (settling) return const SizedBox.shrink();

              return FloatingActionButton(
                heroTag: 'addWalkInFab',
                onPressed: () => showAddWalkInSheet(context),
                child: const Icon(Icons.add_rounded),
              );
            },
          ),
    );
  }
}
