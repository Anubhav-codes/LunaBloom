import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/cycle_log_entry.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/cycle_log_repository.dart';
import '../../domain/repositories/user_settings_repository.dart';
import '../../shared/widgets/bloom_garden.dart';
import '../../shared/widgets/luna_gradient_background.dart';

class BloomGardenScreen extends StatefulWidget {
  const BloomGardenScreen({
    required this.settingsRepository,
    required this.cycleLogRepository,
    super.key,
  });

  final UserSettingsRepository settingsRepository;
  final CycleLogRepository cycleLogRepository;

  @override
  State<BloomGardenScreen> createState() => _BloomGardenScreenState();
}

class _BloomGardenScreenState extends State<BloomGardenScreen> {
  late Future<_BloomGardenData> _gardenFuture;

  @override
  void initState() {
    super.initState();
    _gardenFuture = _loadGarden();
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
                constraints: const BoxConstraints(maxWidth: 720),
                child: FutureBuilder<_BloomGardenData>(
                  future: _gardenFuture,
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final data = snapshot.data!;
                    final summary = BloomGardenSummary.fromEntries(data.logs);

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
                                data.settings.discreetModeEnabled
                                    ? 'Private garden'
                                    : 'Bloom garden',
                                style: textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          data.settings.discreetModeEnabled
                              ? 'A softened view of your check-ins.'
                              : 'A garden shaped by check-ins you chose to save.',
                          style: textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No streaks, penalties, or missed-day warnings. The garden reflects moments you recorded, based only on local data.',
                          style: textTheme.bodyLarge?.copyWith(
                            color: lunaTheme.supportText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        BloomGarden(
                          entries: data.logs,
                          discreet: data.settings.discreetModeEnabled,
                          reduceMotion: data.settings.reducedMotionEnabled,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _TextAlternative(
                          summary: summary,
                          discreet: data.settings.discreetModeEnabled,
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

  Future<_BloomGardenData> _loadGarden() async {
    final settings = await widget.settingsRepository.getOrCreateSettings();
    final logs = await widget.cycleLogRepository.getCycleLogs();
    return _BloomGardenData(settings: settings, logs: logs);
  }
}

class _TextAlternative extends StatelessWidget {
  const _TextAlternative({required this.summary, required this.discreet});

  final BloomGardenSummary summary;
  final bool discreet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return Semantics(
      label: 'Text summary alternative for the bloom garden.',
      child: DecoratedBox(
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
              const SizedBox(height: AppSpacing.xs),
              Text(
                summary.isEmpty
                    ? 'No check-ins have been saved yet.'
                    : discreet
                    ? '${summary.privateHeadline} saved locally.'
                    : '${summary.headline}. ${summary.body}',
                style: textTheme.bodyMedium?.copyWith(
                  color: lunaTheme.supportText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BloomGardenData {
  const _BloomGardenData({required this.settings, required this.logs});

  final UserSettings settings;
  final List<CycleLogEntry> logs;
}
