import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/helpers/phone_dial_format.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/widgets/contact_address_row.dart';
import '../../../../../shared/widgets/contact_phone_row.dart';
import '../../domain/entities/fulfilment_type.dart';
import '../../domain/entities/purchase_order.dart';

class OrderShopContactCard extends StatelessWidget {
  final PurchaseOrder order;

  const OrderShopContactCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final phones = _phonesOf(order);
    final location = order.fulfilmentType == FulfilmentType.delivery
        ? _locationOf(order)
        : null;
    if (phones.isEmpty && location == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: S().orderContactShopTitle),
        AppCard(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
          child: Column(
            children: [
              if (location != null)
                ContactAddressRow(
                  label: S().orderShopAddressLabel,
                  address: location,
                  showDivider: phones.isNotEmpty,
                ),
              for (var i = 0; i < phones.length; i++)
                ContactPhoneRow(
                  label: phones[i].$1,
                  phone: phones[i].$2,
                  showDivider: i != phones.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }

  static List<(String, String)> _phonesOf(PurchaseOrder order) {
    final candidates = <(String, String?)>[
      (S().orderShopPhoneLabel, order.shopPhone),
      (S().orderBarberPhoneLabel(order.barberName), order.barberPhone),
    ];
    final seen = <String>{};
    final phones = <(String, String)>[];

    for (final (label, phone) in candidates) {
      final key = PhoneDialFormat.international(phone);
      if (key == null || !seen.add(key)) continue;
      phones.add((label, phone!));
    }
    return phones;
  }

  static String? _locationOf(PurchaseOrder order) {
    final parts = [order.shopAddress, order.shopArea]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isEmpty ? null : parts.join('، ');
  }
}
