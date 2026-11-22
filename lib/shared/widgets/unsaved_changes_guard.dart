import 'package:flutter/material.dart';
import '../../core/helpers/show_confirm_dialog.dart';
import '../../generated/l10n.dart';

class UnsavedChangesGuard extends StatelessWidget {
  final bool hasChanges;
  final Widget Function(BuildContext context, VoidCallback onBack) builder;

  const UnsavedChangesGuard({
    super.key,
    required this.hasChanges,
    required this.builder,
  });

  Future<void> _confirmLeave(BuildContext context) async {
    final leave = await showConfirmDialog(
      context,
      title: S().unsavedChangesTitle,
      message: S().unsavedChangesMessage,
      confirmLabel: S().discardChanges,
      cancelLabel: S().keepEditing,
      icon: Icons.warning_amber_rounded,
    );
    if (leave && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: Builder(
        builder: (inner) =>
            builder(inner, () => Navigator.of(inner).maybePop()),
      ),
    );
  }
}
