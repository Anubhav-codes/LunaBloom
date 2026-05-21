import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/cycle_log_entry.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/prediction/cycle_prediction_service.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../shared/widgets/luna_gradient_background.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    required UserSettingsRepository settingsRepository,
    required CycleLogRepository cycleLogRepository,
    CyclePredictionService predictionService = const CyclePredictionService(),
    super.key,
  }) : _settingsRepository = settingsRepository,
       _cycleLogRepository = cycleLogRepository,
       _predictionService = predictionService;

  final UserSettingsRepository _settingsRepository;
  final CycleLogRepository _cycleLogRepository;
  final CyclePredictionService _predictionService;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late Future<_CalendarData> _calendarFuture;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _calendarFuture = _loadCalendar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: FutureBuilder<_CalendarData>(
            future: _calendarFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return _CalendarContent(
                data: snapshot.data!,
                visibleMonth: _visibleMonth,
                onPreviousMonth: () => _changeMonth(-1),
                onNextMonth: () => _changeMonth(1),
                onSelectDate: _showDateDetails,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<_CalendarData> _loadCalendar() async {
    final settings = await widget._settingsRepository.getOrCreateSettings();
    final logs = await widget._cycleLogRepository.getCycleLogs();
    final today = _dateOnly(DateTime.now());
    final prediction = widget._predictionService.predict(
      settings: settings,
      logs: logs,
      today: today,
    );

    return _CalendarData(
      settings: settings,
      logsByDate: <DateTime, CycleLogEntry>{
        for (final log in logs) _dateOnly(log.logDate): log,
      },
      predictedDates: _predictedDates(prediction),
      today: today,
    );
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  Future<void> _showDateDetails(_CalendarDay day) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return _DateDetailSheet(day: day);
      },
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _calendarFuture = _loadCalendar();
    });
  }

  List<DateTime> _predictedDates(CyclePrediction prediction) {
    final start = prediction.predictedPeriodStart;
    final end = prediction.predictedPeriodEnd;
    if (start == null || end == null) {
      return const <DateTime>[];
    }

    final dates = <DateTime>[];
    var cursor = _dateOnly(start);
    final last = _dateOnly(end);
    while (!cursor.isAfter(last)) {
      dates.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }
    return dates;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

class _CalendarContent extends StatelessWidget {
  const _CalendarContent({
    required this.data,
    required this.visibleMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final _CalendarData data;
  final DateTime visibleMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<_CalendarDay> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final days = _daysForMonth();

    return Center(
      child: SingleChildScrollView(
        padding: AppSpacing.screen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Calendar', style: textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Confirmed logs, check-ins, and estimated windows are shown with text labels.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: lunaTheme.supportText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _MonthHeader(
                month: visibleMonth,
                onPreviousMonth: onPreviousMonth,
                onNextMonth: onNextMonth,
              ),
              const SizedBox(height: AppSpacing.md),
              const _CalendarLegend(),
              const SizedBox(height: AppSpacing.lg),
              _CalendarGrid(
                days: days,
                onSelectDate: onSelectDate,
                discreetMode: data.settings.discreetModeEnabled,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_CalendarDay> _daysForMonth() {
    final first = DateTime(visibleMonth.year, visibleMonth.month);
    final dayCount = DateTime(visibleMonth.year, visibleMonth.month + 1, 0).day;
    final leadingBlanks = first.weekday - DateTime.monday;
    final days = <_CalendarDay>[
      for (var index = 0; index < leadingBlanks; index += 1)
        _CalendarDay.empty(),
    ];

    for (var day = 1; day <= dayCount; day += 1) {
      final date = DateTime(visibleMonth.year, visibleMonth.month, day);
      final log = data.logsByDate[date];
      days.add(
        _CalendarDay(
          date: date,
          log: log,
          isPredicted: data.predictedDates.contains(date),
          isToday: date == data.today,
        ),
      );
    }

    while (days.length % 7 != 0) {
      days.add(_CalendarDay.empty());
    }

    return days;
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Previous month',
          onPressed: onPreviousMonth,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            _formatMonth(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          tooltip: 'Next month',
          onPressed: onNextMonth,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: const <Widget>[
        _LegendItem(label: 'Log', detail: 'confirmed period log'),
        _LegendItem(label: 'Est', detail: 'predicted period window'),
        _LegendItem(label: 'Check', detail: 'daily check-in'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.label, required this.detail});

  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.76),
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StateBadge(label: label, compact: false),
          const SizedBox(width: AppSpacing.xs),
          Text(detail, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.days,
    required this.onSelectDate,
    required this.discreetMode,
  });

  static const double _minimumCellSize = 44;

  final List<_CalendarDay> days;
  final ValueChanged<_CalendarDay> onSelectDate;
  final bool discreetMode;

  @override
  Widget build(BuildContext context) {
    final weekdayStyle = Theme.of(context).textTheme.titleSmall;

    return LayoutBuilder(
      builder: (context, constraints) {
        const minimumGridWidth = _minimumCellSize * 7 + AppSpacing.xs * 6;
        final gridWidth = constraints.maxWidth < minimumGridWidth
            ? minimumGridWidth
            : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: gridWidth,
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    for (final label in const <String>[
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ])
                      Expanded(
                        child: Center(child: Text(label, style: weekdayStyle)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: days.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: AppSpacing.xs,
                    crossAxisSpacing: AppSpacing.xs,
                    childAspectRatio: 0.74,
                  ),
                  itemBuilder: (context, index) {
                    final day = days[index];
                    if (day.date == null) {
                      return const SizedBox.shrink();
                    }

                    return _CalendarDateCell(
                      day: day,
                      discreetMode: discreetMode,
                      onTap: () => onSelectDate(day),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CalendarDateCell extends StatelessWidget {
  const _CalendarDateCell({
    required this.day,
    required this.discreetMode,
    required this.onTap,
  });

  final _CalendarDay day;
  final bool discreetMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = day.date!;
    final labels = day.stateLabels(discreetMode: discreetMode);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: _semanticLabel(day, discreetMode: discreetMode),
      child: InkWell(
        borderRadius: AppRadius.small,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          padding: const EdgeInsets.all(AppSpacing.xxs),
          decoration: BoxDecoration(
            color: day.isToday
                ? AppColors.sageMist
                : Theme.of(context).colorScheme.surface.withValues(alpha: 0.7),
            borderRadius: AppRadius.small,
            border: Border.all(
              color: day.isToday ? AppColors.sageCalm : AppColors.outline,
              width: day.isToday ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('${date.day}', style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              for (final label in labels.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: ExcludeSemantics(
                    child: _StateBadge(label: label, compact: true),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  const _StateBadge({required this.label, required this.compact});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = switch (label) {
      'Log' => (AppColors.coralSoft, AppColors.deepPlum),
      'Est' => (AppColors.lavenderMist, AppColors.deepPlum),
      'Check' => (AppColors.sageMist, AppColors.deepPlum),
      _ => (AppColors.moonIvory, AppColors.deepPlum),
    };

    return Semantics(
      label: _stateDescription(label),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 4 : AppSpacing.xs,
          vertical: compact ? 1 : 3,
        ),
        decoration: BoxDecoration(
          color: colors.$1,
          borderRadius: AppRadius.pill,
          border: Border.all(color: colors.$2.withValues(alpha: 0.22)),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.$2,
            fontSize: compact ? 10 : 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DateDetailSheet extends StatelessWidget {
  const _DateDetailSheet({required this.day});

  final _CalendarDay day;

  @override
  Widget build(BuildContext context) {
    final date = day.date!;
    final labels = day.stateLabels(discreetMode: false);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Date details', style: textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(_formatFullDate(date), style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: labels.isEmpty
                  ? const <Widget>[_StateBadge(label: 'No log', compact: false)]
                  : labels
                        .map(
                          (label) => _StateBadge(label: label, compact: false),
                        )
                        .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(_detailCopy(day), style: textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () {
                final routeDate = _formatRouteDate(date);
                Navigator.of(context).pop();
                context.push('/daily-check-in?date=$routeDate');
              },
              icon: const Icon(Icons.edit_outlined),
              label: Text(day.log == null ? 'Add check-in' : 'Edit check-in'),
            ),
          ],
        ),
      ),
    );
  }

  String _detailCopy(_CalendarDay day) {
    if (day.log?.flowLevel != null) {
      return 'Confirmed period log. You can edit the check-in for this date.';
    }
    if (day.log != null) {
      return 'Daily check-in saved for this date.';
    }
    if (day.isPredicted) {
      return 'Predicted period window based only on information you entered.';
    }
    return 'No check-in or prediction for this date.';
  }
}

class _CalendarData {
  const _CalendarData({
    required this.settings,
    required this.logsByDate,
    required this.predictedDates,
    required this.today,
  });

  final UserSettings settings;
  final Map<DateTime, CycleLogEntry> logsByDate;
  final List<DateTime> predictedDates;
  final DateTime today;
}

class _CalendarDay {
  const _CalendarDay({
    required this.date,
    required this.log,
    required this.isPredicted,
    required this.isToday,
  });

  factory _CalendarDay.empty() {
    return const _CalendarDay(
      date: null,
      log: null,
      isPredicted: false,
      isToday: false,
    );
  }

  final DateTime? date;
  final CycleLogEntry? log;
  final bool isPredicted;
  final bool isToday;

  List<String> stateLabels({required bool discreetMode}) {
    if (discreetMode) {
      return log != null || isPredicted ? const <String>['Private'] : const [];
    }

    return <String>[
      if (log?.flowLevel != null) 'Log',
      if (isPredicted && log?.flowLevel == null) 'Est',
      if (log != null && log?.flowLevel == null) 'Check',
    ];
  }
}

String _semanticLabel(_CalendarDay day, {required bool discreetMode}) {
  final date = day.date!;
  final states = day
      .stateLabels(discreetMode: discreetMode)
      .map(_stateDescription)
      .toList(growable: false);
  final stateCopy = states.isEmpty ? 'no saved state' : states.join(', ');
  final todayCopy = day.isToday ? ', today' : '';
  return '${_formatFullDate(date)}$todayCopy, $stateCopy';
}

String _stateDescription(String label) {
  return switch (label) {
    'Log' => 'confirmed period log',
    'Est' => 'predicted period window',
    'Check' => 'daily check-in',
    'Private' => 'private saved or estimated state',
    'No log' => 'no saved log',
    _ => label,
  };
}

String _formatMonth(DateTime date) {
  return '${_monthName(date.month)} ${date.year}';
}

String _formatFullDate(DateTime date) {
  return '${_monthName(date.month)} ${date.day}, ${date.year}';
}

String _formatRouteDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String _monthName(int month) {
  const months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return months[month - 1];
}
