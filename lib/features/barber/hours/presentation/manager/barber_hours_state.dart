import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/working_day.dart';

enum BarberHoursStatus { initial, loading, success, failure }

class BarberHoursState extends Equatable {
  final BarberHoursStatus status;
  final List<WorkingDay> days;
  final List<WorkingDay> savedDays;
  final String? errorMessage;
  final bool isSubmitting;

  const BarberHoursState({
    this.status = BarberHoursStatus.initial,
    this.days = const [],
    this.savedDays = const [],
    this.errorMessage,
    this.isSubmitting = false,
  });

  BarberHoursState copyWith({
    BarberHoursStatus? status,
    List<WorkingDay>? days,
    List<WorkingDay>? savedDays,
    String? errorMessage,
    bool? isSubmitting,
  }) {
    return BarberHoursState(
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
