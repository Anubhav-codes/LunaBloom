import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/core/privacy/privacy_safe_logger.dart';
import 'package:lunabloom/data/local/database/app_database.dart';
import 'package:lunabloom/data/repositories/local_cycle_log_repository.dart';
import 'package:lunabloom/data/repositories/local_user_settings_repository.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';

void main() {
  late AppDatabase database;
  late LocalCycleLogRepository cycleLogRepository;
  late LocalUserSettingsRepository settingsRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    cycleLogRepository = LocalCycleLogRepository(database: database);
    settingsRepository = LocalUserSettingsRepository(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('initializes an empty local database', () async {
    final cycleLogs = await cycleLogRepository.getCycleLogs();

    expect(cycleLogs, isEmpty);
  });

  test('saves and deletes a cycle log locally', () async {
    final now = DateTime.utc(2026, 5, 21, 12);
    final saved = await cycleLogRepository.saveCycleLog(
      CycleLogEntry(
        logDate: DateTime.utc(2026, 5, 21),
        flowLevel: FlowLevel.medium,
        symptomTags: const <String>['cramps', 'fatigue'],
        moodTag: 'calm',
        energyLevel: 3,
        note: 'Kept private in local storage.',
        createdAt: now,
        updatedAt: now,
      ),
    );

    expect(saved.id, isNotNull);
    expect(saved.flowLevel, FlowLevel.medium);
    expect(saved.symptomTags, <String>['cramps', 'fatigue']);
    expect(saved.energyLevel, 3);

    final snapshot = await cycleLogRepository.getCycleLogs();
    expect(snapshot, hasLength(1));

    final deletedCount = await cycleLogRepository.deleteAllCycleLogs();
    expect(deletedCount, 1);
    expect(await cycleLogRepository.getCycleLogs(), isEmpty);
  });

  test('updates an existing daily check-in for the same date', () async {
    final now = DateTime(2026, 5, 21, 12);
    final first = await cycleLogRepository.saveCycleLog(
      CycleLogEntry(
        logDate: DateTime(2026, 5, 21, 8),
        flowLevel: FlowLevel.light,
        symptomTags: const <String>['Fatigue'],
        moodTag: 'Calm',
        energyLevel: 2,
        note: 'Morning note',
        createdAt: now,
        updatedAt: now,
      ),
    );

    final updated = await cycleLogRepository.saveCycleLog(
      CycleLogEntry(
        id: first.id,
        logDate: DateTime(2026, 5, 21, 18),
        flowLevel: FlowLevel.medium,
        symptomTags: const <String>['Fatigue', 'Cramps'],
        moodTag: 'Tender',
        energyLevel: 4,
        note: 'Evening update',
        createdAt: first.createdAt,
        updatedAt: now.add(const Duration(hours: 2)),
      ),
    );

    final today = await cycleLogRepository.getCycleLogForDate(
      DateTime(2026, 5, 21, 22),
    );
    final snapshot = await cycleLogRepository.getCycleLogs();

    expect(snapshot, hasLength(1));
    expect(today?.id, updated.id);
    expect(today?.logDate, DateTime(2026, 5, 21));
    expect(today?.flowLevel, FlowLevel.medium);
    expect(today?.symptomTags, <String>['Fatigue', 'Cramps']);
    expect(today?.moodTag, 'Tender');
    expect(today?.energyLevel, 4);
    expect(today?.note, 'Evening update');
  });

  test('creates privacy-preserving default user settings', () async {
    final settings = await settingsRepository.getOrCreateSettings();

    expect(settings.id, isNotNull);
    expect(settings.onboardingCompleted, isFalse);
    expect(settings.lastPeriodStartDate, isNull);
    expect(settings.usualCycleLengthDays, isNull);
    expect(settings.usualPeriodLengthDays, isNull);
    expect(settings.discreetModeEnabled, isFalse);
    expect(settings.notificationsEnabled, isFalse);
    expect(settings.periodReminderEnabled, isFalse);
    expect(settings.checkInReminderEnabled, isFalse);
    expect(settings.reminderHour, 20);
    expect(settings.reminderMinute, 0);
    expect(settings.periodReminderLeadDays, 2);
    expect(settings.discreetNotificationLabel, 'Private reminder');
  });

  test('persists onboarding setup locally', () async {
    final settings = await settingsRepository.getOrCreateSettings();
    final periodStart = DateTime(2026, 5, 1);

    await settingsRepository.saveSettings(
      settings.copyWith(
        onboardingCompleted: true,
        lastPeriodStartDate: periodStart,
        usualCycleLengthDays: 29,
        usualPeriodLengthDays: 5,
        notificationsEnabled: true,
        periodReminderEnabled: true,
        checkInReminderEnabled: true,
        reminderHour: 8,
        reminderMinute: 30,
        periodReminderLeadDays: 3,
        discreetModeEnabled: true,
        updatedAt: DateTime.utc(2026, 5, 21),
      ),
    );

    final saved = await settingsRepository.getOrCreateSettings();
    expect(saved.onboardingCompleted, isTrue);
    expect(saved.lastPeriodStartDate, periodStart);
    expect(saved.usualCycleLengthDays, 29);
    expect(saved.usualPeriodLengthDays, 5);
    expect(saved.notificationsEnabled, isTrue);
    expect(saved.periodReminderEnabled, isTrue);
    expect(saved.checkInReminderEnabled, isTrue);
    expect(saved.reminderHour, 8);
    expect(saved.reminderMinute, 30);
    expect(saved.periodReminderLeadDays, 3);
    expect(saved.discreetModeEnabled, isTrue);
  });

  test('privacy logger omits sensitive metadata values', () {
    final previousDebugPrint = debugPrint;
    final messages = <String>[];
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        messages.add(message);
      }
    };

    try {
      const PrivacySafeLogger().info(
        'repository_event',
        metadata: <String, Object?>{
          'id': 7,
          'periodStartDate': '2026-05-21',
          'flowLevel': 'heavy',
          'energyLevel': 'low',
          'symptoms': 'cramps',
          'note': 'private note',
          'recordCount': 1,
        },
      );
    } finally {
      debugPrint = previousDebugPrint;
    }

    final output = messages.join('\n');
    expect(output, contains('repository_event'));
    expect(output, contains('recordCount'));
    expect(output, contains('7'));
    expect(output, isNot(contains('2026-05-21')));
    expect(output, isNot(contains('heavy')));
    expect(output, isNot(contains('low')));
    expect(output, isNot(contains('cramps')));
    expect(output, isNot(contains('private note')));
  });

  test('privacy logger sanitizes nested metadata and date-like values', () {
    final previousDebugPrint = debugPrint;
    final messages = <String>[];
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) {
        messages.add(message);
      }
    };

    try {
      const PrivacySafeLogger().info(
        'repository_event',
        metadata: <String, Object?>{
          'payload': <String, Object?>{
            'periodStartDate': '2026-05-21',
            'note': 'nested private note',
            'recordCount': 1,
          },
          'selectedAt': DateTime(2026, 5, 21),
          'safeDateString': '2026-05-22',
          'items': <String>['cramps', 'fatigue'],
        },
      );
    } finally {
      debugPrint = previousDebugPrint;
    }

    final output = messages.join('\n');
    expect(output, contains('repository_event'));
    expect(output, contains('recordCount'));
    expect(output, contains('[redacted-date]'));
    expect(output, contains('[redacted-list]'));
    expect(output, isNot(contains('2026-05-21')));
    expect(output, isNot(contains('2026-05-22')));
    expect(output, isNot(contains('nested private note')));
    expect(output, isNot(contains('cramps')));
    expect(output, isNot(contains('fatigue')));
  });
}
