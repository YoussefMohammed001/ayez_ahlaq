import 'dart:ui';
import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/error/safe_either.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => S.load(const Locale('ar')));

  test('a conversion that throws becomes a retryable failure', () {
    final Either<Failure, dynamic> response = const Right({'status': true});

    final result = response.mapSafe(
      (value) => (value['data'] as Map<String, dynamic>)['id'],
    );

    final failure = result.fold((f) => f, (_) => null);
    expect(failure, isNotNull);
    expect(failure!.retryable, isTrue);
    expect(failure.message, S().requestFailedRetry);
  });

  test('a good conversion passes through untouched', () {
    final Either<Failure, dynamic> response = const Right({'data': 3});

    final result = response.mapSafe((value) => value['data'] as int);

    expect(result.getOrElse(() => 0), 3);
  });

  test('flatMapSafe keeps an upstream failure as it is', () {
    final Either<Failure, dynamic> response = Left(
      Failure('boom', 500, const {}),
    );

    final result = response.flatMapSafe((_) => const Right(1));

    expect(result.fold((f) => f.message, (_) => ''), 'boom');
  });
}
