import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/cycle_log_entry.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../domain/services/symptom_pattern_service.dart';
import '../../shared/widgets/luna_gradient_background.dart';
import '../../shared/widgets/symptom_constellation.dart';

class SymptomConstellationScreen extends StatefulWidget {
  const SymptomConstellationScreen({
    required this.settingsRepository,
    required this.cycleLogRepository,
    SymptomPatternService patternService = const SymptomPatternService(),
    super.key,
  }) : _patternService = patternService;

  final UserSettingsRepository settingsRepository;
  final CycleLogRepository cycleLogRepository;
  final SymptomPatternService _patternService;

  @override
  State<SymptomConstellationScreen> createState() =>
      _SymptomConstellationScreenState();
}

class _SymptomConstellationScreenState
    extends State<SymptomConstellationScreen> {
  late Future<_SymptomConstellationData> _dataFuture;
  SymptomTimeWindow _window = SymptomTimeWindow.days60;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return Scaffold(
      body: LunaGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screen,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: FutureBuilder<_SymptomConstellationData>(
                  future: _dataFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final data = snapshot.data!;
                    final summary = widget._patternService.summarize(
                      logs: data.logs,
                      today: DateTime.now(),
                      window: _window,
                    );
                    final discreet = data.settings.discreetModeEnabled;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.arrow_back),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                discreet
                                    ? 'Private patterns'
                                    : 'Symptom constellation',
                                style: textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          discreet
                              ? 'A softened view of symptom patterns.'
                              : 'A quiet map of symptoms you entered over time.',
                          style: textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'This view helps you notice recurring patterns. It is not medical advice, diagnosis, contraception, or emergency care.',
                          style: textTheme.bodyLarge?.copyWith(
                            color: lunaTheme.supportText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _WindowFilter(
                          selected: _window,
                          onSelected: (window) {
                            setState(() => _window = window);
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        SymptomConstellation(
                          summary: summary,
                          discreet: discreet,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SymptomFrequencyList(
                          summary: summary,
                          discreet: discreet,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _PatternSummaryCard(
                          summary: summary,
                          discreet: discreet,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<_SymptomConstellationData> _loadData() async {
    final settings = await widget.settingsRepository.getOrCreateSettings();
    final logs = await widget.cycleLogRepository.getCycleLogs();
    return _SymptomConstellationData(settings: settings, logs: logs);
  }
}

class _WindowFilter extends StatelessWidget {
  const _WindowFilter({required this.selected, required this.onSelected});

  final SymptomTimeWindow selected;
  final ValueChanged<SymptomTimeWindow> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: SymptomTimeWindow.values
          .map((window) {
            return ChoiceChip(
              label: Text(window.label),
              selected: selected == window,
              onSelected: (_) => onSelected(window),
              showCheckmark: true,
              checkmarkColor: AppColors.deepPlum,
              side: BorderSide(
                color: selected == window
                    ? AppColors.lavenderDeep
                    : AppColors.outline,
              ),
              selectedColor: AppColors.lavenderMist,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: 0.72),
            );
          })
          .toList(growable: false),
    );
  }
}

class _PatternSummaryCard extends StatelessWidget {
  const _PatternSummaryCard({required this.summary, required this.discreet});

  final SymptomPatternSummary summary;
  final bool discreet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.72),
        borderRadius: AppRadius.medium,
        border: Border.all(color: AppColors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Text summary', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            if (discreet)
              Text(
                'Pattern details are hidden while discreet mode is on.',
                style: textTheme.bodyMedium?.copyWith(
                  color: lunaTheme.supportText,
                ),
              )
            else
              ...summary.patternSummaries.map((pattern) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    pattern,
                    style: textTheme.bodyMedium?.copyWith(
                      color: lunaTheme.supportText,
                    ),
                  ),
                );
              }),
            const SizedBox(height: AppSpacing.sm),
            Text('For discussion', style: textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              summary.doctorDiscussionPrompt,
              style: textTheme.bodyMedium?.copyWith(
                color: lunaTheme.supportText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SymptomConstellationData {
  const _SymptomConstellationData({required this.settings, required this.logs});

  final UserSettings settings;
  final List<CycleLogEntry> logs;
}
