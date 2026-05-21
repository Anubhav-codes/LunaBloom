import '../entities/cycle_log_entry.dart';

abstract interface class CycleLogRepository {
  Future<CycleLogEntry> saveCycleLog(CycleLogEntry entry);

  Future<CycleLogEntry?> getCycleLogForDate(DateTime date);

  Future<List<CycleLogEntry>> getCycleLogs();

  Stream<List<CycleLogEntry>> watchCycleLogs();

  Future<int> deleteCycleLog(int id);

  Future<int> deleteAllCycleLogs();
}
