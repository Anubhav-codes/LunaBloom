import '../entities/user_settings.dart';
import '../prediction/cycle_prediction_service.dart';
import 'local_notification_adapter.dart';

class ReminderScheduler {
  const ReminderScheduler({
    required LocalNotificationAdapter notificationAdapter,
  }) : _notificationAdapter = notificationAdapter;

  static const int periodReminderId = 4101;
  static const int checkInReminderId = 4102;

  final LocalNotificationAdapter _notificationAdapter;

  Future<bool> requestPermission() {
    return _notificationAdapter.requestPermission();
  }

  Future<void> sync({
    required UserSettings settings,
    required CyclePrediction prediction,
    required DateTime now,
  }) async {
    if (!settings.notificationsEnabled) {
      await cancelAll();
      return;
    }

    if (settings.checkInReminderEnabled) {
      await _notificationAdapter.schedule(
        ScheduledLocalNotification(
          id: checkInReminderId,
          kind: ReminderKind.checkIn,
          title: _title(settings),
          body: _body(ReminderKind.checkIn),
          scheduledAt: _nextCheckInTime(settings, now),
          repeatsDaily: true,
        ),
      );
    } else {
      await _notificationAdapter.cancel(checkInReminderId);
    }

    final periodReminderAt = _periodReminderTime(settings, prediction, now);
    if (settings.periodReminderEnabled && periodReminderAt != null) {
      await _notificationAdapter.schedule(
        ScheduledLocalNotification(
          id: periodReminderId,
          kind: ReminderKind.period,
          title: _title(settings),
          body: _body(ReminderKind.period),
          scheduledAt: periodReminderAt,
        ),
      );
    } else {
      await _notificationAdapter.cancel(periodReminderId);
    }
  }

  Future<void> cancelAll() async {
    await _notificationAdapter.cancel(periodReminderId);
    await _notificationAdapter.cancel(checkInReminderId);
  }

  DateTime _nextCheckInTime(UserSettings settings, DateTime now) {
    var scheduled = DateTime(
      now.year,
      now.month,
      now.day,
      settings.reminderHour,
      settings.reminderMinute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  DateTime? _periodReminderTime(
    UserSettings settings,
    CyclePrediction prediction,
    DateTime now,
  ) {
    final predictedStart = prediction.predictedPeriodStart;
    if (predictedStart == null) {
      return null;
    }

    var scheduled = DateTime(
      predictedStart.year,
      predictedStart.month,
      predictedStart.day,
      settings.reminderHour,
      settings.reminderMinute,
    ).subtract(Duration(days: settings.periodReminderLeadDays));
    if (!scheduled.isAfter(now)) {
      scheduled = DateTime(
        predictedStart.year,
        predictedStart.month,
        predictedStart.day,
        settings.reminderHour,
        settings.reminderMinute,
      );
    }

    return scheduled.isAfter(now) ? scheduled : null;
  }

  String _title(UserSettings settings) {
    final label = settings.discreetNotificationLabel.trim();
    return label.isEmpty ? 'Private reminder' : label;
  }

  String _body(ReminderKind kind) {
    return switch (kind) {
      ReminderKind.checkIn => 'A gentle check-in is ready when you are.',
      ReminderKind.period =>
        'A private estimate may be worth reviewing when convenient.',
    };
  }
}
