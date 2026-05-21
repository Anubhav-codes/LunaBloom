import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunabloom/app/app.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/entities/user_settings.dart';
import 'package:lunabloom/domain/repositories/cycle_log_repository.dart';
import 'package:lunabloom/domain/repositories/user_settings_repository.dart';
import 'package:lunabloom/domain/services/local_notification_adapter.dart';
import 'package:lunabloom/shared/widgets/luna_gradient_background.dart';
import 'package:lunabloom/shared/widgets/luna_pressable.dart';

void main() {
  testWidgets('LunaBloom first run renders privacy-safe onboarding copy', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(),
        cycleLogRepository: FakeCycleLogRepository(),
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LunaBloom'), findsOneWidget);
    expect(find.text('Welcome to LunaBloom'), findsOneWidget);
    expect(find.textContaining('privacy and personal control'), findsOneWidget);
    expect(find.byType(LunaGradientBackground), findsOneWidget);
    expect(find.byType(LunaPressable), findsOneWidget);
  });

  testWidgets('Home dashboard shows privacy-safe empty state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(
          onboardingCompleted: true,
        ),
        cycleLogRepository: FakeCycleLogRepository(),
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LunaBloom'), findsOneWidget);
    expect(find.text('Next predicted period'), findsOneWidget);
    expect(find.text('No estimate yet'), findsOneWidget);
    expect(find.text('Daily check-in'), findsOneWidget);
    expect(find.text('Recent pattern'), findsOneWidget);
    expect(find.text('Nothing logged yet'), findsOneWidget);
    expect(find.textContaining('privacy-safe'), findsNothing);
  });

  testWidgets('Home dashboard shows populated prediction and patterns', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();
    final start = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(const Duration(days: 10));

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(
          onboardingCompleted: true,
          lastPeriodStartDate: start,
          usualCycleLengthDays: 28,
          usualPeriodLengthDays: 5,
        ),
        cycleLogRepository: FakeCycleLogRepository(
          initialEntries: <CycleLogEntry>[
            CycleLogEntry(
              id: 1,
              logDate: start,
              flowLevel: FlowLevel.medium,
              symptomTags: const <String>['Cramps'],
              moodTag: 'Calm',
              energyLevel: 3,
              createdAt: start,
              updatedAt: start,
            ),
            CycleLogEntry(
              id: 2,
              logDate: DateTime(today.year, today.month, today.day),
              moodTag: 'Bright',
              energyLevel: 4,
              createdAt: today,
              updatedAt: today,
            ),
          ],
        ),
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Day 11'), findsOneWidget);
    expect(find.text('Low confidence estimate'), findsOneWidget);
    expect(find.text('Estimated in 18 days'), findsOneWidget);
    expect(find.text('Check-in saved'), findsOneWidget);
    expect(find.text('Most recent mood: Bright'), findsOneWidget);
  });

  testWidgets('Daily check-in saves optional fields locally', (
    WidgetTester tester,
  ) async {
    final cycleRepository = FakeCycleLogRepository();

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(
          onboardingCompleted: true,
        ),
        cycleLogRepository: cycleRepository,
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Daily check-in'));
    await tester.tap(find.text('Daily check-in'));
    await tester.pumpAndSettle();

    expect(find.text('How would you like to log today?'), findsOneWidget);
    expect(find.textContaining('Everything here is optional'), findsOneWidget);

    await tester.tap(find.text('Medium'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cramps'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Calm'));
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Steady'));
    await tester.tap(find.text('Steady'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'A quiet local note.');
    await tester.ensureVisible(find.text('Save check-in'));
    await tester.tap(find.text('Save check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Saved on this device.'), findsOneWidget);
    expect(find.text('Update check-in'), findsOneWidget);
    expect(cycleRepository.entries, hasLength(1));
    expect(cycleRepository.entries.single.flowLevel, FlowLevel.medium);
    expect(cycleRepository.entries.single.symptomTags, <String>['Cramps']);
    expect(cycleRepository.entries.single.moodTag, 'Calm');
    expect(cycleRepository.entries.single.energyLevel, 3);
    expect(cycleRepository.entries.single.note, 'A quiet local note.');
  });

  testWidgets('Calendar renders logged, predicted, and detail states', (
    WidgetTester tester,
  ) async {
    final today = DateTime.now();
    final dateToday = DateTime(today.year, today.month, today.day);
    final predictedStart = dateToday.add(const Duration(days: 2));
    final anchor = predictedStart.subtract(const Duration(days: 28));
    final cycleRepository = FakeCycleLogRepository(
      initialEntries: <CycleLogEntry>[
        CycleLogEntry(
          id: 1,
          logDate: dateToday,
          flowLevel: FlowLevel.medium,
          symptomTags: const <String>['Cramps'],
          moodTag: 'Calm',
          energyLevel: 3,
          createdAt: dateToday,
          updatedAt: dateToday,
        ),
        CycleLogEntry(
          id: 2,
          logDate: dateToday.subtract(const Duration(days: 1)),
          moodTag: 'Bright',
          energyLevel: 4,
          createdAt: dateToday,
          updatedAt: dateToday,
        ),
      ],
    );

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(
          onboardingCompleted: true,
          lastPeriodStartDate: anchor,
          usualCycleLengthDays: 28,
          usualPeriodLengthDays: 4,
        ),
        cycleLogRepository: cycleRepository,
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open calendar'));
    await tester.tap(find.text('Open calendar'));
    await tester.pumpAndSettle();

    if (predictedStart.month != dateToday.month) {
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('confirmed period log'), findsOneWidget);
    expect(find.text('predicted period window'), findsOneWidget);
    expect(find.text('daily check-in'), findsOneWidget);
    expect(find.text('Log'), findsWidgets);
    expect(find.text('Est'), findsWidgets);
    expect(find.text('Check'), findsWidgets);

    if (predictedStart.month != dateToday.month) {
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text('${dateToday.day}').first);
    await tester.tap(find.text('${dateToday.day}').first);
    await tester.pumpAndSettle();

    expect(find.text('Date details'), findsOneWidget);
    expect(find.textContaining('Confirmed period log'), findsOneWidget);
    expect(find.text('Edit check-in'), findsOneWidget);

    await tester.tap(find.text('Edit check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Daily check-in'), findsOneWidget);
    expect(find.text('Edit today with whatever changed.'), findsOneWidget);
  });

  testWidgets('Reminder settings request permission and schedule locally', (
    WidgetTester tester,
  ) async {
    final notificationAdapter = FakeNotificationAdapter();
    final settingsRepository = FakeUserSettingsRepository(
      onboardingCompleted: true,
      lastPeriodStartDate: DateTime.now().subtract(const Duration(days: 8)),
      usualCycleLengthDays: 28,
      usualPeriodLengthDays: 5,
    );

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: settingsRepository,
        cycleLogRepository: FakeCycleLogRepository(),
        notificationAdapter: notificationAdapter,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reminder settings'));
    await tester.tap(find.text('Reminder settings'));
    await tester.pumpAndSettle();

    expect(find.text('Reminders'), findsOneWidget);
    expect(find.textContaining('scheduled locally'), findsOneWidget);
    expect(find.text('Enable local reminders'), findsOneWidget);

    await tester.tap(find.text('Enable local reminders'));
    await tester.pumpAndSettle();

    expect(settingsRepository.settings.notificationsEnabled, isTrue);
    expect(
      find.textContaining('Reminders stay local to this device'),
      findsOneWidget,
    );

    await tester.tap(find.text('Daily check-in reminder'));
    await tester.pumpAndSettle();

    expect(settingsRepository.settings.checkInReminderEnabled, isTrue);
    expect(
      notificationAdapter.scheduled.any(
        (notification) => notification.kind == ReminderKind.checkIn,
      ),
      isTrue,
    );
    expect(notificationAdapter.scheduled.single.title, 'Private reminder');
  });

  testWidgets('Settings export data and delete all data explicitly', (
    WidgetTester tester,
  ) async {
    final settingsRepository = FakeUserSettingsRepository(
      onboardingCompleted: true,
      lastPeriodStartDate: DateTime(2026, 5, 1),
      usualCycleLengthDays: 29,
      usualPeriodLengthDays: 5,
    );
    final cycleRepository = FakeCycleLogRepository(
      initialEntries: <CycleLogEntry>[
        CycleLogEntry(
          id: 7,
          logDate: DateTime(2026, 5, 21),
          flowLevel: FlowLevel.medium,
          symptomTags: const <String>['Cramps'],
          moodTag: 'Calm',
          energyLevel: 3,
          note: 'Kept in explicit export only.',
          createdAt: DateTime(2026, 5, 21, 8),
          updatedAt: DateTime(2026, 5, 21, 9),
        ),
      ],
    );
    final notificationAdapter = FakeNotificationAdapter();

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: settingsRepository,
        cycleLogRepository: cycleRepository,
        notificationAdapter: notificationAdapter,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Open settings'));
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Export data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate JSON export'));
    await tester.pumpAndSettle();

    expect(find.text('Preview'), findsOneWidget);
    expect(
      find.textContaining('Kept in explicit export only.'),
      findsOneWidget,
    );
    expect(find.textContaining('createdAt'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete all data'));
    await tester.tap(find.text('Delete all data'));
    await tester.pumpAndSettle();

    expect(find.textContaining('cannot be undone'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all data').last);
    await tester.pumpAndSettle();

    expect(cycleRepository.entries, isEmpty);
    expect(settingsRepository.deleteCount, 1);
    expect(notificationAdapter.cancelled, contains(4101));
    expect(notificationAdapter.cancelled, contains(4102));
    expect(find.text('Welcome to LunaBloom'), findsOneWidget);
  });

  testWidgets('Onboarding validates setup and persists first-run state', (
    WidgetTester tester,
  ) async {
    final repository = FakeUserSettingsRepository();

    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: repository,
        cycleLogRepository: FakeCycleLogRepository(),
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a date as YYYY-MM-DD.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, _todayText());
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '30');
    await tester.enterText(find.byType(TextField).at(1), '6');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enable private reminders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Use discreet mode'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Finish setup'));
    await tester.tap(find.text('Finish setup'));
    await tester.pumpAndSettle();

    expect(find.text('Next predicted period'), findsOneWidget);
    expect(repository.settings.onboardingCompleted, isTrue);
    expect(repository.settings.lastPeriodStartDate, isNotNull);
    expect(repository.settings.usualCycleLengthDays, 30);
    expect(repository.settings.usualPeriodLengthDays, 6);
    expect(repository.settings.notificationsEnabled, isTrue);
    expect(repository.settings.discreetModeEnabled, isTrue);
  });

  testWidgets('LunaBloom shell does not render generated counter UI', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LunaBloomApp(
        settingsRepository: FakeUserSettingsRepository(),
        cycleLogRepository: FakeCycleLogRepository(),
        notificationAdapter: FakeNotificationAdapter(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.textContaining('pushed the button'), findsNothing);
  });

  testWidgets('LunaPressable remains tappable with reduced motion', (
    WidgetTester tester,
  ) async {
    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: LunaPressable(
              onPressed: () => taps += 1,
              child: const SizedBox(width: 80, height: 48, child: Text('Tap')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tap'));
    await tester.pump();

    expect(taps, 1);
  });
}

String _todayText() {
  final now = DateTime.now();
  final year = now.year.toString().padLeft(4, '0');
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class FakeUserSettingsRepository implements UserSettingsRepository {
  FakeUserSettingsRepository({
    bool onboardingCompleted = false,
    DateTime? lastPeriodStartDate,
    int? usualCycleLengthDays,
    int? usualPeriodLengthDays,
    bool discreetModeEnabled = false,
  }) {
    final now = DateTime(2026, 5, 21);
    settings = UserSettings(
      id: 1,
      onboardingCompleted: onboardingCompleted,
      lastPeriodStartDate: lastPeriodStartDate,
      usualCycleLengthDays: usualCycleLengthDays,
      usualPeriodLengthDays: usualPeriodLengthDays,
      discreetModeEnabled: discreetModeEnabled,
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
  int deleteCount = 0;

  @override
  Future<int> deleteSettings() async {
    deleteCount += 1;
    settings = settings.copyWith(onboardingCompleted: false);
    return 1;
  }

  @override
  Future<UserSettings> getOrCreateSettings() async {
    return settings;
  }

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async {
    this.settings = settings;
    return settings;
  }
}

class FakeNotificationAdapter implements LocalNotificationAdapter {
  bool permissionGranted = true;
  final List<ScheduledLocalNotification> scheduled =
      <ScheduledLocalNotification>[];
  final List<int> cancelled = <int>[];

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    scheduled.removeWhere((notification) => notification.id == id);
  }

  @override
  Future<bool> requestPermission() async {
    return permissionGranted;
  }

  @override
  Future<void> schedule(ScheduledLocalNotification notification) async {
    scheduled.removeWhere((existing) => existing.id == notification.id);
    scheduled.add(notification);
  }
}

class FakeCycleLogRepository implements CycleLogRepository {
  FakeCycleLogRepository({List<CycleLogEntry> initialEntries = const []}) {
    entries.addAll(
      initialEntries.map(
        (entry) => entry.copyWith(logDate: _dateOnly(entry.logDate)),
      ),
    );
    _nextId = entries.length + 1;
  }

  final List<CycleLogEntry> entries = <CycleLogEntry>[];
  late int _nextId;

  @override
  Future<int> deleteAllCycleLogs() async {
    final count = entries.length;
    entries.clear();
    return count;
  }

  @override
  Future<int> deleteCycleLog(int id) async {
    final before = entries.length;
    entries.removeWhere((entry) => entry.id == id);
    return before - entries.length;
  }

  @override
  Future<CycleLogEntry?> getCycleLogForDate(DateTime date) async {
    final target = _dateOnly(date);
    for (final entry in entries) {
      if (entry.logDate == target) {
        return entry;
      }
    }
    return null;
  }

  @override
  Future<List<CycleLogEntry>> getCycleLogs() async {
    final sorted = List<CycleLogEntry>.from(entries)
      ..sort((a, b) => b.logDate.compareTo(a.logDate));
    return List<CycleLogEntry>.unmodifiable(sorted);
  }

  @override
  Future<CycleLogEntry> saveCycleLog(CycleLogEntry entry) async {
    final targetDate = _dateOnly(entry.logDate);
    final existingIndex = entries.indexWhere(
      (existing) => existing.logDate == targetDate,
    );
    final saved = CycleLogEntry(
      id: existingIndex == -1 ? _nextId++ : entries[existingIndex].id,
      logDate: targetDate,
      flowLevel: entry.flowLevel,
      symptomTags: entry.symptomTags,
      moodTag: entry.moodTag,
      energyLevel: entry.energyLevel,
      note: entry.note,
      createdAt: existingIndex == -1
          ? entry.createdAt
          : entries[existingIndex].createdAt,
      updatedAt: entry.updatedAt,
    );

    if (existingIndex == -1) {
      entries.add(saved);
    } else {
      entries[existingIndex] = saved;
    }

    return saved;
  }

  @override
  Stream<List<CycleLogEntry>> watchCycleLogs() {
    return Stream<List<CycleLogEntry>>.value(
      List<CycleLogEntry>.unmodifiable(entries),
    );
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
