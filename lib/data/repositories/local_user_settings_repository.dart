import 'package:drift/drift.dart';

import '../../core/privacy/privacy_safe_logger.dart';
import '../../domain/entities/user_settings.dart' as domain;
import '../../domain/repositories/user_settings_repository.dart';
import '../local/database/app_database.dart';

class LocalUserSettingsRepository implements UserSettingsRepository {
  const LocalUserSettingsRepository({
    required AppDatabase database,
    PrivacySafeLogger logger = const PrivacySafeLogger(),
  }) : _database = database,
       _logger = logger;

  final AppDatabase _database;
  final PrivacySafeLogger _logger;

  @override
  Future<domain.UserSettings> getOrCreateSettings() async {
    final existing = await _database
        .select(_database.userSettingsRecords)
        .getSingleOrNull();

    if (existing != null) {
      return existing.toDomain();
    }

    final now = DateTime.now();
    final settings = domain.UserSettings(
      onboardingCompleted: false,
      lastPeriodStartDate: null,
      usualCycleLengthDays: null,
      usualPeriodLengthDays: null,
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

    return saveSettings(settings);
  }

  @override
  Future<domain.UserSettings> saveSettings(domain.UserSettings settings) async {
    final savedId = await _database
        .into(_database.userSettingsRecords)
        .insertOnConflictUpdate(settings.toCompanion());

    _logger.info(
      'user_settings_saved',
      metadata: <String, Object?>{
        'id': savedId,
        'discreetModeEnabled': settings.discreetModeEnabled,
        'notificationsEnabled': settings.notificationsEnabled,
      },
    );

    final savedRecord = await (_database.select(
      _database.userSettingsRecords,
    )..where((table) => table.id.equals(savedId))).getSingle();

    return savedRecord.toDomain();
  }

  @override
  Future<int> deleteSettings() {
    _logger.info('user_settings_deleted');

    return _database.delete(_database.userSettingsRecords).go();
  }
}

extension UserSettingsCompanionMapper on domain.UserSettings {
  UserSettingsRecordsCompanion toCompanion() {
    return UserSettingsRecordsCompanion(
      id: id == null ? const Value<int>.absent() : Value<int>(id!),
      onboardingCompleted: Value<bool>(onboardingCompleted),
      lastPeriodStartDate: Value<DateTime?>(lastPeriodStartDate),
      usualCycleLengthDays: Value<int?>(usualCycleLengthDays),
      usualPeriodLengthDays: Value<int?>(usualPeriodLengthDays),
      discreetModeEnabled: Value<bool>(discreetModeEnabled),
      reducedMotionEnabled: Value<bool>(reducedMotionEnabled),
      notificationsEnabled: Value<bool>(notificationsEnabled),
      periodReminderEnabled: Value<bool>(periodReminderEnabled),
      checkInReminderEnabled: Value<bool>(checkInReminderEnabled),
      reminderHour: Value<int>(reminderHour),
      reminderMinute: Value<int>(reminderMinute),
      periodReminderLeadDays: Value<int>(periodReminderLeadDays),
      discreetNotificationLabel: Value<String>(discreetNotificationLabel),
      createdAt: Value<DateTime>(createdAt),
      updatedAt: Value<DateTime>(updatedAt),
    );
  }
}
