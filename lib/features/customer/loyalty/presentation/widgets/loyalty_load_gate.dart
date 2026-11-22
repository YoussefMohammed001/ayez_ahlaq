import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/widgets/list_skeleton.dart';
import '../manager/shop_loyalty_cubit.dart';
import '../manager/shop_loyalty_state.dart';

class LoyaltyLoadGate extends StatelessWidget {
  final bool enabled;
  final WidgetBuilder builder;

  const LoyaltyLoadGate({
    super.key,
    required this.enabled,
    required this.builder,
  });

  static bool _waiting(ShopLoyaltyState state) =>
      state.status == ShopLoyaltyStatus.initial ||
      state.status == ShopLoyaltyStatus.loading;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return builder(context);

    return BlocBuilder<ShopLoyaltyCubit, ShopLoyaltyState>(
      builder: (context, state) =>
          _waiting(state) ? const ListSkeleton() : builder(context),
    );
  }
}
