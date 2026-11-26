import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/helpers/alerts.dart';
import '../../core/helpers/show_confirm_dialog.dart';
import '../../core/helpers/show_product_saved_dialog.dart';
import '../../generated/l10n.dart';
import 'product_confirm_details.dart';
import 'product_confirm_summary.dart';

mixin ProductFormStateMixin<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  final scrollController = ScrollController();
  List<XFile> images = [];

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void reportFailure(String? message) {
    if (message != null) showError(message);
  }

  Future<bool> confirmCreate(ProductConfirmDetails details) {
    return showConfirmDialog(
      context,
      title: S().confirmAddProductTitle,
      message: S().confirmAddProductMessage,
      icon: Icons.inventory_2_outlined,
      isDestructive: false,
      content: ProductConfirmSummary(details: details),
    );
  }

  Future<void> finishCreate(
    String message, {
    required VoidCallback onReset,
    required VoidCallback onBack,
  }) async {
    final addAnother = await showProductSavedDialog(context, message);

    if (!mounted) return;

    if (!addAnother) {
      onBack();
      context.pop();
      return;
    }

    formKey.currentState?.reset();
    onReset();
    setState(() => images = []);
    scrollController.jumpTo(0);
  }
}
