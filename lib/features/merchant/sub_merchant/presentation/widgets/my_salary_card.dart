import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/info_row.dart';
import '../../../../../core/widgets/section_title.dart';
import '../../../../../generated/l10n.dart';
import '../../../team/presentation/manager/my_merchant_member_cubit.dart';
import '../../../team/presentation/manager/my_merchant_member_state.dart';

class MySalaryCard extends StatelessWidget {
  const MySalaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyMerchantMemberCubit, MyMerchantMemberState>(
      buildWhen: (previous, current) =>
          previous.member?.salary != current.member?.salary,
      builder: (context, state) {
        final member = state.member;
        if (member == null) return const SizedBox.shrink();
        final salary = member.salary;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(title: S().mySalarySection),
            AppCard(
              padding: EdgeInsets.symmetric(horizontal: 14.w),
              child: InfoRow(
                icon: Icons.payments_outlined,
                label: S().salaryAmountRow,
                value: salary == null
                    ? S().salaryNotSet
                    : salary.toStringAsFixed(0),
                showDivider: false,
              ),
            ),
            SizedBox(height: 14.h),
          ],
        );
      },
    );
  }
}
