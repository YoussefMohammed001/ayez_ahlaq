import '../../../../core/routes/scoped_cubits/barber_scoped_cubits.dart';

class BarberStartupPrefetch {
  const BarberStartupPrefetch._();

  static const _budget = Duration(seconds: 4);

  static Future<void> beforeHome() async {
    await Future.wait<void>([
      barberProfileCubit.loadProfile(),
      unresolvedNudgeCubit.check(),
    ]).timeout(_budget, onTimeout: () => const []);
  }
}
