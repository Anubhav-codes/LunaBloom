import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/services/symptom_pattern_service.dart';

class SymptomConstellation extends StatelessWidget {
  const SymptomConstellation({
    required this.summary,
    this.discreet = false,
    super.key,
  });

  final SymptomPatternSummary summary;
  final bool discreet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final visibleFrequencies = summary.frequencies.take(6).toList();

    return Semantics(
      label: discreet
          ? 'Private symptom constellation. Details are softened while discreet mode is on.'
          : summary.accessibilitySummary,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.78),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                height: 260,
                child: RepaintBoundary(
                  child: CustomPaint(
                    isComplex: true,
                    willChange: false,
                    painter: _SymptomConstellationPainter(
                      frequencies: visibleFrequencies,
                      discreet: discreet,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                discreet ? 'Private pattern view' : summary.headline,
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                discreet
                    ? 'Symptom details are hidden while discreet mode is on.'
                    : summary.patternSummaries.first,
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

class SymptomFrequencyList extends StatelessWidget {
  const SymptomFrequencyList({
    required this.summary,
    this.discreet = false,
    super.key,
  });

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
            Text('Frequency', style: textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            if (summary.frequencies.isEmpty)
              Text(
                summary.checkInCount == 0
                    ? 'No check-ins in this window yet.'
                    : 'No symptoms were tagged in this window.',
                style: textTheme.bodyMedium?.copyWith(
                  color: lunaTheme.supportText,
                ),
              )
            else
              ...summary.frequencies.take(6).map((frequency) {
                final percent = (frequency.shareOfCheckIns * 100).round();
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          discreet ? 'Private symptom' : frequency.name,
                          style: textTheme.bodyLarge,
                        ),
                      ),
                      Text(
                        '${frequency.count} day${frequency.count == 1 ? '' : 's'}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: lunaTheme.supportText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      SizedBox(
                        width: 54,
                        child: Text(
                          '$percent%',
                          textAlign: TextAlign.end,
                          style: textTheme.bodyMedium?.copyWith(
                            color: lunaTheme.supportText,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _SymptomConstellationPainter extends CustomPainter {
  const _SymptomConstellationPainter({
    required this.frequencies,
    required this.discreet,
  });

  final List<SymptomFrequency> frequencies;
  final bool discreet;

  @override
  void paint(Canvas canvas, Size size) {
    _drawField(canvas, size);

    if (frequencies.isEmpty) {
      _drawEmptyField(canvas, size);
      return;
    }

    final stars = _stars(size);
    final linePaint = Paint()
      ..color = AppColors.lavenderDeep.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var index = 0; index < stars.length - 1; index += 1) {
      canvas.drawLine(stars[index].center, stars[index + 1].center, linePaint);
    }

    for (final star in stars) {
      final glowPaint = Paint()
        ..color = star.color.withValues(alpha: discreet ? 0.16 : 0.24);
      final starPaint = Paint()
        ..color = star.color.withValues(alpha: discreet ? 0.5 : 0.88);

      canvas.drawCircle(star.center, star.radius * 2.3, glowPaint);
      canvas.drawCircle(star.center, star.radius, starPaint);
      canvas.drawCircle(
        star.center,
        star.radius + 4,
        Paint()
          ..color = AppColors.moonIvory.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _drawField(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          AppColors.moonIvory,
          AppColors.waterBlue,
          AppColors.lavenderMist,
        ],
      ).createShader(rect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.md)),
      paint,
    );
  }

  void _drawEmptyField(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = AppColors.lavenderDeep.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (var index = 0; index < 3; index += 1) {
      canvas.drawCircle(center, 24 + index * 28, paint);
    }
  }

  List<_StarNode> _stars(Size size) {
    final palette = <Color>[
      AppColors.lavenderDeep,
      AppColors.sageCalm,
      AppColors.coralWarmth,
      AppColors.roseShadow,
      AppColors.waterBlue,
      AppColors.deepPlum,
    ];
    final maxCount = frequencies.first.count;

    return <_StarNode>[
      for (var index = 0; index < frequencies.length; index += 1)
        _StarNode(
          center: _positionFor(index, size),
          radius: 5 + 12 * (frequencies[index].count / maxCount),
          color: palette[index % palette.length],
        ),
    ];
  }

  Offset _positionFor(int index, Size size) {
    final positions = <Offset>[
      Offset(size.width * 0.24, size.height * 0.34),
      Offset(size.width * 0.58, size.height * 0.22),
      Offset(size.width * 0.76, size.height * 0.54),
      Offset(size.width * 0.42, size.height * 0.66),
      Offset(size.width * 0.2, size.height * 0.72),
      Offset(size.width * 0.68, size.height * 0.78),
    ];

    if (index < positions.length) {
      return positions[index];
    }

    final angle = math.pi * 2 * index / math.max(1, frequencies.length);
    return Offset(
      size.width * (0.5 + math.cos(angle) * 0.32),
      size.height * (0.5 + math.sin(angle) * 0.32),
    );
  }

  @override
  bool shouldRepaint(covariant _SymptomConstellationPainter oldDelegate) {
    return oldDelegate.frequencies != frequencies ||
        oldDelegate.discreet != discreet;
  }
}

class _StarNode {
  const _StarNode({
    required this.center,
    required this.radius,
    required this.color,
  });

  final Offset center;
  final double radius;
  final Color color;
}
