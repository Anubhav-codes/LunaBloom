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
import '../../domain/services/symptom_pattern_service.dart';
import '../../shared/widgets/bloom_garden.dart';
import '../../shared/widgets/luna_gradient_background.dart';
import '../../shared/widgets/luna_pressable.dart';
import '../../shared/widgets/moon_orb_timeline.dart';

class LunaBloomHomeScreen extends StatefulWidget {
  const LunaBloomHomeScreen({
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
  State<LunaBloomHomeScreen> createState() => _LunaBloomHomeScreenState();
}

class _LunaBloomHomeScreenState extends State<LunaBloomHomeScreen> {
  late Future<_HomeDashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: FutureBuilder<_HomeDashboardData>(
            future: _dashboardFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return _HomeDashboard(
                data: snapshot.data!,
                onCheckIn: _openCheckIn,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<_HomeDashboardData> _loadDashboard() async {
    final settings = await widget._settingsRepository.getOrCreateSettings();
    final logs = await widget._cycleLogRepository.getCycleLogs();
    final today = _dateOnly(DateTime.now());
    final todayLog = await widget._cycleLogRepository.getCycleLogForDate(today);
    final prediction = widget._predictionService.predict(
      settings: settings,
      logs: logs,
      today: today,
    );

    return _HomeDashboardData(
      settings: settings,
      logs: logs,
      todayLog: todayLog,
      prediction: prediction,
      today: today,
    );
  }

  Future<void> _openCheckIn() async {
    await context.push('/daily-check-in');
    if (!mounted) {
      return;
    }

    setState(() {
      _dashboardFuture = _loadDashboard();
    });
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

class _HomeDashboard extends StatelessWidget {
  const _HomeDashboard({required this.data, required this.onCheckIn});

  final _HomeDashboardData data;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final discreet = data.settings.discreetModeEnabled;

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
                  const _HomeMark(),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          discreet ? 'Private overview' : 'LunaBloom',
                          style: textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          discreet
                              ? 'Sensitive details are softened while discreet mode is on.'
                              : 'A quiet view of your cycle patterns.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: lunaTheme.supportText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 720;
                  final orb = _OrbPanel(data: data);
                  final cards = Column(
                    children: <Widget>[
                      _PredictionCard(data: data),
                      const SizedBox(height: AppSpacing.md),
                      _CalendarCard(),
                      const SizedBox(height: AppSpacing.md),
                      _BloomGardenCard(data: data),
                      const SizedBox(height: AppSpacing.md),
                      _SymptomConstellationCard(data: data),
                      const SizedBox(height: AppSpacing.md),
                      _RemindersCard(data: data),
                      const SizedBox(height: AppSpacing.md),
                      _SettingsCard(),
                      const SizedBox(height: AppSpacing.md),
                      _CheckInCard(data: data, onCheckIn: onCheckIn),
                      const SizedBox(height: AppSpacing.md),
                      _PatternCard(data: data),
                    ],
                  );

                  if (compact) {
                    return Column(
                      children: <Widget>[
                        orb,
                        const SizedBox(height: AppSpacing.md),
                        cards,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: orb),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(child: cards),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbPanel extends StatelessWidget {
  const _OrbPanel({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final prediction = data.prediction;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          MoonOrbTimeline(
            prediction: prediction,
            today: data.today,
            discreet: data.settings.discreetModeEnabled,
            reduceMotion: data.settings.reducedMotionEnabled,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            prediction.hasAnchorDate
                ? prediction.confidenceLabel
                : 'Ready when you are',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            prediction.hasAnchorDate
                ? prediction.explanation
                : 'Add a daily check-in or setup date to begin a private pattern view.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.lunaTheme.supportText,
            ),
          ),
        ],
      ),
    );
  }
}

class _PredictionCard extends StatelessWidget {
  const _PredictionCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final prediction = data.prediction;
    final discreet = data.settings.discreetModeEnabled;

    final detail = !prediction.hasAnchorDate
        ? 'Add a last period start or a check-in with flow to see a predicted period window.'
        : discreet
        ? 'A private estimate is available. Open details when you are in a comfortable place.'
        : '${_formatWindow(prediction.predictedPeriodStart, prediction.predictedPeriodEnd)} based only on the information you entered.';

    return _DashboardSurface(
      child: _DashboardCardContent(
        icon: Icons.nightlight_round,
        title: 'Next predicted period',
        value: prediction.hasAnchorDate
            ? discreet
                  ? 'Private estimate'
                  : _daysUntilLabel(prediction.predictedPeriodStart, data.today)
            : 'No estimate yet',
        detail: detail,
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _DashboardCardContent(
            icon: Icons.calendar_month_outlined,
            title: 'Calendar',
            value: 'Month view',
            detail:
                'See confirmed logs, daily check-ins, and estimated windows with text labels.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: 'Open calendar',
            onPressed: () => context.push('/calendar'),
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  'Open calendar',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SymptomConstellationCard extends StatelessWidget {
  const _SymptomConstellationCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    const service = SymptomPatternService();
    final summary = service.summarize(
      logs: data.logs,
      today: data.today,
      window: SymptomTimeWindow.days60,
    );
    final discreet = data.settings.discreetModeEnabled;
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DashboardCardContent(
            icon: Icons.auto_awesome_outlined,
            title: discreet ? 'Private patterns' : 'Symptom constellation',
            value: discreet
                ? '${summary.symptomLogCount} private symptom log${summary.symptomLogCount == 1 ? '' : 's'}'
                : summary.headline,
            detail: discreet
                ? 'A softened symptom-pattern view is available.'
                : 'Explore recurring symptom tags without diagnosis or urgency scoring.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: 'Open symptom constellation',
            onPressed: () => context.push('/symptom-constellation'),
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  'Open patterns',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BloomGardenCard extends StatelessWidget {
  const _BloomGardenCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final summary = BloomGardenSummary.fromEntries(data.logs);
    final discreet = data.settings.discreetModeEnabled;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DashboardCardContent(
            icon: Icons.local_florist_outlined,
            title: discreet ? 'Private garden' : 'Bloom garden',
            value: summary.isEmpty
                ? 'Ready to grow'
                : discreet
                ? summary.privateHeadline
                : summary.headline,
            detail: summary.isEmpty
                ? 'Saved check-ins can become a soft garden without streaks or missed-day pressure.'
                : discreet
                ? 'A softened garden view is available from local check-ins.'
                : 'A gentle view of check-ins you chose to save, without streak tracking.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: 'Open bloom garden',
            onPressed: () => context.push('/bloom-garden'),
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  'Open garden',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemindersCard extends StatelessWidget {
  const _RemindersCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final enabled = data.settings.notificationsEnabled;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DashboardCardContent(
            icon: Icons.notifications_none,
            title: 'Reminders',
            value: enabled ? 'Local reminders on' : 'Reminders off',
            detail: enabled
                ? 'Neutral notification labels are scheduled on this device.'
                : 'Turn on optional local reminders with discreet labels.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: 'Open reminder settings',
            onPressed: () => context.push('/reminders'),
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  'Reminder settings',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _DashboardCardContent(
            icon: Icons.settings_outlined,
            title: 'Settings',
            value: 'Privacy controls',
            detail:
                'Manage discreet mode, exports, deletion, and medical-safety information.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: 'Open settings',
            onPressed: () => context.push('/settings'),
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  'Open settings',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  const _CheckInCard({required this.data, required this.onCheckIn});

  final _HomeDashboardData data;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    final checkedIn = data.todayLog != null;
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return _DashboardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _DashboardCardContent(
            icon: checkedIn ? Icons.check_circle_outline : Icons.spa_outlined,
            title: 'Today',
            value: checkedIn ? 'Check-in saved' : 'Open check-in',
            detail: checkedIn
                ? 'You can update today gently, with any fields left blank.'
                : 'Log flow, symptoms, mood, energy, or a private note only if you want to.',
          ),
          const SizedBox(height: AppSpacing.lg),
          LunaPressable(
            semanticLabel: checkedIn ? 'Update check-in' : 'Start check-in',
            onPressed: onCheckIn,
            borderRadius: AppRadius.small,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: lunaTheme.auraGradient,
                borderRadius: AppRadius.small,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: lunaTheme.softShadow,
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: AppSpacing.button,
                child: Text(
                  checkedIn ? 'Update check-in' : 'Daily check-in',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.plumInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.data});

  final _HomeDashboardData data;

  @override
  Widget build(BuildContext context) {
    final recent = data.recentLogs;
    final discreet = data.settings.discreetModeEnabled;

    if (recent.isEmpty) {
      return const _DashboardSurface(
        child: _DashboardCardContent(
          icon: Icons.auto_awesome_outlined,
          title: 'Recent pattern',
          value: 'Nothing logged yet',
          detail:
              'Your dashboard will stay calm until you choose to add check-ins.',
        ),
      );
    }

    final flowCount = recent.where((log) => log.flowLevel != null).length;
    final symptomCount = recent.expand((log) => log.symptomTags).toSet().length;
    final latestMood = recent
        .map((log) => log.moodTag)
        .whereType<String>()
        .firstOrNullValue;

    final detail = discreet
        ? 'Recent details are hidden while discreet mode is on.'
        : '$flowCount flow log${flowCount == 1 ? '' : 's'} and $symptomCount symptom pattern${symptomCount == 1 ? '' : 's'} saved locally.';

    return _DashboardSurface(
      child: _DashboardCardContent(
        icon: Icons.blur_on,
        title: 'Recent pattern',
        value: discreet
            ? '${recent.length} private check-ins'
            : latestMood == null
            ? '${recent.length} check-ins this week'
            : 'Most recent mood: $latestMood',
        detail: detail,
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNullValue {
    final iterator = this.iterator;
    if (!iterator.moveNext()) {
      return null;
    }
    return iterator.current;
  }
}

class _DashboardSurface extends StatelessWidget {
  const _DashboardSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.78),
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.lunaTheme.softShadow,
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DashboardCardContent extends StatelessWidget {
  const _DashboardCardContent({
    required this.icon,
    required this.title,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.sageCalm.withValues(alpha: 0.16),
            borderRadius: AppRadius.pill,
          ),
          child: Icon(icon, color: AppColors.sageCalm),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(value, style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                detail,
                style: textTheme.bodyMedium?.copyWith(
                  color: context.lunaTheme.supportText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeMark extends StatelessWidget {
  const _HomeMark();

  @override
  Widget build(BuildContext context) {
    final lunaTheme = context.lunaTheme;

    return Semantics(
      label: 'LunaBloom bloom mark',
      image: true,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: lunaTheme.auraGradient,
          borderRadius: AppRadius.large,
        ),
        child: const Icon(Icons.local_florist_outlined, color: AppColors.plum),
      ),
    );
  }
}

class _HomeDashboardData {
  const _HomeDashboardData({
    required this.settings,
    required this.logs,
    required this.todayLog,
    required this.prediction,
    required this.today,
  });

  final UserSettings settings;
  final List<CycleLogEntry> logs;
  final CycleLogEntry? todayLog;
  final CyclePrediction prediction;
  final DateTime today;

  List<CycleLogEntry> get recentLogs {
    final floor = today.subtract(const Duration(days: 6));
    return logs
        .where(
          (log) => !log.logDate.isBefore(floor) && !log.logDate.isAfter(today),
        )
        .toList(growable: false);
  }
}

String _daysUntilLabel(DateTime? date, DateTime today) {
  if (date == null) {
    return 'No estimate yet';
  }

  final days = date.difference(today).inDays;
  if (days == 0) {
    return 'Estimated around today';
  }
  if (days == 1) {
    return 'Estimated in 1 day';
  }
  return 'Estimated in $days days';
}

String _formatWindow(DateTime? start, DateTime? end) {
  if (start == null || end == null) {
    return 'No window yet';
  }

  return '${_formatDate(start)}-${_formatDate(end)}';
}

String _formatDate(DateTime date) {
  const months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}';
}
