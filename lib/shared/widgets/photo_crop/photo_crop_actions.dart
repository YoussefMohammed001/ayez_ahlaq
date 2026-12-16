import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/light_colors.dart';
import '../../../core/theme/styles.dart';
import '../../../core/widgets/primary_cta_button.dart';
import '../../../generated/l10n.dart';

class PhotoCropActions extends StatelessWidget {
  final String hint;
  final bool busy;
  final VoidCallback onDone;
  final VoidCallback onCancel;

  const PhotoCropActions({
    super.key,
    required this.hint,
    required this.busy,
    required this.onDone,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            hint,
            textAlign: TextAlign.center,
            style: font13w400.copyWith(color: AppLightColors.hint),
          ),
          SizedBox(height: 16.h),
          PrimaryCtaButton(
            label: S().done,
            isLoading: busy,
            onPressed: busy ? null : onDone,
          ),
          TextButton(
            onPressed: busy ? null : onCancel,
            child: Text(
              S().cancel,
              style: font14w600.copyWith(color: AppLightColors.hint),
            ),
          ),
        ],
      ),
    );
  }
}
