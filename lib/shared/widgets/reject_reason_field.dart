import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/extensions/ext_theme.dart';
import '../../core/widgets/app_input_decoration.dart';
import '../../generated/l10n.dart';

class RejectReasonField extends StatelessWidget {
  final TextEditingController controller;
  final bool showRequired;
  final VoidCallback onEdited;

  const RejectReasonField({
    super.key,
    required this.controller,
    required this.showRequired,
    required this.onEdited,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      style: TextStyle(color: context.colorScheme.onSurface, fontSize: 13.5.sp),
      onChanged: (_) => onEdited(),
      decoration: AppInputDecoration.build(
        context,
        S().rejectReasonHint,
      ).copyWith(errorText: showRequired ? S().field_required : null),
    );
  }
}
