enum ReminderKind { period, checkIn }

class ScheduledLocalNotification {
  const ScheduledLocalNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.scheduledAt,
    this.repeatsDaily = false,
  });

  final int id;
  final ReminderKind kind;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final bool repeatsDaily;
}

abstract interface class LocalNotificationAdapter {
  Future<bool> requestPermission();

  Future<void> schedule(ScheduledLocalNotification notification);

  Future<void> cancel(int id);
}
