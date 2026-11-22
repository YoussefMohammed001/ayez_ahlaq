import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/ext_theme.dart';

class LoyaltyStampsRow extends StatelessWidget {
  final int total;
  final int filled;
  final bool rewardReady;

  const LoyaltyStampsRow({
    super.key,
    required this.total,
    required this.filled,
    required this.rewardReady,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (var index = 0; index < total; index++)
          _Stamp(filled: index < filled),
        _Stamp(filled: rewardReady, isReward: true),
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  final bool filled;
  final bool isReward;

  const _Stamp({required this.filled, this.isReward = false});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    final scheme = context.colorScheme;
    final color = filled ? semantic.accentStrong : scheme.outline;

    return Container(
      width: 34.r,
      height: 34.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color, width: 1.6),
      ),
      child: Icon(
        isReward ? Icons.card_giftcard_rounded : Icons.content_cut_rounded,
        size: 17.r,
        color: filled ? semantic.onAccent : scheme.onSurfaceVariant,
      ),
    );
  }
}
