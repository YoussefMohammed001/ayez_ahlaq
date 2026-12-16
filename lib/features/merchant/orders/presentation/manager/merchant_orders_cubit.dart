import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/failure.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/use_cases/accept_order_use_case.dart';
import '../../domain/use_cases/advance_order_status_use_case.dart';
import '../../domain/use_cases/get_order_use_case.dart';
import '../../domain/use_cases/get_orders_use_case.dart';
import '../../domain/use_cases/reject_order_use_case.dart';
import 'merchant_orders_state.dart';

class MerchantOrdersCubit extends Cubit<MerchantOrdersState> {
  final GetOrdersUseCase _getOrders;
  final GetOrderUseCase _getOrder;
  final AcceptOrderUseCase _acceptOrder;
  final RejectOrderUseCase _rejectOrder;
  final AdvanceOrderStatusUseCase _advanceStatus;

  MerchantOrdersCubit(
    this._getOrders,
    this._getOrder,
    this._acceptOrder,
    this._rejectOrder,
    this._advanceStatus,
  ) : super(const MerchantOrdersState());

  Future<void> loadOrders() async {
    final filter = state.filter;
    await Future.wait([
      _fetch(filter, clearOrders: false),
      if (filter != null) _refreshAll(),
    ]);
  }

  Future<void> _refreshAll() async {
    final result = await _getOrders();
    result.fold((_) {}, (orders) => emit(state.copyWith(allOrders: orders)));
  }

  Future<PurchaseOrder?> refreshOrder(int id) async {
    final result = await _getOrder(id);

    return result.fold((failure) => null, (order) {
      emit(
        state.copyWith(
          orders: _visibleWith(order),
          allOrders: _upsert(state.allOrders, order),
          updatingOrderId: state.updatingOrderId,
          errorMessage: state.errorMessage,
        ),
      );
      return order;
    });
  }

  Future<void> applyFilter(OrderStatus? status) async {
    if (status == state.filter) return;
    await _fetch(status, clearOrders: true);
  }

  Future<void> _fetch(OrderStatus? status, {required bool clearOrders}) async {
    emit(
      state.copyWith(
        status: OrdersStatus.loading,
        filter: status,
        clearFilter: status == null,
        orders: clearOrders ? const [] : null,
      ),
    );

    final result = await _getOrders(status: status);

    if (state.filter != status) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrdersStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (orders) => emit(
        state.copyWith(
          status: OrdersStatus.success,
          orders: orders,
          allOrders: status == null ? orders : null,
        ),
      ),
    );
  }

  Future<void> acceptOrder(int id) => _mutate(id, () => _acceptOrder(id));

  Future<void> rejectOrder(int id, String reason) =>
      _mutate(id, () => _rejectOrder(id, reason));

  Future<void> advanceStatus(int id, OrderStatus status) =>
      _mutate(id, () => _advanceStatus(id, status));

  Future<void> Function()? _lastMutation;

  Future<void> retryLastMutation() => _lastMutation?.call() ?? Future.value();

  Future<void> _mutate(
    int id,
    Future<Either<Failure, PurchaseOrder>> Function() action,
  ) async {
    _lastMutation = () => _mutate(id, action);
    emit(state.copyWith(updatingOrderId: id));

    final result = await action();

    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(errorMessage: failure.message));
      await refreshOrder(id);
      return;
    }

    result.fold(
      (_) {},
      (order) => emit(
        state.copyWith(
          orders: _visibleWith(order),
          allOrders: _upsert(state.allOrders, order),
        ),
      ),
    );
  }

  List<PurchaseOrder> _visibleWith(PurchaseOrder order) {
    final filter = state.filter;
    final withoutIt = state.orders.where((o) => o.id != order.id).toList();
    if (filter != null && order.status != filter) return withoutIt;
    return _upsert(state.orders, order);
  }

  List<PurchaseOrder> _upsert(List<PurchaseOrder> list, PurchaseOrder order) {
    if (!list.any((o) => o.id == order.id)) return [...list, order];
    return list.map((o) => o.id == order.id ? order : o).toList();
  }
}
