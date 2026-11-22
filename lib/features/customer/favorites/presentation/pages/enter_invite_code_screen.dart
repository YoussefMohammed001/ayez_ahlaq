import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/extensions/ext_theme.dart';
import '../../../../../core/routes/route_paths.dart';
import '../../../../../core/widgets/app_top_bar.dart';
import '../../../../../core/widgets/primary_cta_button.dart';
import '../../../../../generated/l10n.dart';
import '../../../../../shared/guest/guest_guard.dart';
import '../manager/add_by_invite_code_cubit.dart';
import '../manager/add_by_invite_code_state.dart';
import '../manager/favorites_cubit.dart';
import '../widgets/invite_added_view.dart';
import '../widgets/invite_code_input.dart';

class EnterInviteCodeScreen extends StatefulWidget {
  const EnterInviteCodeScreen({super.key});

  @override
  State<EnterInviteCodeScreen> createState() => _EnterInviteCodeScreenState();
}

class _EnterInviteCodeScreenState extends State<EnterInviteCodeScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    GuestGuard.run(
      context,
      () => context.read<AddByInviteCodeCubit>().submit(_codeController.text),
    );
  }

  void _onResult(BuildContext context, AddByInviteCodeState state) {
    final added = state.added;
    if (state.status == AddByInviteCodeStatus.success && added != null) {
      context.read<FavoritesCubit>().addFavorite(added);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(title: S().enterInviteCodeTitle),
      body: BlocConsumer<AddByInviteCodeCubit, AddByInviteCodeState>(
        listener: _onResult,
        builder: (context, state) {
          final added = state.added;
          if (added != null) {
            return InviteAddedView(
              barber: added,
              onViewShop: () => context.pushReplacement(
                Routes.customerShopDetailScreen,
                extra: added.shopId,
              ),
              onDone: () => context.pop(),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(20.w, 28.h, 20.w, 24.h),
            children: [
              Icon(
                Icons.vpn_key_rounded,
                size: 48.r,
                color: context.semantic.accentStrong,
              ),
              SizedBox(height: 14.h),
              Text(
                S().inviteCodeHeadline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w800,
                  color: context.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                S().inviteCodeBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.7,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 24.h),
              InviteCodeInput(
                controller: _codeController,
                enabled: !state.isSubmitting,
                errorText: state.errorMessage,
                onChanged: (_) =>
                    context.read<AddByInviteCodeCubit>().clearError(),
                onSubmitted: _submit,
              ),
              SizedBox(height: 20.h),
              PrimaryCtaButton(
                label: S().addToFavorites,
                isLoading: state.isSubmitting,
                onPressed: _submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
