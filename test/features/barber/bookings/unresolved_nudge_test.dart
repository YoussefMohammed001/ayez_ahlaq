import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/entities/unresolved_bookings_page.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/repos/i_barber_booking_repo.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/services/unresolved_nudge_policy.dart';
import 'package:ayez_ahlaq/features/barber/bookings/domain/use_cases/get_unresolved_count_use_case.dart';
import 'package:ayez_ahlaq/features/barber/bookings/presentation/manager/unresolved_nudge_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo extends Fake implements IBarberBookingRepo {
  Either<Failure, UnresolvedBookingsPage> answer = const Right(
    UnresolvedBookingsPage(
      content: [],
      page: 0,
      size: 1,
      totalElements: 4,
      totalPages: 4,
    ),
  );
  int calls = 0;

  @override
  Future<Either<Failure, UnresolvedBookingsPage>> getUnresolvedBookings({
    required int page,
    required int size,
  }) async {
    calls++;
    return answer;
  }
}

UnresolvedNudgeCubit _cubit(_Repo repo, DateTime now) =>
    UnresolvedNudgeCubit(GetUnresolvedCountUseCase(repo), () => now);

void main() {
  group('policy', () {
    test('stays quiet before ten in the morning', () {
      expect(
        UnresolvedNudgePolicy.shouldShow(
          now: DateTime(2026, 11, 17, 9, 59),
          unresolvedCount: 3,
        ),
        isFalse,
      );
    });

    test('shows from ten whenever something is unresolved', () {
      expect(
        UnresolvedNudgePolicy.shouldShow(
          now: DateTime(2026, 11, 17, 10),
          unresolvedCount: 3,
        ),
        isTrue,
      );
    });

    test('stays quiet with nothing to settle', () {
      expect(
        UnresolvedNudgePolicy.shouldShow(
          now: DateTime(2026, 11, 17, 12),
          unresolvedCount: 0,
        ),
        isFalse,
      );
    });
  });

  group('cubit', () {
    test('asks to show with the count after ten', () async {
      final cubit = _cubit(_Repo(), DateTime(2026, 11, 17, 11));

      await cubit.check();

      expect(cubit.state.shouldShow, isTrue);
      expect(cubit.state.count, 4);
    });

    test('does not even call the server before ten', () async {
      final repo = _Repo();
      final cubit = _cubit(repo, DateTime(2026, 11, 17, 8));

      await cubit.check();

      expect(cubit.state.shouldShow, isFalse);
      expect(repo.calls, 0);
    });

    test('every opening of the app asks again while bookings remain', () async {
      final repo = _Repo();
      final now = DateTime(2026, 11, 17, 12);

      final firstOpening = _cubit(repo, now);
      await firstOpening.check();
      final secondOpening = _cubit(repo, now);
      await secondOpening.check();

      expect(firstOpening.state.shouldShow, isTrue);
      expect(secondOpening.state.shouldShow, isTrue);
      expect(repo.calls, 2);
    });

    test('once settled it stops showing on the next opening', () async {
      final repo = _Repo();
      final now = DateTime(2026, 11, 17, 12);
      await _cubit(repo, now).check();

      repo.answer = const Right(
        UnresolvedBookingsPage(
          content: [],
          page: 0,
          size: 1,
          totalElements: 0,
          totalPages: 0,
        ),
      );
      final next = _cubit(repo, now);
      await next.check();

      expect(next.state.shouldShow, isFalse);
    });

    test('checking twice in one opening asks the server only once', () async {
      final repo = _Repo();
      final cubit = _cubit(repo, DateTime(2026, 11, 17, 12));

      await Future.wait([cubit.check(), cubit.check()]);
      await cubit.check();

      expect(repo.calls, 1);
      expect(cubit.state.count, 4);
    });

    test('a failed check stays quiet', () async {
      final repo = _Repo()..answer = Left(Failure('offline', null, const {}));
      final cubit = _cubit(repo, DateTime(2026, 11, 17, 12));

      await cubit.check();

      expect(cubit.state.shouldShow, isFalse);
    });
  });
}
