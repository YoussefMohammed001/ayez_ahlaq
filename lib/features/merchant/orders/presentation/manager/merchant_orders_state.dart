import 'package:equatable/equatable.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/purchase_order.dart';

enum OrdersStatus { initial, loading, success, failure }

class MerchantOrdersState extends Equatable {
  final OrdersStatus status;
  final List<PurchaseOrder> orders;
  final List<PurchaseOrder> allOrders;
  final OrderStatus? filter;
  final String? errorMessage;
  final int? updatingOrderId;

  const MerchantOrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    List<PurchaseOrder>? allOrders,
    this.filter,
    this.errorMessage,
    this.updatingOrderId,
  }) : allOrders = allOrders ?? orders;

  List<PurchaseOrder> get pendingOrders =>
      allOrders.where((o) => o.status.needsDecision).toList();

  MerchantOrdersState copyWith({
    OrdersStatus? status,
    List<PurchaseOrder>? orders,
    List<PurchaseOrder>? allOrders,
    OrderStatus? filter,
    bool clearFilter = false,
    String? errorMessage,
    int? updatingOrderId,
  }) {
    return MerchantOrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      allOrders: allOrders ?? this.allOrders,
      filter: clearFilter ? null : (filter ?? this.filter),
      errorMessage: errorMessage,
      updatingOrderId: updatingOrderId,
    );
  }

  @override
  List<Object?> get props => [
    status,
    orders,
    allOrders,
    filter,
    errorMessage,
    updatingOrderId,
  ];
}
