import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/prediction/cycle_prediction_service.dart';
import 'package:lunabloom/domain/services/local_notification_adapter.dart';
import 'package:lunabloom/domain/services/reminder_scheduler.dart';

void main() {
  test('cancels local reminders when master setting is off', () async {
    final adapter = _FakeNotificationAdapter();
    final scheduler = ReminderScheduler(notificationAdapter: adapter);

    await scheduler.sync(
      settings: _settings(notificationsEnabled: false),
      prediction: _prediction(),
      now: DateTime(2026, 5, 21, 12),
    );

    expect(adapter.cancelled, <int>[
      ReminderScheduler.periodReminderId,
      ReminderScheduler.checkInReminderId,
    ]);
    expect(adapter.scheduled, isEmpty);
  });

  test('schedules discreet check-in and period reminders locally', () async {
    final adapter = _FakeNotificationAdapter();
    final scheduler = ReminderScheduler(notificationAdapter: adapter);

    await scheduler.sync(
      settings: _settings(
        notificationsEnabled: true,
        periodReminderEnabled: true,
        checkInReminderEnabled: true,
        reminderHour: 20,
        reminderMinute: 15,
        periodReminderLeadDays: 2,
      ),
      prediction: _prediction(
        predictedPeriodStart: DateTime(2026, 5, 30),
        predictedPeriodEnd: DateTime(2026, 6, 3),
      ),
      now: DateTime(2026, 5, 21, 12),
    );

    expect(adapter.scheduled, hasLength(2));
    expect(
      adapter.scheduled
          .singleWhere(
            (notification) =>
                notification.id == ReminderScheduler.checkInReminderId,
          )
          .scheduledAt,
      DateTime(2026, 5, 21, 20, 15),
    );
    expect(
      adapter.scheduled
          .singleWhere(
            (notification) =>
                notification.id == ReminderScheduler.checkInReminderId,
          )
          .repeatsDaily,
      isTrue,
    );
    expect(
      adapter.scheduled
          .singleWhere(
            (notification) =>
                notification.id == ReminderScheduler.periodReminderId,
          )
          .scheduledAt,
      DateTime(2026, 5, 28, 20, 15),
    );
    expect(
      adapter.scheduled
          .singleWhere(
            (notification) =>
                notification.id == ReminderScheduler.periodReminderId,
          )
          .repeatsDaily,
      isFalse,
    );
    expect(
      adapter.scheduled.every((item) => item.title == 'Private reminder'),
      isTrue,
    );
    expect(
      adapter.scheduled.map((item) => item.body).join('\n'),
      isNot(contains('period')),
    );
  });

  test(
    'uses next day for check-in reminder when time already passed',
    () async {
      final adapter = _FakeNotificationAdapter();
      final scheduler = ReminderScheduler(notificationAdapter: adapter);

      await scheduler.sync(
        settings: _settings(
          notificationsEnabled: true,
          checkInReminderEnabled: true,
          reminderHour: 8,
          reminderMinute: 0,
        ),
        prediction: _prediction(withPeriodPrediction: false),
        now: DateTime(2026, 5, 21, 12),
      );

      expect(adapter.scheduled.single.scheduledAt, DateTime(2026, 5, 22, 8));
      expect(adapter.cancelled, contains(ReminderScheduler.periodReminderId));
    },
  );
}

class _FakeNotificationAdapter implements LocalNotificationAdapter {
  final List<ScheduledLocalNotification> scheduled =
      <ScheduledLocalNotification>[];
  final List<int> cancelled = <int>[];

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.removeWhere((notification) => notification.id == id);
  }

  @override
  Future<bool> requestPermission() async {
    return true;
  }

  @override
  Future<void> schedule(ScheduledLocalNotification notification) async {
    scheduled.removeWhere((existing) => existing.id == notification.id);
    scheduled.add(notification);
  }
}

UserSettings _settings({
  bool notificationsEnabled = false,
  bool periodReminderEnabled = false,
  bool checkInReminderEnabled = false,
  int reminderHour = 20,
  int reminderMinute = 0,
  int periodReminderLeadDays = 2,
}) {
  final now = DateTime(2026, 5, 21);
  return UserSettings(
    id: 1,
    onboardingCompleted: true,
    discreetModeEnabled: false,
    reducedMotionEnabled: false,
    notificationsEnabled: notificationsEnabled,
    periodReminderEnabled: periodReminderEnabled,
    checkInReminderEnabled: checkInReminderEnabled,
    reminderHour: reminderHour,
    reminderMinute: reminderMinute,
    periodReminderLeadDays: periodReminderLeadDays,
    discreetNotificationLabel: 'Private reminder',
    createdAt: now,
    updatedAt: now,
  );
}

CyclePrediction _prediction({
  bool withPeriodPrediction = true,
  DateTime? predictedPeriodStart,
  DateTime? predictedPeriodEnd,
}) {
  final start = withPeriodPrediction
      ? predictedPeriodStart ?? DateTime(2026, 5, 30)
      : null;
  return CyclePrediction(
    hasAnchorDate: start != null,
    anchorDate: DateTime(2026, 5, 2),
    predictedPeriodStart: start,
    predictedPeriodEnd:
        predictedPeriodEnd ?? start?.add(const Duration(days: 4)),
    cycleLengthDays: 28,
    cycleDay: 20,
    progress: 0.7,
    confidenceLabel: 'Low confidence estimate',
    explanation: 'Based on limited logged history.',
  );
}
