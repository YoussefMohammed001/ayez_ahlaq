import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/services/unresolved_nudge_policy.dart';
import '../../domain/use_cases/get_unresolved_count_use_case.dart';
import 'unresolved_nudge_state.dart';

class UnresolvedNudgeCubit extends Cubit<UnresolvedNudgeState> {
  final GetUnresolvedCountUseCase _getCount;
  final DateTime Function() _now;
  Future<void>? _running;

  UnresolvedNudgeCubit(this._getCount, [DateTime Function()? now])
    : _now = now ?? DateTime.now,
      super(const UnresolvedNudgeState());

  Future<void> check() => _running ??= _check();

  Future<void> _check() async {
    final now = _now();
    if (now.hour < UnresolvedNudgePolicy.startHour) return;

    final result = await _getCount();
    final count = result.getOrElse(() => 0);
    if (isClosed) return;

    emit(
      UnresolvedNudgeState(
        count: count,
        shouldShow: UnresolvedNudgePolicy.shouldShow(
          now: now,
          unresolvedCount: count,
        ),
      ),
    );
  }
}
