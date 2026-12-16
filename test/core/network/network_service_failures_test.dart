import 'dart:convert';
import 'dart:typed_data';
import 'package:ayez_ahlaq/core/network/dio/network_service.dart';
import 'package:ayez_ahlaq/generated/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function() respond;

  _FakeAdapter(this.respond);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => respond();

  @override
  void close({bool force = false}) {}
}

ResponseBody _body(String text, int status) => ResponseBody.fromString(
  text,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

NetworkService _service(Future<ResponseBody> Function() respond) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
  dio.httpClientAdapter = _FakeAdapter(respond);
  return NetworkService(dio, () async => true);
}

void main() {
  setUpAll(() async {
    await S.load(const Locale('ar'));
  });

  test('an empty 200 body becomes a retryable failure', () async {
    final result = await _service(
      () async => _body('', 200),
    ).getData(endPoint: '/x');

    final failure = result.fold((f) => f, (_) => null);
    expect(failure, isNotNull);
    expect(failure!.retryable, isTrue);
    expect(failure.message, S().requestFailedRetry);
  });

  test('an empty json object is treated as an empty response', () async {
    final result = await _service(
      () async => _body('{}', 200),
    ).getData(endPoint: '/x');

    expect(result.isLeft(), isTrue);
  });

  test('an html page with status 200 is not accepted', () async {
    final result = await _service(
      () async => _body('<html>bad gateway</html>', 200),
    ).getData(endPoint: '/x');

    expect(result.isLeft(), isTrue);
  });

  test('a normal envelope passes through', () async {
    final result = await _service(
      () async => _body(
        jsonEncode({
          'status': true,
          'data': {'id': 1},
        }),
        200,
      ),
    ).getData(endPoint: '/x');

    expect(result.isRight(), isTrue);
  });

  test('a receive timeout asks to retry instead of saying offline', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.httpClientAdapter = _FakeAdapter(
      () async => throw DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.receiveTimeout,
      ),
    );

    final result = await NetworkService(
      dio,
      () async => true,
    ).getData(endPoint: '/x');
    final failure = result.fold((f) => f, (_) => null);

    expect(failure!.retryable, isTrue);
    expect(failure.message, S().requestFailedRetry);
  });
}
