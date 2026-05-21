import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../domain/entities/cycle_log_entry.dart';
import '../../../domain/entities/user_settings.dart' as domain;

part 'app_database.g.dart';

@DataClassName('CycleLogRecord')
class CycleLogRecords extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get logDate => dateTime().unique()();

  IntColumn get flowLevel => integer().nullable()();

  TextColumn get symptomTagsJson =>
      text().withDefault(const Constant<String>('[]'))();

  TextColumn get moodTag => text().nullable()();

  IntColumn get energyLevel => integer().nullable()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('UserSettingsRecord')
class UserSettingsRecords extends Table {
  IntColumn get id => integer().autoIncrement()();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant<bool>(false))();

  DateTimeColumn get lastPeriodStartDate => dateTime().nullable()();

  IntColumn get usualCycleLengthDays => integer().nullable()();

  IntColumn get usualPeriodLengthDays => integer().nullable()();

  BoolColumn get discreetModeEnabled =>
      boolean().withDefault(const Constant<bool>(false))();

  BoolColumn get reducedMotionEnabled =>
      boolean().withDefault(const Constant<bool>(false))();

  BoolColumn get notificationsEnabled =>
      boolean().withDefault(const Constant<bool>(false))();

  BoolColumn get periodReminderEnabled =>
      boolean().withDefault(const Constant<bool>(false))();

  BoolColumn get checkInReminderEnabled =>
      boolean().withDefault(const Constant<bool>(false))();

  IntColumn get reminderHour =>
      integer().withDefault(const Constant<int>(20))();

  IntColumn get reminderMinute =>
      integer().withDefault(const Constant<int>(0))();

  IntColumn get periodReminderLeadDays =>
      integer().withDefault(const Constant<int>(2))();

  TextColumn get discreetNotificationLabel =>
      text().withDefault(const Constant<String>('Private reminder'))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

@DriftDatabase(tables: <Type>[CycleLogRecords, UserSettingsRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator migrator) async {
        await migrator.createAll();
      },
      onUpgrade: (Migrator migrator, int from, int to) async {
        if (from < 2) {
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.onboardingCompleted,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.lastPeriodStartDate,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.usualCycleLengthDays,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.usualPeriodLengthDays,
          );
        }
        if (from < 3) {
          await migrator.addColumn(
            cycleLogRecords,
            cycleLogRecords.energyLevel,
          );
        }
        if (from < 4) {
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.periodReminderEnabled,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.checkInReminderEnabled,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.reminderHour,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.reminderMinute,
          );
          await migrator.addColumn(
            userSettingsRecords,
            userSettingsRecords.periodReminderLeadDays,
          );
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final databaseFile = File(
      p.join(documentsDirectory.path, 'lunabloom.sqlite'),
    );

    return NativeDatabase.createInBackground(databaseFile);
  });
}

extension CycleLogRecordMapper on CycleLogRecord {
  CycleLogEntry toDomain() {
    final decodedTags = jsonDecode(symptomTagsJson);
    final symptomTags = decodedTags is List
        ? decodedTags.whereType<String>().toList(growable: false)
        : const <String>[];

    return CycleLogEntry(
      id: id,
      logDate: logDate,
      flowLevel: flowLevel == null ? null : FlowLevel.values[flowLevel!],
      symptomTags: symptomTags,
      moodTag: moodTag,
      energyLevel: energyLevel,
      note: note,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension UserSettingsRecordMapper on UserSettingsRecord {
  domain.UserSettings toDomain() {
    return domain.UserSettings(
      id: id,
      onboardingCompleted: onboardingCompleted,
      lastPeriodStartDate: lastPeriodStartDate,
      usualCycleLengthDays: usualCycleLengthDays,
      usualPeriodLengthDays: usualPeriodLengthDays,
      discreetModeEnabled: discreetModeEnabled,
      reducedMotionEnabled: reducedMotionEnabled,
      notificationsEnabled: notificationsEnabled,
      periodReminderEnabled: periodReminderEnabled,
      checkInReminderEnabled: checkInReminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      periodReminderLeadDays: periodReminderLeadDays,
      discreetNotificationLabel: discreetNotificationLabel,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
