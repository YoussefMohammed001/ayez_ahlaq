import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/core/network/constants/endpoints.dart';
import 'package:ayez_ahlaq/core/network/dio/network_service.dart';
import 'package:ayez_ahlaq/features/barber/services/data/apis/barber_services_api.dart';
import 'package:ayez_ahlaq/features/barber/services/data/repos/barber_services_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

class _Network implements NetworkService {
  final requests = <({String path, Map<String, dynamic>? query})>[];

  @override
  Future<Either<Failure, dynamic>> getData({
    required String endPoint,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    bool skipClientHeader = false,
  }) async {
    requests.add((path: endPoint, query: queryParameters));
    return const Right({
      'data': [
        {
          'id': 1,
          'serviceTypeId': 1,
          'name': 'قصة',
          'description': '',
          'price': 100,
          'durationMinutes': 30,
          'popular': false,
          'active': true,
        },
        {
          'id': 2,
          'serviceTypeId': 2,
          'name': 'ذقن',
          'description': '',
          'price': 80,
          'durationMinutes': 20,
          'popular': false,
          'active': false,
        },
      ],
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('the services list asks the server to include inactive ones', () async {
    final network = _Network();
    final repo = BarberServicesRepo(BarberServicesApi(network));

    final result = await repo.getServices();

    expect(network.requests.single.path, EndPoints.barberService);
    expect(network.requests.single.query, {'includeInactive': true});
    final services = result.getOrElse(() => []);
    expect(services.map((s) => s.active), [true, false]);
  });
}
