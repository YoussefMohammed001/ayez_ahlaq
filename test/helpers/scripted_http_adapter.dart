import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';

typedef ScriptedHandler = FutureOr<ResponseBody> Function(RequestOptions);

class ScriptedHttpAdapter implements HttpClientAdapter {
  final ScriptedHandler handler;
  final List<RequestOptions> requests = [];

  ScriptedHttpAdapter(this.handler);

  static ResponseBody json(int status, Map<String, dynamic> body) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}
