import '../../../../../core/helpers/greeting_label.dart';
import 'package:flutter/material.dart';
import '../../../../../shared/widgets/greeting_avatar.dart';
import '../../../../../shared/widgets/greeting_name_text.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/styles.dart';
import '../../../../../shared/widgets/notifications_icon_button.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../notifications/presentation/widgets/unseen_notifications_badge.dart';

class DashboardGreeting extends StatelessWidget {
  final String businessName;
  final VoidCallback onProfileTap;
  final VoidCallback onNotificationsTap;

  const DashboardGreeting({
    super.key,
    required this.businessName,
    required this.onProfileTap,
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
              GreetingNameText(name: businessName),
            ],
          ),
        ),
        SizedBox(width: 12.w),
        NotificationsIconButton(
          badge: const UnseenNotificationsBadge(),
          onTap: onNotificationsTap,
        ),
        SizedBox(width: 14.w),
        GestureDetector(
          onTap: onProfileTap,
          child: GreetingAvatar(name: businessName),
        ),
      ],
    );
  }
}
