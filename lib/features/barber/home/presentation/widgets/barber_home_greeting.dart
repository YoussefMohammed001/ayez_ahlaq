import '../../../../../core/helpers/greeting_label.dart';
import 'package:flutter/material.dart';
import '../../../../../shared/widgets/greeting_avatar.dart';
import '../../../../../shared/widgets/greeting_name_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/styles.dart';
import '../../../../../shared/tour/tour_target.dart';
import '../../../../../shared/widgets/notifications_icon_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../notifications/presentation/widgets/unseen_notifications_badge.dart';
import '../../../profile/presentation/widgets/barber_shop_photo_avatar.dart';

class BarberHomeGreeting extends StatelessWidget {
  final String shopName;
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationsTap;
  final GlobalKey? notificationsTourKey;

  const BarberHomeGreeting({
    super.key,
    required this.shopName,
    required this.onAvatarTap,
    required this.onNotificationsTap,
    this.notificationsTourKey,
  });

  Widget _withTour(Widget bell) {
    final key = notificationsTourKey;
    if (key == null) return bell;
    return TourTarget(
      tourKey: key,
      title: S().tourNotificationsTitle,
      description: S().tourNotificationsBody,
      borderRadius: BorderRadius.circular(40),
      child: bell,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                GreetingLabel.now(),
                style: font12w400.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 2.h),
              GreetingNameText(name: shopName),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        _withTour(
          NotificationsIconButton(
            badge: const BarberUnseenNotificationsBadge(),
            onTap: onNotificationsTap,
          ),
        ),
        SizedBox(width: 14.w),
        GestureDetector(
          onTap: onAvatarTap,
          child: GreetingAvatar(
            name: shopName,
            builder: (initials, _) => BarberShopPhotoAvatar(
              initials: initials,
              canEdit: false,
              size: 44,
            ),
          ),
        ),
      ],
    );
  }
}
