import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/widgets/app_empty_state.dart';
import '../../../../../core/widgets/app_error_state.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/list_skeleton.dart';
import '../../../../../core/widgets/refreshable_state_view.dart';
import '../../../../../generated/l10n.dart';
import '../manager/loyalty_cards_cubit.dart';
import '../manager/loyalty_cards_state.dart';
import '../widgets/loyalty_card_tile.dart';

class LoyaltyCardsScreen extends StatelessWidget {
  const LoyaltyCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().loyaltyCardsTitle),
      body: BlocBuilder<LoyaltyCardsCubit, LoyaltyCardsState>(
        builder: (context, state) {
          final cubit = context.read<LoyaltyCardsCubit>();

          if (state.status == LoyaltyCardsStatus.initial ||
              (state.status == LoyaltyCardsStatus.loading &&
                  state.cards.isEmpty)) {
            return const ListSkeleton(showLeading: false);
          }

          if (state.status == LoyaltyCardsStatus.failure &&
              state.cards.isEmpty) {
            return RefreshableStateView(
              onRefresh: cubit.load,
              child: AppErrorState(
                message: state.errorMessage,
                onRetry: cubit.load,
              ),
            );
          }

          if (state.cards.isEmpty) {
            return RefreshableStateView(
              onRefresh: cubit.load,
              child: AppEmptyState(
                icon: Icons.card_giftcard_rounded,
                title: S().loyaltyCardsEmptyTitle,
                message: S().loyaltyCardsEmptyHint,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
              children: [
                for (final card in state.cards)
                  LoyaltyCardTile(
                    card: card,
                    onTap: () => context.push(
                      Routes.customerShopDetailScreen,
                      extra: card.shopId,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
