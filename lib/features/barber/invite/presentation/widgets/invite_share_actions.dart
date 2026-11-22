import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../../core/helpers/alerts.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';

class InviteShareActions extends StatelessWidget {
  final String code;

  const InviteShareActions({super.key, required this.code});

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: code));
    showSuccess(S().inviteCodeCopied);
  }

  Future<void> _share() => SharePlus.instance.share(
    ShareParams(text: S().inviteShareMessage(S().appName, code)),
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            onPressed: _copy,
            icon: Icon(Icons.copy_rounded, size: 18.r),
            label: Text(S().copyInviteCode),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: PrimaryCtaButton(
            label: S().shareInviteCode,
            onPressed: _share,
          ),
        ),
      ],
    );
  }
}
