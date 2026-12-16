import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/store_order_item.dart';

class StoreLineItemRow extends StatelessWidget {
  final StoreOrderItem item;

  const StoreLineItemRow({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colorScheme.outline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    item.productName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (item.gift) ...[
                  SizedBox(width: 6.w),
                  Icon(
                    Icons.card_giftcard,
                    size: 14.r,
                    color: context.semantic.success,
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (item.hasUnitDiscount)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    Text(
                      S().currencyEgp(item.unitPrice),
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        color: context.colorScheme.onSurfaceVariant,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${item.quantity} × ${S().currencyEgp(item.effectiveUnitPrice)}',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (item.unitDiscountPercent != null) ...[
                      SizedBox(width: 4.w),
                      Text(
                        S().unitDiscountPercentLabel(item.unitDiscountPercent!),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: context.semantic.success,
                        ),
                      ),
                    ],
                  ],
                )
              else
                Text(
                  '${item.quantity} × ${S().currencyEgp(item.unitPrice)}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              SizedBox(height: 2.h),
              Text(
                S().currencyEgp(item.lineTotal),
                style: TextStyle(
                  fontSize: 13.sp,
                  color: context.semantic.accentSoft,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
