import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/theme/styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';

class BookingFreePaymentNote extends StatelessWidget {
  const BookingFreePaymentNote({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.semantic.accentStrong;

    return AppCard(
      borderColor: accent,
      padding: EdgeInsets.all(14.r),
      child: Row(
        children: [
          Icon(Icons.card_giftcard_rounded, color: accent, size: 20.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              S().loyaltyFreePaymentNote,
              style: font13w700.copyWith(color: accent),
            ),
          ),
        ],
      ),
    );
  }
}
