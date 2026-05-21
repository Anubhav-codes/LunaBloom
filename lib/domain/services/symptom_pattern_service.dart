import '../entities/cycle_log_entry.dart';

enum SymptomTimeWindow {
  days30(30, '30 days'),
  days60(60, '60 days'),
  days90(90, '90 days');

  const SymptomTimeWindow(this.days, this.label);

  final int days;
  final String label;
}

class SymptomFrequency {
  const SymptomFrequency({
    required this.name,
    required this.count,
    required this.shareOfCheckIns,
  });

  final String name;
  final int count;
  final double shareOfCheckIns;
}

class SymptomPatternSummary {
  const SymptomPatternSummary({
    required this.window,
    required this.windowStart,
    required this.windowEnd,
    required this.checkInCount,
    required this.symptomLogCount,
    required this.frequencies,
    required this.patternSummaries,
  });

  final SymptomTimeWindow window;
  final DateTime windowStart;
  final DateTime windowEnd;
  final int checkInCount;
  final int symptomLogCount;
  final List<SymptomFrequency> frequencies;
  final List<String> patternSummaries;

  bool get hasSymptoms => frequencies.isNotEmpty;

  String get headline {
    if (checkInCount == 0) {
      return 'No check-ins in this window';
    }

    if (!hasSymptoms) {
      return 'No symptoms logged in this window';
    }

    if (frequencies.length == 1) {
      return 'Top logged symptom: ${frequencies.first.name}';
    }

    return '${frequencies.length} symptom patterns noted';
  }

  String get accessibilitySummary {
    if (checkInCount == 0) {
      return 'No check-ins were saved in the selected ${window.label} window.';
    }

    if (!hasSymptoms) {
      return '$checkInCount check-ins were saved in the selected ${window.label} window, with no symptoms logged.';
    }

    final top = frequencies
        .take(4)
        .map((frequency) {
          return '${frequency.name} on ${frequency.count} check-in day${frequency.count == 1 ? '' : 's'}';
        })
        .join(', ');

    return 'Symptom constellation for the selected ${window.label} window. $top. These are user-entered patterns, not medical advice.';
  }

  String get doctorDiscussionPrompt {
    return 'If a pattern feels concerning, changes noticeably, or affects daily life, you may want to discuss it with a qualified clinician. LunaBloom does not diagnose conditions.';
  }
}

class SymptomPatternService {
  const SymptomPatternService();

  SymptomPatternSummary summarize({
    required List<CycleLogEntry> logs,
    required DateTime today,
    required SymptomTimeWindow window,
  }) {
    final end = _dateOnly(today);
    final start = end.subtract(Duration(days: window.days - 1));
    final windowLogs = logs
        .where((log) {
          final date = _dateOnly(log.logDate);
          return !date.isBefore(start) && !date.isAfter(end);
        })
        .toList(growable: false);
    final counts = <String, int>{};

    for (final log in windowLogs) {
      final uniqueSymptoms = log.symptomTags
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toSet();

      for (final symptom in uniqueSymptoms) {
        counts.update(symptom, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    final frequencies =
        counts.entries
            .map(
              (entry) => SymptomFrequency(
                name: entry.key,
                count: entry.value,
                shareOfCheckIns: windowLogs.isEmpty
                    ? 0
                    : entry.value / windowLogs.length,
              ),
            )
            .toList()
          ..sort((a, b) {
            final countCompare = b.count.compareTo(a.count);
            if (countCompare != 0) {
              return countCompare;
            }

            return a.name.compareTo(b.name);
          });

    return SymptomPatternSummary(
      window: window,
      windowStart: start,
      windowEnd: end,
      checkInCount: windowLogs.length,
      symptomLogCount: windowLogs
          .where((log) => log.symptomTags.any((tag) => tag.trim().isNotEmpty))
          .length,
      frequencies: List<SymptomFrequency>.unmodifiable(frequencies),
      patternSummaries: _summariesFor(
        frequencies: frequencies,
        checkInCount: windowLogs.length,
        window: window,
      ),
    );
  }

  List<String> _summariesFor({
    required List<SymptomFrequency> frequencies,
    required int checkInCount,
    required SymptomTimeWindow window,
  }) {
    if (checkInCount == 0) {
      return <String>[
        'Add optional check-ins to see symptom patterns for this time window.',
      ];
    }

    if (frequencies.isEmpty) {
      return <String>[
        'You saved $checkInCount check-in${checkInCount == 1 ? '' : 's'} in this window without symptom tags.',
      ];
    }

    final summaries = <String>[];
    final top = frequencies.first;
    summaries.add(
      'The ${top.name} tag was logged on ${top.count} check-in day${top.count == 1 ? '' : 's'} in the last ${window.label}.',
    );

    final recurring = frequencies
        .where((frequency) => frequency.count >= 2)
        .skip(1)
        .take(2)
        .toList(growable: false);
    if (recurring.isNotEmpty) {
      final names = _joinNames(recurring.map((frequency) => frequency.name));
      summaries.add('$names were also logged more than once.');
    }

    summaries.add(
      'These patterns are based only on symptoms you entered and are not medical advice.',
    );

    return summaries;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

String _joinNames(Iterable<String> values) {
  final names = values.toList(growable: false);
  if (names.length == 1) {
    return names.single;
  }

  if (names.length == 2) {
    return '${names.first} and ${names.last}';
  }

  return '${names.take(names.length - 1).join(', ')}, and ${names.last}';
}
