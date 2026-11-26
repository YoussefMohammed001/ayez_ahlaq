import 'package:flutter/material.dart';
import '../../core/widgets/info_row.dart';
import '../../generated/l10n.dart';
import 'product_confirm_details.dart';

class ProductConfirmSummary extends StatelessWidget {
  final ProductConfirmDetails details;

  const ProductConfirmSummary({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.photo_library_outlined, S().productImages, _images),
      (Icons.inventory_2_outlined, S().productName, details.name),
      (Icons.sell_outlined, S().brand, _orNotSpecified(details.brand)),
      (Icons.category_outlined, S().category, _category),
      (Icons.payments_outlined, S().unitPrice, S().currencyEgp(details.price)),
      (Icons.warehouse_outlined, S().stockQuantity, '${details.stock}'),
      (Icons.shopping_cart_outlined, S().minOrderQty, '${details.minOrderQty}'),
      (
        Icons.notes_rounded,
        S().productDescription,
        _orNotSpecified(details.description),
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          InfoRow(
            icon: rows[i].$1,
            label: rows[i].$2,
            value: rows[i].$3,
            showDivider: i < rows.length - 1,
          ),
      ],
    );
  }

  String get _images => details.imageCount == 0
      ? S().notSpecified
      : S().imagesCount(details.imageCount);

  String get _category => _orNotSpecified(details.categoryName ?? '');

  String _orNotSpecified(String value) =>
      value.isEmpty ? S().notSpecified : value;
}
