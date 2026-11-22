import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../../hours/domain/entities/working_day.dart';

enum HomeServiceHoursStatus { initial, loading, success, failure }

class HomeServiceHoursState extends Equatable {
  final HomeServiceHoursStatus status;
  final List<WorkingDay> days;
  final List<WorkingDay> savedDays;
  final String? errorMessage;
  final bool isSubmitting;

  const HomeServiceHoursState({
    this.status = HomeServiceHoursStatus.initial,
    this.days = const [],
    this.savedDays = const [],
    this.errorMessage,
    this.isSubmitting = false,
  });

  HomeServiceHoursState copyWith({
    HomeServiceHoursStatus? status,
    List<WorkingDay>? days,
    List<WorkingDay>? savedDays,
    String? errorMessage,
    bool? isSubmitting,
  }) {
    return HomeServiceHoursState(
      status: status ?? this.status,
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
    days,
    savedDays,
    errorMessage,
    isSubmitting,
  ];
}
