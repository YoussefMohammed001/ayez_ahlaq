import 'package:flutter/material.dart';
import '../../generated/l10n.dart';
import 'show_confirm_dialog.dart';

Future<bool> showRetryDialog(BuildContext context, {required String message}) {
  return showConfirmDialog(
    context,
    title: S().errorDefaultTitle,
    message: message,
    confirmLabel: S().retry,
    cancelLabel: S().cancel,
    icon: Icons.refresh_rounded,
    isDestructive: false,
  );
}

bool isRetryableMessage(String message) =>
    message == S().requestFailedRetry || message == S().noInternet;
