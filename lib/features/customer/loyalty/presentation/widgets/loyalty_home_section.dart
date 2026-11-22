import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/routes/scoped_cubits/customer_scoped_cubits.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/entities/loyalty_card.dart';
import '../manager/loyalty_cards_cubit.dart';
import '../manager/loyalty_cards_state.dart';
import 'loyalty_card_tile.dart';

class LoyaltyHomeSection extends StatefulWidget {
  const LoyaltyHomeSection({super.key});

  static const maxCards = 6;
  static const _widthFactor = 0.86;

  static List<LoyaltyCard> shown(List<LoyaltyCard> cards) {
    final ordered = [...cards.where((c) => c.programActive)]
      ..sort((a, b) => (b.rewardReady ? 1 : 0) - (a.rewardReady ? 1 : 0));
    return ordered.take(maxCards).toList();
  }

  @override
  State<LoyaltyHomeSection> createState() => _LoyaltyHomeSectionState();
}

class _LoyaltyHomeSectionState extends State<LoyaltyHomeSection> {
  late final LoyaltyCardsCubit _cubit = customerLoyaltyCardsCubit;

  @override
  void initState() {
    super.initState();
    _cubit.load();
  }

  Widget _strip(BuildContext context, List<LoyaltyCard> cards, double width) {
    final gutter = 20.w;
    final available = width - gutter * 2;
    final cardWidth = cards.length == 1
        ? available
        : available * LoyaltyHomeSection._widthFactor;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: gutter),
      itemCount: cards.length,
      separatorBuilder: (_, _) => SizedBox(width: 12.w),
      itemBuilder: (_, index) => SizedBox(
        width: cardWidth,
        child: LoyaltyCardTile(
          card: cards[index],
          margin: EdgeInsets.zero,
          onTap: () => context.push(Routes.customerLoyaltyScreen),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoyaltyCardsCubit, LoyaltyCardsState>(
      bloc: _cubit,
      builder: (context, state) {
        final cards = LoyaltyHomeSection.shown(state.cards);
        final screenWidth = MediaQuery.sizeOf(context).width;
        if (cards.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: S().loyaltyCardsTitle,
              actionLabel: S().seeAll,
              onAction: () => context.push(Routes.customerLoyaltyScreen),
            ),
            SizedBox(
              height: 204.h,
              child: OverflowBox(
                minWidth: screenWidth,
                maxWidth: screenWidth,
                child: _strip(context, cards, screenWidth),
              ),
            ),
            SizedBox(height: 14.h),
          ],
        );
      },
    );
  }
}
