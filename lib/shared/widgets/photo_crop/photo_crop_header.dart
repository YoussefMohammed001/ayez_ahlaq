import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/heading_styles.dart';
import '../../../core/theme/light_colors.dart';
import '../../../generated/l10n.dart';

class PhotoCropHeader extends StatelessWidget {
  final VoidCallback? onClose;

  const PhotoCropHeader({super.key, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 4.h),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: AppLightColors.text),
          ),
          Expanded(
            child: Text(
              S().cropPhotoTitle,
              textAlign: TextAlign.center,
              style: HeadingStyles.h4.copyWith(color: AppLightColors.text),
            ),
          ),
          SizedBox(width: 48.w),
        ],
      ),
    );
  }
}
