import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/network/constants/http_codes.dart';
import '../../../../../generated/l10n.dart';
import '../../domain/services/invite_code_parser.dart';
import '../../domain/use_cases/add_favorite_via_invite_use_case.dart';
import 'add_by_invite_code_state.dart';

class AddByInviteCodeCubit extends Cubit<AddByInviteCodeState> {
  final AddFavoriteViaInviteUseCase _addViaInvite;

  AddByInviteCodeCubit(this._addViaInvite)
    : super(const AddByInviteCodeState());

  void clearError() {
    if (state.errorMessage == null) return;
    emit(const AddByInviteCodeState());
  }

  Future<void> submit(String rawCode) async {
    if (state.isSubmitting) return;

    final code = InviteCodeParser.normalize(rawCode);
    if (!InviteCodeParser.isComplete(code)) {
      emit(
        AddByInviteCodeState(
          status: AddByInviteCodeStatus.failure,
          errorMessage: S().inviteCodeTooShort,
        ),
      );
      return;
    }

    emit(const AddByInviteCodeState(status: AddByInviteCodeStatus.submitting));

    final result = await _addViaInvite(code);
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        AddByInviteCodeState(
          status: AddByInviteCodeStatus.failure,
          errorMessage: failure.statusCode == HttpCodes.notFound
              ? S().inviteCodeInvalid
              : failure.message,
        ),
      ),
      (barber) => emit(
        AddByInviteCodeState(
          status: AddByInviteCodeStatus.success,
          added: barber,
        ),
      ),
    );
  }
}
