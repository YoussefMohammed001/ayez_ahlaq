import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../shops/presentation/widgets/shop_avatar.dart';
import '../../domain/entities/favorite_barber.dart';

class InviteAddedView extends StatelessWidget {
  final FavoriteBarber barber;
  final VoidCallback onViewShop;
  final VoidCallback onDone;

  const InviteAddedView({
    super.key,
    required this.barber,
    required this.onViewShop,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = context.semantic.accentStrong;

    return ListView(
      padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
      children: [
        Icon(Icons.favorite_rounded, size: 56.r, color: accent),
        SizedBox(height: 14.h),
        Text(
          S().inviteAddedTitle(barber.barberName),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17.sp,
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          S().inviteAddedBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5.sp, color: scheme.onSurfaceVariant),
        ),
        SizedBox(height: 22.h),
        AppCard(
          child: Row(
            children: [
              ShopAvatar(
                shopId: barber.shopId,
                shopName: barber.barberName,
                size: 52.r,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barber.barberName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      barber.shopName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.star_rounded,
                size: 16.r,
                color: context.semantic.accentSoft,
              ),
              SizedBox(width: 3.w),
              Text(
                barber.rating.toStringAsFixed(1),
                style: TextStyle(fontSize: 12.5.sp, color: scheme.onSurface),
              ),
            ],
          ),
        ),
        SizedBox(height: 26.h),
        PrimaryCtaButton(label: S().viewShopAction, onPressed: onViewShop),
        SizedBox(height: 10.h),
        TextButton(onPressed: onDone, child: Text(S().done)),
      ],
    );
  }
}
