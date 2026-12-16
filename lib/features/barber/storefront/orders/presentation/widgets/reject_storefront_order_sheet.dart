import 'package:flutter/material.dart';
import '../../../../../../shared/widgets/reject_reason_field.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../../core/widgets/section_title.dart';
import '../../../../../../generated/l10n.dart';
import '../manager/barber_storefront_orders_cubit.dart';

class RejectStorefrontOrderSheet extends StatefulWidget {
  final int orderId;

  const RejectStorefrontOrderSheet({super.key, required this.orderId});

  static Future<void> show(BuildContext context, int orderId) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: context.read<BarberStorefrontOrdersCubit>(),
        child: RejectStorefrontOrderSheet(orderId: orderId),
      ),
    );
  }

  @override
  State<RejectStorefrontOrderSheet> createState() =>
      _RejectStorefrontOrderSheetState();
}

class _RejectStorefrontOrderSheetState
    extends State<RejectStorefrontOrderSheet> {
  final _controller = TextEditingController();
  bool _submitting = false;
  bool _showRequired = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _controller.text.trim();
    if (_submitting) return;
    if (reason.isEmpty) {
      setState(() => _showRequired = true);
      return;
    }

    setState(() => _submitting = true);

    await context.read<BarberStorefrontOrdersCubit>().rejectOrder(
      widget.orderId,
      reason,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20.w,
        0,
        20.w,
        MediaQuery.viewInsetsOf(context).bottom + 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(title: S().rejectReason),
          RejectReasonField(
            controller: _controller,
            showRequired: _showRequired,
            onEdited: () {
              if (_showRequired) setState(() => _showRequired = false);
            },
          ),
          SizedBox(height: 16.h),
          PrimaryCtaButton(
            label: S().confirmReject,
            isLoading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
