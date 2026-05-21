class UserSettings {
  const UserSettings({
    this.id,
    required this.onboardingCompleted,
    this.lastPeriodStartDate,
    this.usualCycleLengthDays,
    this.usualPeriodLengthDays,
    required this.discreetModeEnabled,
    required this.reducedMotionEnabled,
    required this.notificationsEnabled,
    required this.periodReminderEnabled,
    required this.checkInReminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.periodReminderLeadDays,
    required this.discreetNotificationLabel,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final bool onboardingCompleted;
  final DateTime? lastPeriodStartDate;
  final int? usualCycleLengthDays;
  final int? usualPeriodLengthDays;
  final bool discreetModeEnabled;
  final bool reducedMotionEnabled;
  final bool notificationsEnabled;
  final bool periodReminderEnabled;
  final bool checkInReminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final int periodReminderLeadDays;
  final String discreetNotificationLabel;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserSettings copyWith({
    int? id,
    bool? onboardingCompleted,
    DateTime? lastPeriodStartDate,
    int? usualCycleLengthDays,
    int? usualPeriodLengthDays,
    bool? discreetModeEnabled,
    bool? reducedMotionEnabled,
    bool? notificationsEnabled,
    bool? periodReminderEnabled,
    bool? checkInReminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? periodReminderLeadDays,
    String? discreetNotificationLabel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSettings(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      lastPeriodStartDate: lastPeriodStartDate ?? this.lastPeriodStartDate,
      usualCycleLengthDays: usualCycleLengthDays ?? this.usualCycleLengthDays,
      usualPeriodLengthDays:
          usualPeriodLengthDays ?? this.usualPeriodLengthDays,
      discreetModeEnabled: discreetModeEnabled ?? this.discreetModeEnabled,
      reducedMotionEnabled: reducedMotionEnabled ?? this.reducedMotionEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      periodReminderEnabled:
          periodReminderEnabled ?? this.periodReminderEnabled,
      checkInReminderEnabled:
          checkInReminderEnabled ?? this.checkInReminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      periodReminderLeadDays:
          periodReminderLeadDays ?? this.periodReminderLeadDays,
      discreetNotificationLabel:
          discreetNotificationLabel ?? this.discreetNotificationLabel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
