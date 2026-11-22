import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../../hours/domain/entities/working_day.dart';

enum MemberHoursStatus { initial, loading, success, failure }

class MemberHoursState extends Equatable {
  final MemberHoursStatus status;
  final int? memberId;
  final List<WorkingDay> days;
  final List<WorkingDay> savedDays;
  final String? errorMessage;
  final bool isSubmitting;

  const MemberHoursState({
    this.status = MemberHoursStatus.initial,
    this.memberId,
    this.days = const [],
    this.savedDays = const [],
    this.errorMessage,
    this.isSubmitting = false,
  });

  MemberHoursState copyWith({
    MemberHoursStatus? status,
    int? memberId,
    List<WorkingDay>? days,
    List<WorkingDay>? savedDays,
    String? errorMessage,
    bool? isSubmitting,
  }) {
    return MemberHoursState(
      status: status ?? this.status,
      memberId: memberId ?? this.memberId,
      days: days ?? this.days,
      savedDays: savedDays ?? this.savedDays,
      errorMessage: errorMessage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  bool get hasUnsavedChanges => !listEquals(days, savedDays);

  @override
  List<Object?> get props => [
    status,
    memberId,
    days,
    savedDays,
    errorMessage,
    isSubmitting,
  ];
}
