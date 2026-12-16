import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/helpers/alerts.dart';
import '../../core/helpers/show_retry_dialog.dart';

class BusyErrorListener<C extends BlocBase<S>, S> extends StatelessWidget {
  final bool Function(S state) isBusy;
  final String? Function(S state) errorMessage;
  final VoidCallback? onRetry;
  final Widget child;

  const BusyErrorListener({
    super.key,
    required this.isBusy,
    required this.errorMessage,
    this.onRetry,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<C, S>(
      listenWhen: (previous, current) =>
          isBusy(previous) != isBusy(current) ||
          (errorMessage(current) != null &&
              errorMessage(current) != errorMessage(previous)),
      listener: (context, state) {
        if (isBusy(state)) {
          showLoading();
        } else {
          hideLoading();
        }
        final message = errorMessage(state);
        if (message == null || isBusy(state)) return;
        if (onRetry != null && isRetryableMessage(message)) {
          _offerRetry(context, message);
        } else {
          showError(message);
        }
      },
      child: child,
    );
  }

  Future<void> _offerRetry(BuildContext context, String message) async {
    final retry = await showRetryDialog(context, message: message);
    if (retry && context.mounted) onRetry!();
  }
}
