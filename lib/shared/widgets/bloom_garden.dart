import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/entities/cycle_log_entry.dart';

class BloomGarden extends StatelessWidget {
  const BloomGarden({
    required this.entries,
    this.discreet = false,
    this.reduceMotion = false,
    super.key,
  });

  final List<CycleLogEntry> entries;
  final bool discreet;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final summary = BloomGardenSummary.fromEntries(entries);
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final disableAnimations =
        reduceMotion || MediaQuery.disableAnimationsOf(context);

    if (summary.isEmpty) {
      return Semantics(
        label:
            'Bloom garden is empty. Your garden will begin after your first optional check-in.',
        child: _GardenSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                height: 220,
                child: RepaintBoundary(
                  child: CustomPaint(
                    isComplex: true,
                    willChange: false,
                    painter: _BloomGardenPainter(
                      plants: const <_GardenPlant>[],
                      growth: 1,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('A quiet place to begin', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Your garden grows from saved check-ins. Missing days stay neutral and are never counted against you.',
                style: textTheme.bodyMedium?.copyWith(
                  color: lunaTheme.supportText,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final plants = _plantsFromEntries(summary.visibleEntries);

    return Semantics(
      label: summary.accessibilityLabel(discreet: discreet),
      child: _GardenSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: disableAnimations ? 1 : 0.82, end: 1),
              duration: disableAnimations
                  ? AppMotion.instant
                  : AppMotion.expressive,
              curve: AppMotion.silkEase,
              builder: (context, growth, child) {
                return SizedBox(
                  height: 260,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: !disableAnimations,
                      painter: _BloomGardenPainter(
                        plants: plants,
                        growth: growth,
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: const SizedBox.expand(),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              discreet ? summary.privateHeadline : summary.headline,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              discreet
                  ? 'Your garden uses local check-in counts while discreet mode is on.'
                  : summary.body,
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

class BloomGardenSummary {
  const BloomGardenSummary({
    required this.totalCheckIns,
    required this.flowLogs,
    required this.symptomLogs,
    required this.moodLogs,
    required this.energyLogs,
    required this.noteLogs,
    required this.visibleEntries,
  });

  final int totalCheckIns;
  final int flowLogs;
  final int symptomLogs;
  final int moodLogs;
  final int energyLogs;
  final int noteLogs;
  final List<CycleLogEntry> visibleEntries;

  bool get isEmpty => totalCheckIns == 0;

  String get headline {
    if (totalCheckIns == 1) {
      return '1 check-in planted';
    }

    return '$totalCheckIns check-ins planted';
  }

  String get privateHeadline {
    if (totalCheckIns == 1) {
      return '1 private check-in';
    }

    return '$totalCheckIns private check-ins';
  }

  String get body {
    final signals = <String>[
      if (moodLogs > 0) '$moodLogs mood note${moodLogs == 1 ? '' : 's'}',
      if (energyLogs > 0)
        '$energyLogs energy check${energyLogs == 1 ? '' : 's'}',
      if (symptomLogs > 0)
        '$symptomLogs symptom log${symptomLogs == 1 ? '' : 's'}',
      if (flowLogs > 0) '$flowLogs flow log${flowLogs == 1 ? '' : 's'}',
      if (noteLogs > 0) '$noteLogs private note${noteLogs == 1 ? '' : 's'}',
    ];

    if (signals.isEmpty) {
      return 'Each saved check-in adds a bloom. Gaps are left as open space, not a score.';
    }

    return '${_joinSignals(signals)} shaped this garden. It does not track streaks or judge missed days.';
  }

  String accessibilityLabel({required bool discreet}) {
    if (isEmpty) {
      return 'Bloom garden is empty. Missing days are not counted as failures.';
    }

    if (discreet) {
      return 'Bloom garden with $privateHeadline. Details are hidden in discreet mode.';
    }

    return '$headline. $body';
  }

  static BloomGardenSummary fromEntries(List<CycleLogEntry> entries) {
    final sorted = List<CycleLogEntry>.from(entries)
      ..sort((a, b) => a.logDate.compareTo(b.logDate));
    final visibleEntries = sorted.length > 18
        ? sorted.sublist(sorted.length - 18)
        : sorted;

    return BloomGardenSummary(
      totalCheckIns: sorted.length,
      flowLogs: sorted.where((entry) => entry.flowLevel != null).length,
      symptomLogs: sorted.where((entry) => entry.symptomTags.isNotEmpty).length,
      moodLogs: sorted.where((entry) => entry.moodTag != null).length,
      energyLogs: sorted.where((entry) => entry.energyLevel != null).length,
      noteLogs: sorted.where((entry) => entry.note != null).length,
      visibleEntries: List<CycleLogEntry>.unmodifiable(visibleEntries),
    );
  }
}

class _GardenSurface extends StatelessWidget {
  const _GardenSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: child,
      ),
    );
  }
}

class _GardenPlant {
  const _GardenPlant({
    required this.x,
    required this.height,
    required this.bloomSize,
    required this.stemColor,
    required this.bloomColor,
    required this.accentColor,
    required this.petals,
  });

  final double x;
  final double height;
  final double bloomSize;
  final Color stemColor;
  final Color bloomColor;
  final Color accentColor;
  final int petals;
}

List<_GardenPlant> _plantsFromEntries(List<CycleLogEntry> entries) {
  if (entries.isEmpty) {
    return const <_GardenPlant>[];
  }

  return <_GardenPlant>[
    for (var index = 0; index < entries.length; index += 1)
      _plantFromEntry(entries[index], index, entries.length),
  ];
}

_GardenPlant _plantFromEntry(CycleLogEntry entry, int index, int total) {
  final energy = entry.energyLevel ?? 3;
  final symptomWeight = entry.symptomTags.length.clamp(0, 4);
  final x = total == 1 ? 0.5 : (index + 0.5) / total;
  final height = 0.36 + energy * 0.045 + symptomWeight * 0.018;
  final bloomSize = 0.045 + (entry.moodTag == null ? 0 : 0.012);
  final bloomColor = switch (entry.moodTag) {
    'Calm' => AppColors.sageCalm,
    'Tender' => AppColors.roseQuartz,
    'Bright' => AppColors.coralWarmth,
    'Low' => AppColors.lavenderDeep,
    'Tense' => AppColors.roseShadow,
    _ => AppColors.waterBlue,
  };

  return _GardenPlant(
    x: x,
    height: height.clamp(0.32, 0.68).toDouble(),
    bloomSize: bloomSize,
    stemColor: entry.flowLevel == null
        ? AppColors.sageCalm
        : AppColors.lavenderDeep,
    bloomColor: bloomColor,
    accentColor: entry.note == null ? AppColors.moonIvory : AppColors.coralSoft,
    petals: 4 + symptomWeight,
  );
}

class _BloomGardenPainter extends CustomPainter {
  const _BloomGardenPainter({required this.plants, required this.growth});

  final List<_GardenPlant> plants;
  final double growth;

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height * 0.82;
    _drawGround(canvas, size, groundY);

    if (plants.isEmpty) {
      _drawEmptyGarden(canvas, size, groundY);
      return;
    }

    for (var index = 0; index < plants.length; index += 1) {
      _drawPlant(canvas, size, groundY, plants[index], index);
    }
  }

  void _drawGround(Canvas canvas, Size size, double groundY) {
    final groundRect = Rect.fromLTWH(
      size.width * 0.04,
      groundY - 18,
      size.width * 0.92,
      52,
    );
    final groundPaint = Paint()
      ..shader = const LinearGradient(
        colors: <Color>[
          AppColors.sageMist,
          AppColors.waterBlue,
          AppColors.lavenderMist,
        ],
      ).createShader(groundRect);

    canvas.drawRRect(
      RRect.fromRectAndRadius(groundRect, const Radius.circular(28)),
      groundPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.08, groundY)
        ..cubicTo(
          size.width * 0.26,
          groundY - 18,
          size.width * 0.38,
          groundY + 10,
          size.width * 0.56,
          groundY - 4,
        )
        ..cubicTo(
          size.width * 0.7,
          groundY - 16,
          size.width * 0.82,
          groundY + 8,
          size.width * 0.94,
          groundY - 8,
        ),
      Paint()
        ..color = AppColors.sageCalm.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawEmptyGarden(Canvas canvas, Size size, double groundY) {
    final center = Offset(size.width * 0.5, groundY - size.height * 0.24);
    final paint = Paint()
      ..color = AppColors.lavenderDeep.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < 3; index += 1) {
      final radius = 22.0 + index * 22;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi * 0.18,
        math.pi * 0.64,
        false,
        paint,
      );
    }
  }

  void _drawPlant(
    Canvas canvas,
    Size size,
    double groundY,
    _GardenPlant plant,
    int index,
  ) {
    final base = Offset(size.width * plant.x, groundY - 4);
    final sway = math.sin(index * 1.7) * 12;
    final height = size.height * plant.height * growth;
    final top = Offset(base.dx + sway, base.dy - height);
    final control = Offset(base.dx + sway * 0.4, base.dy - height * 0.52);
    final stemPath = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(control.dx, control.dy, top.dx, top.dy);
    final stemPaint = Paint()
      ..color = plant.stemColor.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(stemPath, stemPaint);
    _drawLeaf(canvas, control.translate(-9, 5), -0.7, plant.stemColor);
    if (index.isEven) {
      _drawLeaf(canvas, control.translate(10, -8), 0.8, plant.stemColor);
    }

    _drawBloom(
      canvas,
      top,
      size.shortestSide * plant.bloomSize * growth,
      plant,
    );
  }

  void _drawLeaf(Canvas canvas, Offset center, double angle, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 8),
      Paint()..color = color.withValues(alpha: 0.36),
    );
    canvas.restore();
  }

  void _drawBloom(
    Canvas canvas,
    Offset center,
    double radius,
    _GardenPlant plant,
  ) {
    for (var index = 0; index < plant.petals; index += 1) {
      final angle = math.pi * 2 * index / plant.petals;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * radius * 0.72,
        center.dy + math.sin(angle) * radius * 0.72,
      );

      canvas.save();
      canvas.translate(petalCenter.dx, petalCenter.dy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 1.05,
          height: radius * 1.55,
        ),
        Paint()..color = plant.bloomColor.withValues(alpha: 0.78),
      );
      canvas.restore();
    }

    canvas.drawCircle(
      center,
      radius * 0.46,
      Paint()..color = plant.accentColor.withValues(alpha: 0.94),
    );
  }

  @override
  bool shouldRepaint(covariant _BloomGardenPainter oldDelegate) {
    return oldDelegate.plants != plants || oldDelegate.growth != growth;
  }
}

String _joinSignals(List<String> signals) {
  if (signals.length == 1) {
    return signals.single;
  }

  if (signals.length == 2) {
    return '${signals.first} and ${signals.last}';
  }

  return '${signals.take(signals.length - 1).join(', ')}, and ${signals.last}';
}
