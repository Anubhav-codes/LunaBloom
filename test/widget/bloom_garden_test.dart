import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/app/theme/app_theme.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/repositories/cycle_log_repository.dart';
import 'package:lunabloom/domain/repositories/user_settings_repository.dart';
import 'package:lunabloom/features/garden/bloom_garden_screen.dart';
import 'package:lunabloom/shared/widgets/bloom_garden.dart';

void main() {
  testWidgets(
    'BloomGarden shows calm empty state without missed-day pressure',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const _WidgetHost(child: BloomGarden(entries: <CycleLogEntry>[])),
      );
      await tester.pumpAndSettle();

      expect(find.text('A quiet place to begin'), findsOneWidget);
      expect(find.textContaining('Missing days stay neutral'), findsOneWidget);
      expect(find.textContaining('streak'), findsNothing);
    },
  );

  testWidgets('BloomGarden summarizes real check-in patterns without streaks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _WidgetHost(
        child: BloomGarden(
          entries: <CycleLogEntry>[
            _entry(
              DateTime(2026, 5, 1),
              flowLevel: FlowLevel.medium,
              moodTag: 'Calm',
              energyLevel: 3,
            ),
            _entry(
              DateTime(2026, 5, 8),
              symptomTags: const <String>['Cramps', 'Fatigue'],
              moodTag: 'Bright',
              note: 'Rest helped.',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 check-ins planted'), findsOneWidget);
    expect(find.textContaining('2 mood notes'), findsOneWidget);
    expect(find.textContaining('does not track streaks'), findsOneWidget);
  });

  testWidgets(
    'BloomGardenScreen loads local repository data with text summary',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _WidgetHost(
          child: BloomGardenScreen(
            settingsRepository: _FakeUserSettingsRepository(),
            cycleLogRepository: _FakeCycleLogRepository(
              entries: <CycleLogEntry>[
                _entry(
                  DateTime(2026, 5, 1),
                  flowLevel: FlowLevel.light,
                  moodTag: 'Tender',
                ),
                _entry(DateTime(2026, 5, 10), energyLevel: 4),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bloom garden'), findsOneWidget);
      expect(find.text('Text summary'), findsOneWidget);
      expect(find.text('2 check-ins planted'), findsWidgets);
      expect(find.textContaining('local data'), findsOneWidget);
    },
  );

  testWidgets('BloomGardenScreen softens details in discreet mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _WidgetHost(
        child: BloomGardenScreen(
          settingsRepository: _FakeUserSettingsRepository(discreetMode: true),
          cycleLogRepository: _FakeCycleLogRepository(
            entries: <CycleLogEntry>[
              _entry(DateTime(2026, 5, 1), moodTag: 'Low'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Private garden'), findsOneWidget);
    expect(find.text('1 private check-in'), findsWidgets);
    expect(find.textContaining('Details are hidden'), findsNothing);
  });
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
  FlowLevel? flowLevel,
  List<String> symptomTags = const <String>[],
  String? moodTag,
  int? energyLevel,
  String? note,
}) {
  return CycleLogEntry(
    logDate: date,
    flowLevel: flowLevel,
    symptomTags: symptomTags,
    moodTag: moodTag,
    energyLevel: energyLevel,
    note: note,
    createdAt: date,
    updatedAt: date,
  );
}
