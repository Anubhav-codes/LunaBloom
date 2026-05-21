import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/services/data_export_service.dart';

void main() {
  const service = DataExportService();

  test('formats JSON export without internal metadata', () {
    final jsonText = service.buildJson(
      settings: _settings(),
      logs: <CycleLogEntry>[_log()],
    );
    final decoded = jsonDecode(jsonText) as Map<String, Object?>;

    expect(decoded['format'], 'lunabloom-local-export-v1');
    expect(jsonText, contains('"lastPeriodStartDate": "2026-05-01"'));
    expect(jsonText, contains('"note": "private note"'));
    expect(jsonText, isNot(contains('"id"')));
    expect(jsonText, isNot(contains('createdAt')));
    expect(jsonText, isNot(contains('updatedAt')));
  });

  test('formats CSV export with escaped notes', () {
    final csv = service.buildCsv(
      logs: <CycleLogEntry>[_log(note: 'comma, quote " and line\nbreak')],
    );

    expect(csv, contains('"comma, quote "" and line\nbreak"'));
    expect(csv, startsWith('log_date,flow_level,symptom_tags'));
    expect(csv, isNot(contains('createdAt')));
  });
}

UserSettings _settings() {
  final now = DateTime(2026, 5, 21);
  return UserSettings(
    id: 9,
    onboardingCompleted: true,
    lastPeriodStartDate: DateTime(2026, 5, 1),
    usualCycleLengthDays: 29,
    usualPeriodLengthDays: 5,
    discreetModeEnabled: true,
    reducedMotionEnabled: false,
    notificationsEnabled: true,
    periodReminderEnabled: true,
    checkInReminderEnabled: true,
    reminderHour: 20,
    reminderMinute: 0,
    periodReminderLeadDays: 2,
    discreetNotificationLabel: 'Private reminder',
    createdAt: now,
    updatedAt: now,
  );
}

CycleLogEntry _log({String note = 'private note'}) {
  final now = DateTime(2026, 5, 21);
  return CycleLogEntry(
    id: 4,
    logDate: DateTime(2026, 5, 20),
    flowLevel: FlowLevel.medium,
    symptomTags: const <String>['Cramps', 'Fatigue'],
    moodTag: 'Calm',
    energyLevel: 3,
    note: note,
    createdAt: now,
    updatedAt: now,
  );
}
