import 'package:dartz/dartz.dart';
import '../../generated/l10n.dart';
import '../helpers/safe_print.dart';
import 'failure.dart';

extension SafeEither<A> on Either<Failure, A> {
  Either<Failure, B> mapSafe<B>(B Function(A value) convert) =>
      flatMapSafe((value) => Right(convert(value)));

  Either<Failure, B> flatMapSafe<B>(
    Either<Failure, B> Function(A value) convert,
  ) {
    try {
      return flatMap(convert);
    } catch (error) {
      safePrint('Response could not be read => $error');
      return Left(
        Failure(S().requestFailedRetry, null, const {}, retryable: true),
      );
    }
  }
}
