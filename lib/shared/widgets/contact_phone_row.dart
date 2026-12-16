import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/extensions/ext.dart';
import '../../core/extensions/ext_theme.dart';
import '../../core/helpers/external_url_launcher.dart';
import '../../core/helpers/phone_dial_format.dart';
import '../../core/theme/styles.dart';
import '../../core/widgets/custom_text.dart';
import '../../generated/l10n.dart';
import 'contact_action_button.dart';

class ContactPhoneRow extends StatelessWidget {
  final String label;
  final String phone;
  final bool showDivider;

  const ContactPhoneRow({
    super.key,
    required this.label,
    required this.phone,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: showDivider ? colors.outline : Colors.transparent,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  label,
                  style: font12w500,
                  color: colors.onSurfaceVariant,
                ),
                4.hSpace,
                AppText(
                  phone,
                  style: font14w600,
                  color: colors.onSurface,
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
          ContactActionButton(
            icon: Icons.call_outlined,
            label: S().contactCallAction,
            onTap: () => ExternalUrlLauncher.open(
              PhoneDialFormat.dialUri(phone).toString(),
              errorMessage: S().contactCallError,
            ),
          ),
        ],
      ),
    );
  }
}
