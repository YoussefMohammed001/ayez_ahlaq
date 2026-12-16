import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_title.dart';
import '../../generated/l10n.dart';
import 'contact_phone_row.dart';

class CustomerContactCard extends StatelessWidget {
  final String name;
  final String phone;

  const CustomerContactCard({
    super.key,
    required this.name,
    required this.phone,
  });

  @override
  Widget build(BuildContext context) {
    if (phone.trim().isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: S().contactCustomerTitle),
        AppCard(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 2.h),
          child: ContactPhoneRow(
            label: name.isEmpty ? S().avatarFallback : name,
            phone: phone,
            showDivider: false,
          ),
        ),
      ],
    );
  }
}
