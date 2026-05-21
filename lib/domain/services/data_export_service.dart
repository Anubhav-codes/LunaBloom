import 'dart:convert';

import '../entities/cycle_log_entry.dart';
import '../entities/user_settings.dart';

class DataExportService {
  const DataExportService();

  String buildJson({
    required UserSettings settings,
    required List<CycleLogEntry> logs,
  }) {
    final payload = <String, Object?>{
      'format': 'lunabloom-local-export-v1',
      'cycleSetup': <String, Object?>{
        'lastPeriodStartDate': _date(settings.lastPeriodStartDate),
        'usualCycleLengthDays': settings.usualCycleLengthDays,
        'usualPeriodLengthDays': settings.usualPeriodLengthDays,
      },
      'preferences': <String, Object?>{
        'discreetModeEnabled': settings.discreetModeEnabled,
        'reducedMotionEnabled': settings.reducedMotionEnabled,
        'notificationsEnabled': settings.notificationsEnabled,
        'periodReminderEnabled': settings.periodReminderEnabled,
        'checkInReminderEnabled': settings.checkInReminderEnabled,
        'reminderHour': settings.reminderHour,
        'reminderMinute': settings.reminderMinute,
        'periodReminderLeadDays': settings.periodReminderLeadDays,
        'discreetNotificationLabel': settings.discreetNotificationLabel,
      },
      'cycleLogs': logs.map(_logToJson).toList(growable: false),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  String buildCsv({required List<CycleLogEntry> logs}) {
    final rows = <List<String>>[
      <String>[
        'log_date',
        'flow_level',
        'symptom_tags',
        'mood_tag',
        'energy_level',
        'note',
      ],
      ...logs.map(
        (log) => <String>[
          _date(log.logDate) ?? '',
          log.flowLevel?.name ?? '',
          log.symptomTags.join('|'),
          log.moodTag ?? '',
          log.energyLevel?.toString() ?? '',
          log.note ?? '',
        ],
      ),
    ];

    return rows.map(_csvRow).join('\n');
  }

  Map<String, Object?> _logToJson(CycleLogEntry log) {
    return <String, Object?>{
      'logDate': _date(log.logDate),
      'flowLevel': log.flowLevel?.name,
      'symptomTags': log.symptomTags,
      'moodTag': log.moodTag,
      'energyLevel': log.energyLevel,
      'note': log.note,
    };
  }

  String _csvRow(List<String> values) {
    return values.map(_csvCell).join(',');
  }

  String _csvCell(String value) {
    final needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }

    return '"${value.replaceAll('"', '""')}"';
  }

  String? _date(DateTime? date) {
    if (date == null) {
      return null;
    }

    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
