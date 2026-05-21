import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/privacy/privacy_safe_logger.dart';
import '../../domain/entities/cycle_log_entry.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../local/database/app_database.dart';

class LocalCycleLogRepository implements CycleLogRepository {
  const LocalCycleLogRepository({
    required AppDatabase database,
    PrivacySafeLogger logger = const PrivacySafeLogger(),
  }) : _database = database,
       _logger = logger;

  final AppDatabase _database;
  final PrivacySafeLogger _logger;

  @override
  Future<CycleLogEntry> saveCycleLog(CycleLogEntry entry) async {
    final normalizedEntry = entry.copyWith(logDate: _dateOnly(entry.logDate));
    final savedId = await _database
        .into(_database.cycleLogRecords)
        .insertOnConflictUpdate(normalizedEntry.toCompanion());

    _logger.info('cycle_log_saved', metadata: <String, Object?>{'id': savedId});
    final savedRecord =
        await (_database.select(_database.cycleLogRecords)
              ..where((table) => table.logDate.equals(normalizedEntry.logDate)))
            .getSingle();

    return savedRecord.toDomain();
  }

  @override
  Future<CycleLogEntry?> getCycleLogForDate(DateTime date) async {
    final record =
        await (_database.select(_database.cycleLogRecords)
              ..where((table) => table.logDate.equals(_dateOnly(date))))
            .getSingleOrNull();

    return record?.toDomain();
  }

  @override
  Future<List<CycleLogEntry>> getCycleLogs() async {
    final records =
        await (_database.select(_database.cycleLogRecords)
              ..orderBy(<OrderingTerm Function(CycleLogRecords)>[
                (table) => OrderingTerm.desc(table.logDate),
              ]))
            .get();

    return records.map((record) => record.toDomain()).toList(growable: false);
  }

  @override
  Stream<List<CycleLogEntry>> watchCycleLogs() {
    final query = _database.select(_database.cycleLogRecords)
      ..orderBy(<OrderingTerm Function(CycleLogRecords)>[
        (table) => OrderingTerm.desc(table.logDate),
      ]);

    return query.watch().map(
      (records) =>
          records.map((record) => record.toDomain()).toList(growable: false),
    );
  }

  @override
  Future<int> deleteCycleLog(int id) {
    _logger.info('cycle_log_deleted', metadata: <String, Object?>{'id': id});

    return (_database.delete(
      _database.cycleLogRecords,
    )..where((table) => table.id.equals(id))).go();
  }

  @override
  Future<int> deleteAllCycleLogs() {
    _logger.info('all_cycle_logs_deleted');

    return _database.delete(_database.cycleLogRecords).go();
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

extension CycleLogEntryCompanionMapper on CycleLogEntry {
  CycleLogRecordsCompanion toCompanion() {
    return CycleLogRecordsCompanion(
      id: id == null ? const Value<int>.absent() : Value<int>(id!),
      logDate: Value<DateTime>(logDate),
      flowLevel: Value<int?>(flowLevel?.index),
      symptomTagsJson: Value<String>(jsonEncode(symptomTags)),
      moodTag: Value<String?>(moodTag),
      energyLevel: Value<int?>(energyLevel),
      note: Value<String?>(note),
      createdAt: Value<DateTime>(createdAt),
      updatedAt: Value<DateTime>(updatedAt),
    );
  }
}
