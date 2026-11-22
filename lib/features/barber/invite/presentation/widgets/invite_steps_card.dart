import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../generated/l10n.dart';

class InviteStepsCard extends StatelessWidget {
  const InviteStepsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = [
      S().inviteStepShare,
      S().inviteStepEnter,
      S().inviteStepDone,
    ];
    final scheme = context.colorScheme;
    final accent = context.semantic.accentStrong;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S().inviteStepsTitle,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          SizedBox(height: 10.h),
          for (var index = 0; index < steps.length; index++)
            Padding(
              padding: EdgeInsets.only(
                bottom: index == steps.length - 1 ? 0 : 10.h,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 11.r,
                    backgroundColor: accent,
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: context.semantic.onAccent,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
