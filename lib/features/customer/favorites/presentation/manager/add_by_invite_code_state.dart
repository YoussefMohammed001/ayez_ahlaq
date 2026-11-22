import 'package:equatable/equatable.dart';
import '../../domain/entities/favorite_barber.dart';

enum AddByInviteCodeStatus { initial, submitting, success, failure }

class AddByInviteCodeState extends Equatable {
  final AddByInviteCodeStatus status;
  final FavoriteBarber? added;
  final String? errorMessage;

  const AddByInviteCodeState({
    this.status = AddByInviteCodeStatus.initial,
    this.added,
    this.errorMessage,
  });

  bool get isSubmitting => status == AddByInviteCodeStatus.submitting;

  @override
  List<Object?> get props => [status, added, errorMessage];
}
