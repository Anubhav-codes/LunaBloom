import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/domain/entities/cycle_log_entry.dart';
import 'package:lunabloom/domain/services/symptom_pattern_service.dart';

void main() {
  const service = SymptomPatternService();

  test('summarizes symptom frequency within the selected window', () {
    final summary = service.summarize(
      logs: <CycleLogEntry>[
        _log(DateTime(2026, 5, 21), symptoms: const <String>['Cramps']),
        _log(
          DateTime(2026, 5, 15),
          symptoms: const <String>['Cramps', 'Fatigue'],
        ),
        _log(DateTime(2026, 4, 1), symptoms: const <String>['Headache']),
      ],
      today: DateTime(2026, 5, 21),
      window: SymptomTimeWindow.days30,
    );

    expect(summary.checkInCount, 2);
    expect(summary.symptomLogCount, 2);
    expect(summary.frequencies.first.name, 'Cramps');
    expect(summary.frequencies.first.count, 2);
    expect(summary.frequencies.last.name, 'Fatigue');
    expect(summary.patternSummaries.first, contains('Cramps tag was logged'));
  });

  test('counts duplicate symptom tags once per check-in day', () {
    final summary = service.summarize(
      logs: <CycleLogEntry>[
        _log(
          DateTime(2026, 5, 21),
          symptoms: const <String>['Cramps', 'Cramps', ' '],
        ),
      ],
      today: DateTime(2026, 5, 21),
      window: SymptomTimeWindow.days30,
    );

    expect(summary.frequencies.single.count, 1);
  });

  test('degrades gracefully without symptom data', () {
    final summary = service.summarize(
      logs: <CycleLogEntry>[_log(DateTime(2026, 5, 21))],
      today: DateTime(2026, 5, 21),
      window: SymptomTimeWindow.days30,
    );

    expect(summary.hasSymptoms, isFalse);
    expect(summary.headline, 'No symptoms logged in this window');
    expect(summary.patternSummaries.single, contains('without symptom tags'));
  });

  test('uses medically safe non-diagnostic wording', () {
    final summary = service.summarize(
      logs: <CycleLogEntry>[
        _log(DateTime(2026, 5, 21), symptoms: const <String>['Headache']),
        _log(DateTime(2026, 5, 20), symptoms: const <String>['Headache']),
      ],
      today: DateTime(2026, 5, 21),
      window: SymptomTimeWindow.days30,
    );
    final combinedCopy = <String>[
      summary.headline,
      ...summary.patternSummaries,
      summary.doctorDiscussionPrompt,
      summary.accessibilitySummary,
    ].join(' ').toLowerCase();

    expect(combinedCopy, contains('not medical advice'));
    expect(combinedCopy, contains('qualified clinician'));
    expect(combinedCopy, isNot(contains('you have')));
    expect(combinedCopy, isNot(contains('diagnosis:')));
    expect(combinedCopy, isNot(contains('dangerous')));
  });
}

CycleLogEntry _log(DateTime date, {List<String> symptoms = const <String>[]}) {
  return CycleLogEntry(
    logDate: date,
    symptomTags: symptoms,
    createdAt: date,
    updatedAt: date,
  );
}
