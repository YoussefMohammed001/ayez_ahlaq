import 'package:flutter/material.dart';
import '../../bookings/presentation/widgets/unresolved_bookings_nudge.dart';
import '../../ratings/presentation/widgets/merchant_rating_prompt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../profile/presentation/manager/barber_profile_state.dart';
import '../../profile/presentation/pages/barber_force_change_password_screen.dart';
import '../../profile/presentation/pages/barber_location_screen.dart';
import '../../../../shared/widgets/blocking_gate.dart';
import '../../tour/presentation/widgets/barber_tour_targets.dart';
import '../widgets/barber_data_loader.dart';
import '../widgets/barber_owner_shell_view.dart';
import 'barber_team_member_shell.dart';
import '../../auth/domain/entities/barber_account_kind.dart';
import '../../profile/domain/entities/barber_profile.dart';
import '../../profile/presentation/manager/barber_profile_cubit.dart';
import '../../../../core/helpers/user_helpers.dart';
import '../../../../generated/l10n.dart';

class BarberShell extends StatefulWidget {
  final Future<void> Function() onLogout;
  final int initialIndex;

  const BarberShell({super.key, required this.onLogout, this.initialIndex = 0});

  @override
  State<BarberShell> createState() => _BarberShellState();
}

class _BarberShellState extends State<BarberShell> {
  late int _index = widget.initialIndex;
  bool _startupPromptsScheduled = false;
  bool _ownerDataLoaded = false;
  final Set<int> _visitedTabs = {0};
  final _tour = BarberTourTargets();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      BarberDataLoader.loadCommon(context);
      if (!UserHelpers.barberAccountKind.isTeamMember) _loadOwnerData();
    });
  }

  void _loadOwnerData() {
    if (_ownerDataLoaded) return;
    _ownerDataLoaded = true;
    BarberDataLoader.loadOwner(context);
  }

  void _selectTab(int index) {
    if (_visitedTabs.add(index)) BarberDataLoader.loadTab(context, index);
    setState(() => _index = index);
  }

  void _syncAccountKind(BarberProfile profile) {
    final actual = profile.isTeamMember
        ? BarberAccountKind.teamMember
        : BarberAccountKind.owner;
    if (UserHelpers.barberAccountKind != actual) {
      UserHelpers.setBarberAccountKind(actual);
    }
    if (profile.owner && !_ownerDataLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadOwnerData();
      });
    }
  }

  void _scheduleStartupPrompts(BarberProfile? profile) {
    if (_startupPromptsScheduled ||
        profile == null ||
        profile.mustChangePassword ||
        profile.needsLocation) {
      return;
    }
    _startupPromptsScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (profile.canCloseBookings) {
        await UnresolvedBookingsNudge.checkAndShow(context);
      }
      if (mounted && profile.owner) {
        await MerchantRatingPrompt.checkAndShow(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarberProfileCubit, BarberProfileState>(
      buildWhen: (previous, current) => previous.profile != current.profile,
      builder: (context, profileState) {
        final profile = profileState.profile;
        if (profile != null) _syncAccountKind(profile);
        final isTeamMember =
            profile?.isTeamMember ?? UserHelpers.barberAccountKind.isTeamMember;
        _scheduleStartupPrompts(profile);
        return BlockingGate(
          isBlocked: profile != null && profile.mustChangePassword,
          title: S().forceChangePasswordTitle,
          onLogout: widget.onLogout,
          blockedBuilder: (_) => const BarberForceChangePasswordScreen(),
          builder: (_) => BlockingGate(
            isBlocked: profile != null && profile.needsLocation,
            title: S().locationTitle,
            onLogout: widget.onLogout,
            blockedBuilder: (_) =>
                BarberLocationScreen(profile: profile, blocking: true),
            builder: (_) => isTeamMember
                ? BarberTeamMemberShell(onLogout: widget.onLogout)
                : BarberOwnerShellView(
                    index: _index,
                    visitedTabs: _visitedTabs,
                    tour: _tour,
                    onSelectTab: _selectTab,
                    onLogout: widget.onLogout,
                  ),
          ),
        );
      },
    );
  }
}
