import 'package:ayez_ahlaq/core/error/failure.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/entities/fulfilment_type.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/entities/order_status.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/entities/purchase_order.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/repos/i_merchant_orders_repo.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/use_cases/accept_order_use_case.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/use_cases/advance_order_status_use_case.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/use_cases/get_order_use_case.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/use_cases/get_orders_use_case.dart';
import 'package:ayez_ahlaq/features/merchant/orders/domain/use_cases/reject_order_use_case.dart';
import 'package:ayez_ahlaq/features/merchant/orders/presentation/manager/merchant_orders_cubit.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';

PurchaseOrder _order(int id, OrderStatus status) => PurchaseOrder(
  id: id,
  code: 'PO-$id',
  shopName: 'shop',
  barberName: 'barber',
  items: const [],
  subtotal: 100,
  orderDiscount: 0,
  total: 100,
  status: status,
  fulfilmentType: FulfilmentType.pickupAtBranch,
  nextStatuses: const [],
  deliveryFee: 0,
  grandTotal: 100,
);

class _Repo implements IMerchantOrdersRepo {
  final Map<int, PurchaseOrder> server;

  _Repo(this.server);

  @override
  Future<Either<Failure, List<PurchaseOrder>>> getOrders({
    OrderStatus? status,
  }) async => Right(
    server.values.where((o) => status == null || o.status == status).toList(),
  );

  @override
  Future<Either<Failure, PurchaseOrder>> getOrder(int id) async =>
      Right(server[id]!);

  @override
  Future<Either<Failure, PurchaseOrder>> acceptOrder(int id) async {
    if (server[id]!.status != OrderStatus.pending) {
      return Left(Failure('already handled', 400, const {}));
    }
    server[id] = _order(id, OrderStatus.accepted);
    return Right(server[id]!);
  }

  @override
  Future<Either<Failure, PurchaseOrder>> rejectOrder(
    int id,
    String reason,
  ) async {
    server[id] = _order(id, OrderStatus.rejected);
    return Right(server[id]!);
  }

  @override
  Future<Either<Failure, PurchaseOrder>> advanceStatus(
    int id,
    OrderStatus status,
  ) async {
    server[id] = _order(id, status);
    return Right(server[id]!);
  }
}

MerchantOrdersCubit _cubit(Map<int, PurchaseOrder> server) {
  final repo = _Repo(server);
  return MerchantOrdersCubit(
    GetOrdersUseCase(repo),
    GetOrderUseCase(repo),
    AcceptOrderUseCase(repo),
    RejectOrderUseCase(repo),
    AdvanceOrderStatusUseCase(repo),
  );
}

void main() {
  late Map<int, PurchaseOrder> server;

  setUp(
    () => server = {
      1: _order(1, OrderStatus.pending),
      2: _order(2, OrderStatus.delivered),
    },
  );

  test(
    'accepting under the pending filter removes it from that list',
    () async {
      final cubit = _cubit(server);
      await cubit.applyFilter(OrderStatus.pending);

      await cubit.acceptOrder(1);

      expect(cubit.state.orders.map((o) => o.id), isNot(contains(1)));
      await cubit.close();
    },
  );

  test(
    'opening an order that the filter hides does not add it to the list',
    () async {
      final cubit = _cubit(server);
      await cubit.applyFilter(OrderStatus.pending);

      await cubit.refreshOrder(2);

      expect(cubit.state.orders.map((o) => o.id), [1]);
      await cubit.close();
    },
  );

  test(
    'the sub home counts do not change when the orders tab is filtered',
    () async {
      final cubit = _cubit(server);
      await cubit.loadOrders();
      final before = cubit.state.allOrders.map((o) => o.id).toList()..sort();

      await cubit.applyFilter(OrderStatus.delivered);

      expect(cubit.state.allOrders.map((o) => o.id).toList()..sort(), before);
      await cubit.close();
    },
  );
  group('after a status change', _moreTests);

  test('a refused action shows the real status of the order', () async {
    final cubit = _cubit(server);
    await cubit.loadOrders();
    server[1] = _order(1, OrderStatus.accepted);

    await cubit.acceptOrder(1);

    expect(cubit.state.errorMessage, 'already handled');
    expect(cubit.state.updatingOrderId, isNull);
    expect(
      cubit.state.allOrders.firstWhere((o) => o.id == 1).status,
      OrderStatus.accepted,
    );
    await cubit.close();
  });
}

void _moreTests() {
  late Map<int, PurchaseOrder> server;

  setUp(() => server = {1: _order(1, OrderStatus.pending)});

  test(
    'the order keeps its newest status in the full list after accept',
    () async {
      final cubit = _cubit(server);
      await cubit.applyFilter(OrderStatus.pending);

      await cubit.acceptOrder(1);

      expect(
        cubit.state.allOrders.firstWhere((o) => o.id == 1).status,
        OrderStatus.accepted,
      );
      await cubit.close();
    },
  );

  test('refreshing the filtered list also refreshes the full list', () async {
    final cubit = _cubit(server);
    await cubit.loadOrders();
    await cubit.applyFilter(OrderStatus.delivered);
    server[2] = _order(2, OrderStatus.pending);

    await cubit.loadOrders();

    expect(cubit.state.allOrders.map((o) => o.id), containsAll([1, 2]));
    expect(cubit.state.orders, isEmpty);
    await cubit.close();
  });
}
