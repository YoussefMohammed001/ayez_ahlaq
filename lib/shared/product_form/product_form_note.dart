import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/extensions/ext_theme.dart';

class ProductFormNote extends StatelessWidget {
  final String text;

  const ProductFormNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5.sp,
        color: context.colorScheme.onSurfaceVariant,
        height: 1.8,
      ),
    );
  }
}
