import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../generated/l10n.dart';

class LoyaltyShopBadge extends StatelessWidget {
  final int visitsRequired;

  const LoyaltyShopBadge({super.key, required this.visitsRequired});

  @override
  Widget build(BuildContext context) {
    final accent = context.semantic.accentStrong;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.card_giftcard_rounded, size: 14.r, color: accent),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            S().loyaltyShopBadge(visitsRequired),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }
}
