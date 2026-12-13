import 'package:equatable/equatable.dart';

import '../../../../core/calendar_engine/cotsworth_converter.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/calendar_engine/cotsworth_month.dart';

enum ConverterToolMode { dateBridge, timePeriod }

enum ConversionDirection { gregorianToCotsworth, cotsworthToGregorian }

enum CotsworthDayType { regular, leapDay, yearDay }

class ConverterState extends Equatable {
  const ConverterState({
    this.toolMode = ConverterToolMode.dateBridge,
    this.direction = ConversionDirection.gregorianToCotsworth,
    this.gregorianInput = '',
    this.cotsworthYear,
    this.cotsworthMonth,
    this.cotsworthDay = 1,
    this.cotsworthDayType = CotsworthDayType.regular,
    this.result,
    this.error,
    this.history = const [],
    this.periodStartInput = '',
    this.periodEndInput = '',
    this.periodResult,
    this.periodError,
  });

  final ConverterToolMode toolMode;
  final ConversionDirection direction;
  final String gregorianInput;
  final int? cotsworthYear;
  final CotsworthMonth? cotsworthMonth;
  final int cotsworthDay;
  final CotsworthDayType cotsworthDayType;
  final ({CotsworthDate cotsworth, DateTime gregorian})? result;
  final String? error;
  final List<({CotsworthDate cotsworth, DateTime gregorian})> history;
  final String periodStartInput;
  final String periodEndInput;
  final DatePeriodBreakdown? periodResult;
  final String? periodError;

  ConverterState copyWith({
    ConverterToolMode? toolMode,
    ConversionDirection? direction,
    String? gregorianInput,
    int? cotsworthYear,
    CotsworthMonth? cotsworthMonth,
    int? cotsworthDay,
    CotsworthDayType? cotsworthDayType,
    ({CotsworthDate cotsworth, DateTime gregorian})? result,
    String? error,
    List<({CotsworthDate cotsworth, DateTime gregorian})>? history,
    String? periodStartInput,
    String? periodEndInput,
    DatePeriodBreakdown? periodResult,
    String? periodError,
    bool clearResult = false,
    bool clearError = false,
    bool clearPeriodResult = false,
    bool clearPeriodError = false,
  }) {
    return ConverterState(
      toolMode: toolMode ?? this.toolMode,
      direction: direction ?? this.direction,
      gregorianInput: gregorianInput ?? this.gregorianInput,
      cotsworthYear: cotsworthYear ?? this.cotsworthYear,
      cotsworthMonth: cotsworthMonth ?? this.cotsworthMonth,
      cotsworthDay: cotsworthDay ?? this.cotsworthDay,
      cotsworthDayType: cotsworthDayType ?? this.cotsworthDayType,
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
      history: history ?? this.history,
      periodStartInput: periodStartInput ?? this.periodStartInput,
      periodEndInput: periodEndInput ?? this.periodEndInput,
      periodResult: clearPeriodResult
          ? null
          : (periodResult ?? this.periodResult),
      periodError: clearPeriodError ? null : (periodError ?? this.periodError),
    );
  }

  @override
  List<Object?> get props => [
    toolMode,
    direction,
    gregorianInput,
    cotsworthYear,
    cotsworthMonth,
    cotsworthDay,
    cotsworthDayType,
    result,
    error,
    history,
    periodStartInput,
    periodEndInput,
    periodResult?.startGregorian,
    periodResult?.endGregorian,
    periodResult?.totalDays,
    periodError,
  ];
}
