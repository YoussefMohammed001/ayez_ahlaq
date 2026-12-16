import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/extensions/ext.dart';
import '../../core/extensions/ext_theme.dart';
import '../../core/helpers/external_url_launcher.dart';
import '../../core/helpers/maps_search_url.dart';
import '../../core/theme/styles.dart';
import '../../core/widgets/custom_text.dart';
import '../../generated/l10n.dart';
import 'contact_action_button.dart';

class ContactAddressRow extends StatelessWidget {
  final String label;
  final String address;
  final bool showDivider;

  const ContactAddressRow({
    super.key,
    required this.label,
    required this.address,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final mapsUrl = MapsSearchUrl.of(address);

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
                AppText(address, style: font14w600, color: colors.onSurface),
              ],
            ),
          ),
          if (mapsUrl != null)
            ContactActionButton(
              icon: Icons.map_outlined,
              label: S().contactMapAction,
              onTap: () => ExternalUrlLauncher.open(
                mapsUrl,
                errorMessage: S().contactMapError,
              ),
            ),
        ],
      ),
    );
  }
}
