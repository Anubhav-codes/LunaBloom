import '../entities/cycle_log_entry.dart';
import '../entities/user_settings.dart';

class CyclePrediction {
  const CyclePrediction({
    required this.hasAnchorDate,
    required this.anchorDate,
    required this.predictedPeriodStart,
    required this.predictedPeriodEnd,
    required this.cycleLengthDays,
    required this.cycleDay,
    required this.progress,
    required this.confidenceLabel,
    required this.explanation,
  });

  final bool hasAnchorDate;
  final DateTime? anchorDate;
  final DateTime? predictedPeriodStart;
  final DateTime? predictedPeriodEnd;
  final int? cycleLengthDays;
  final int? cycleDay;
  final double progress;
  final String confidenceLabel;
  final String explanation;
}

class CyclePredictionService {
  const CyclePredictionService();

  static const int _fallbackCycleLength = 28;
  static const int _fallbackPeriodLength = 5;
  static const int _minimumCycleGap = 18;
  static const int _maximumCycleGap = 45;

  CyclePrediction predict({
    required UserSettings settings,
    required List<CycleLogEntry> logs,
    required DateTime today,
  }) {
    final dateToday = _dateOnly(today);
    final periodStarts = _periodStartDates(settings, logs);

    if (periodStarts.isEmpty) {
      return const CyclePrediction(
        hasAnchorDate: false,
        anchorDate: null,
        predictedPeriodStart: null,
        predictedPeriodEnd: null,
        cycleLengthDays: null,
        cycleDay: null,
        progress: 0,
        confidenceLabel: 'Not enough information yet',
        explanation:
            'Add a last period start or a few check-ins to see estimates based only on what you enter.',
      );
    }

    final cycleLength = _cycleLength(settings, periodStarts);
    final periodLength =
        settings.usualPeriodLengthDays ?? _fallbackPeriodLength;
    final latestStart = periodStarts.last;
    var nextStart = latestStart.add(Duration(days: cycleLength));

    while (nextStart.isBefore(dateToday)) {
      nextStart = nextStart.add(Duration(days: cycleLength));
    }

    final elapsed = dateToday.difference(latestStart).inDays;
    final cycleDay = elapsed >= 0 ? elapsed + 1 : null;
    final progress = cycleDay == null
        ? 0.0
        : (elapsed / cycleLength).clamp(0.0, 1.0).toDouble();
    final confidenceLabel = periodStarts.length >= 3
        ? 'Pattern-based estimate'
        : 'Low confidence estimate';
    final explanation = periodStarts.length >= 3
        ? 'Based on recent period-start spacing you entered, with wide gaps ignored.'
        : 'Based on your setup and limited logged history.';

    return CyclePrediction(
      hasAnchorDate: true,
      anchorDate: latestStart,
      predictedPeriodStart: nextStart,
      predictedPeriodEnd: nextStart.add(Duration(days: periodLength - 1)),
      cycleLengthDays: cycleLength,
      cycleDay: cycleDay,
      progress: progress,
      confidenceLabel: confidenceLabel,
      explanation: explanation,
    );
  }

  List<DateTime> _periodStartDates(
    UserSettings settings,
    List<CycleLogEntry> logs,
  ) {
    final candidates = <DateTime>[
      if (settings.lastPeriodStartDate != null)
        _dateOnly(settings.lastPeriodStartDate!),
      ...logs
          .where((log) => log.flowLevel != null)
          .map((log) => _dateOnly(log.logDate)),
    ]..sort();

    final starts = <DateTime>[];
    for (final date in candidates.toSet()) {
      if (starts.isEmpty) {
        starts.add(date);
        continue;
      }

      final gap = date.difference(starts.last).inDays;
      if (gap >= _minimumCycleGap) {
        starts.add(date);
      }
    }

    return starts;
  }

  int _cycleLength(UserSettings settings, List<DateTime> starts) {
    final intervals = <int>[];
    for (var index = 1; index < starts.length; index += 1) {
      final gap = starts[index].difference(starts[index - 1]).inDays;
      if (gap >= _minimumCycleGap && gap <= _maximumCycleGap) {
        intervals.add(gap);
      }
    }

    if (intervals.isEmpty) {
      return settings.usualCycleLengthDays ?? _fallbackCycleLength;
    }

    final recent = intervals.length > 3
        ? intervals.sublist(intervals.length - 3)
        : intervals;
    final average = recent.reduce((a, b) => a + b) / recent.length;
    return average.round();
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
