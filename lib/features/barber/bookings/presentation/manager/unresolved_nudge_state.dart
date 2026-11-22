import 'package:equatable/equatable.dart';

class UnresolvedNudgeState extends Equatable {
  final bool shouldShow;
  final int count;

  const UnresolvedNudgeState({this.shouldShow = false, this.count = 0});

  @override
  List<Object?> get props => [shouldShow, count];
}
