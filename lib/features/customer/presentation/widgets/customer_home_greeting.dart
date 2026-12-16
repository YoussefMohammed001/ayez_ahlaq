import '../../../../core/helpers/greeting_label.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/greeting_avatar.dart';
import '../../../../shared/widgets/greeting_name_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/styles.dart';
import '../../../../shared/widgets/notifications_icon_button.dart';
import '../../../../core/extensions/ext_theme.dart';
import '../../notifications/presentation/widgets/customer_unseen_notifications_badge.dart';

class CustomerHomeGreeting extends StatelessWidget {
  final String name;
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationsTap;

  const CustomerHomeGreeting({
    super.key,
    required this.name,
    required this.onAvatarTap,
    required this.onNotificationsTap,
  });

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
              GreetingNameText(name: name),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        NotificationsIconButton(
          badge: const CustomerUnseenNotificationsBadge(),
          onTap: onNotificationsTap,
        ),
        SizedBox(width: 14.w),
        GestureDetector(
          onTap: onAvatarTap,
          child: GreetingAvatar(name: name),
        ),
      ],
    );
  }
}
