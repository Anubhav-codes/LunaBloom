import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/app/theme/app_theme.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/repositories/cycle_log_repository.dart';
import 'package:lunabloom/domain/repositories/user_settings_repository.dart';
import 'package:lunabloom/features/insights/symptom_constellation_screen.dart';

void main() {
  testWidgets('SymptomConstellationScreen shows safe summaries and frequency', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();

    await tester.pumpWidget(
      _WidgetHost(
        child: SymptomConstellationScreen(
          settingsRepository: _FakeUserSettingsRepository(),
          cycleLogRepository: _FakeCycleLogRepository(
            entries: <CycleLogEntry>[
              _entry(
                today.subtract(const Duration(days: 2)),
                symptoms: const <String>['Cramps', 'Fatigue'],
              ),
              _entry(
                today.subtract(const Duration(days: 12)),
                symptoms: const <String>['Cramps'],
              ),
              _entry(
                today.subtract(const Duration(days: 45)),
                symptoms: const <String>['Headache'],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Symptom constellation'), findsOneWidget);
    expect(find.text('Frequency'), findsOneWidget);
    expect(find.text('Cramps'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    expect(find.text('Text summary'), findsOneWidget);
    expect(find.textContaining('not medical advice'), findsWidgets);
    expect(find.textContaining('qualified clinician'), findsOneWidget);
    expect(find.textContaining('diagnosis'), findsOneWidget);
    expect(find.textContaining('dangerous'), findsNothing);
  });

  testWidgets('SymptomConstellationScreen changes time windows', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();

    await tester.pumpWidget(
      _WidgetHost(
        child: SymptomConstellationScreen(
          settingsRepository: _FakeUserSettingsRepository(),
          cycleLogRepository: _FakeCycleLogRepository(
            entries: <CycleLogEntry>[
              _entry(
                today.subtract(const Duration(days: 45)),
                symptoms: const <String>['Headache'],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Headache'), findsOneWidget);

    await tester.tap(find.text('30 days'));
    await tester.pumpAndSettle();

    expect(find.text('Headache'), findsNothing);
    expect(find.text('No check-ins in this window'), findsOneWidget);
  });

  testWidgets(
    'SymptomConstellationScreen hides symptom names in discreet mode',
    (WidgetTester tester) async {
      final today = DateTime.now();

      await tester.pumpWidget(
        _WidgetHost(
          child: SymptomConstellationScreen(
            settingsRepository: _FakeUserSettingsRepository(discreetMode: true),
            cycleLogRepository: _FakeCycleLogRepository(
              entries: <CycleLogEntry>[
                _entry(today, symptoms: const <String>['Cramps']),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Private patterns'), findsOneWidget);
      expect(find.text('Private symptom'), findsOneWidget);
      expect(find.text('Cramps'), findsNothing);
    },
  );
}

class _WidgetHost extends StatelessWidget {
  const _WidgetHost({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    );
  }
}

class _FakeUserSettingsRepository implements UserSettingsRepository {
  _FakeUserSettingsRepository({bool discreetMode = false}) {
    final now = DateTime(2026, 5, 21);
    settings = UserSettings(
      id: 1,
      onboardingCompleted: true,
      discreetModeEnabled: discreetMode,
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
  }

  late UserSettings settings;

  @override
  Future<int> deleteSettings() async => 1;

  @override
  Future<UserSettings> getOrCreateSettings() async => settings;

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async {
    this.settings = settings;
    return settings;
  }
}

class _FakeCycleLogRepository implements CycleLogRepository {
  const _FakeCycleLogRepository({this.entries = const <CycleLogEntry>[]});

  final List<CycleLogEntry> entries;

  @override
  Future<int> deleteAllCycleLogs() async => entries.length;

  @override
  Future<int> deleteCycleLog(int id) async => 0;

  @override
  Future<CycleLogEntry?> getCycleLogForDate(DateTime date) async => null;

  @override
  Future<List<CycleLogEntry>> getCycleLogs() async => entries;

  @override
  Future<CycleLogEntry> saveCycleLog(CycleLogEntry entry) async => entry;

  @override
  Stream<List<CycleLogEntry>> watchCycleLogs() {
    return Stream<List<CycleLogEntry>>.value(entries);
  }
}

CycleLogEntry _entry(
  DateTime date, {
  List<String> symptoms = const <String>[],
}) {
  return CycleLogEntry(
    logDate: date,
    symptomTags: symptoms,
    createdAt: date,
    updatedAt: date,
  );
}
