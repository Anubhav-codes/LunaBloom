import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/prediction/cycle_prediction_service.dart';
import '../../shared/widgets/luna_gradient_background.dart';
import '../../shared/widgets/moon_orb_timeline.dart';

class MoonOrbTimelinePreviewScreen extends StatefulWidget {
  const MoonOrbTimelinePreviewScreen({super.key});

  @override
  State<MoonOrbTimelinePreviewScreen> createState() =>
      _MoonOrbTimelinePreviewScreenState();
}

class _MoonOrbTimelinePreviewScreenState
    extends State<MoonOrbTimelinePreviewScreen> {
  static final DateTime _sampleToday = DateTime(2026, 5, 12);
  static final CyclePrediction _samplePrediction = CyclePrediction(
    hasAnchorDate: true,
    anchorDate: DateTime(2026, 5),
    predictedPeriodStart: DateTime(2026, 5, 29),
    predictedPeriodEnd: DateTime(2026, 6, 2),
    cycleLengthDays: 28,
    cycleDay: 12,
    progress: 11 / 28,
    confidenceLabel: 'Pattern-based estimate',
    explanation:
        'Preview data only. Estimates are based only on entered information.',
  );

  int _selectedDay = _samplePrediction.cycleDay ?? 1;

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
                constraints: const BoxConstraints(maxWidth: 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Moon Orb Timeline', style: textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Debug preview with sample estimates only.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: lunaTheme.supportText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.78),
                        borderRadius: AppRadius.medium,
                        border: Border.all(color: AppColors.outline),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: lunaTheme.softShadow,
                            blurRadius: 22,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: <Widget>[
                            MoonOrbTimeline(
                              prediction: _samplePrediction,
                              today: _sampleToday,
                              onSelectedDayChanged: (day) {
                                setState(() => _selectedDay = day);
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Selected day $_selectedDay',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _samplePrediction.explanation,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: lunaTheme.supportText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
