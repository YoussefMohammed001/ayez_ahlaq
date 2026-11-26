import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import 'show_confirm_dialog.dart';

Future<bool> showProductSavedDialog(BuildContext context, String message) {
  return showConfirmDialog(
    context,
    title: S().productSavedTitle,
    message: message,
    confirmLabel: S().addAnotherProduct,
    cancelLabel: S().backToProducts,
    icon: Icons.check_circle_outline_rounded,
    isDestructive: false,
  );
}
