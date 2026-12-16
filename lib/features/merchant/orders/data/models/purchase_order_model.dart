import '../../domain/entities/fulfilment_type.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/purchase_order.dart';
import 'order_item_model.dart';

class PurchaseOrderModel extends PurchaseOrder {
  const PurchaseOrderModel({
    required super.id,
    required super.code,
    required super.shopName,
    required super.barberName,
    required super.items,
    required super.subtotal,
    required super.orderDiscount,
    required super.total,
    required super.deliveryFee,
    required super.grandTotal,
    required super.status,
    required super.fulfilmentType,
    required super.nextStatuses,
    super.createdAt,
    super.orderDate,
    super.acceptedAt,
    super.rejectedAt,
    super.deliveredAt,
    super.cancelledAt,
    super.rejectionReason,
    super.cancellationNote,
    super.cancelledByAdminName,
    super.note,
    super.deliveryAddress,
    super.deliveryLat,
    super.deliveryLng,
    super.shopPhone,
    super.barberPhone,
    super.shopAddress,
    super.shopArea,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List?) ?? const [];
    final next = (json['nextStatuses'] as List?) ?? const [];
    final total = (json['total'] as num?)?.toInt() ?? 0;
    final deliveryFee = (json['deliveryFee'] as num?)?.toInt() ?? 0;

    return PurchaseOrderModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: json['code'] as String? ?? '#${json['id'] ?? ''}',
      shopName:
          json['shopName'] as String? ?? json['shop']?['name'] as String? ?? '',
      barberName:
          json['barberName'] as String? ??
          json['barber']?['name'] as String? ??
          '',
      items: items
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toInt() ?? total,
      orderDiscount: (json['orderDiscount'] as num?)?.toInt() ?? 0,
      total: total,
      deliveryFee: deliveryFee,
      grandTotal: (json['grandTotal'] as num?)?.toInt() ?? total + deliveryFee,
      status: OrderStatus.fromApi(json['status'] as String?),
      fulfilmentType: FulfilmentType.fromApi(
        json['fulfillmentType'] as String?,
      ),
      nextStatuses: next.map((e) => OrderStatus.fromApi(e as String?)).toList(),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      orderDate: DateTime.tryParse(json['orderDate'] as String? ?? ''),
      acceptedAt: DateTime.tryParse(json['acceptedAt'] as String? ?? ''),
      rejectedAt: DateTime.tryParse(json['rejectedAt'] as String? ?? ''),
      deliveredAt: DateTime.tryParse(json['deliveredAt'] as String? ?? ''),
      cancelledAt: DateTime.tryParse(json['cancelledAt'] as String? ?? ''),
      rejectionReason: json['rejectionReason'] as String?,
      cancellationNote: json['cancellationNote'] as String?,
      cancelledByAdminName: json['cancelledByAdminName'] as String?,
      note: json['note'] as String?,
      deliveryAddress: json['deliveryAddress'] as String?,
      deliveryLat: (json['deliveryLat'] as num?)?.toDouble(),
      deliveryLng: (json['deliveryLng'] as num?)?.toDouble(),
      shopPhone: json['shopPhone'] as String?,
      barberPhone: json['barberPhone'] as String?,
      shopAddress: json['shopAddress'] as String?,
      shopArea: json['shopArea'] as String?,
    );
  }
}
