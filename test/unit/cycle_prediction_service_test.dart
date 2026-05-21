import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/prediction/cycle_prediction_service.dart';

void main() {
  const service = CyclePredictionService();

  test('returns privacy-safe empty prediction without an anchor date', () {
    final prediction = service.predict(
      settings: _settings(),
      logs: const <CycleLogEntry>[],
      today: DateTime(2026, 5, 21),
    );

    expect(prediction.hasAnchorDate, isFalse);
    expect(prediction.predictedPeriodStart, isNull);
    expect(prediction.confidenceLabel, 'Not enough information yet');
  });

  test('uses setup cycle length for sparse history', () {
    final prediction = service.predict(
      settings: _settings(
        lastPeriodStartDate: DateTime(2026, 5, 1),
        usualCycleLengthDays: 30,
        usualPeriodLengthDays: 6,
      ),
      logs: const <CycleLogEntry>[],
      today: DateTime(2026, 5, 11),
    );

    expect(prediction.cycleDay, 11);
    expect(prediction.predictedPeriodStart, DateTime(2026, 5, 31));
    expect(prediction.predictedPeriodEnd, DateTime(2026, 6, 5));
    expect(prediction.confidenceLabel, 'Low confidence estimate');
  });

  test('averages recent plausible period-start spacing', () {
    final prediction = service.predict(
      settings: _settings(
        lastPeriodStartDate: DateTime(2026, 2, 1),
        usualCycleLengthDays: 28,
      ),
      logs: <CycleLogEntry>[
        _log(DateTime(2026, 3, 1)),
        _log(DateTime(2026, 3, 3)),
        _log(DateTime(2026, 3, 29)),
        _log(DateTime(2026, 4, 27)),
      ],
      today: DateTime(2026, 5, 1),
    );

    expect(prediction.cycleLengthDays, 28);
    expect(prediction.predictedPeriodStart, DateTime(2026, 5, 25));
    expect(prediction.confidenceLabel, 'Pattern-based estimate');
  });
}

UserSettings _settings({
  DateTime? lastPeriodStartDate,
  int? usualCycleLengthDays,
  int? usualPeriodLengthDays,
}) {
  final now = DateTime(2026, 5, 21);
  return UserSettings(
    id: 1,
    onboardingCompleted: true,
    lastPeriodStartDate: lastPeriodStartDate,
    usualCycleLengthDays: usualCycleLengthDays,
    usualPeriodLengthDays: usualPeriodLengthDays,
    discreetModeEnabled: false,
    reducedMotionEnabled: false,
    notificationsEnabled: false,
    periodReminderEnabled: false,
    checkInReminderEnabled: false,
    reminderHour: 20,
    reminderMinute: 0,
    periodReminderLeadDays: 2,
    discreetNotificationLabel: 'Private reminder',
    createdAt: now,
    updatedAt: now,
  );
}

CycleLogEntry _log(DateTime date) {
  return CycleLogEntry(
    logDate: date,
    flowLevel: FlowLevel.medium,
    createdAt: date,
    updatedAt: date,
  );
}
