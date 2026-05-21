import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';
import '../../domain/prediction/cycle_prediction_service.dart';

enum MoonOrbPhase { waiting, period, follicular, estimatedFertile, luteal }

/// A reusable, phase-aware cycle timeline with an original moon-orb treatment.
///
/// The widget visualizes estimates from [CyclePrediction] only. It does not add
/// medical interpretation, and fertile-window language must remain estimated.
class MoonOrbTimeline extends StatefulWidget {
  const MoonOrbTimeline({
    required this.prediction,
    required this.today,
    this.discreet = false,
    this.reduceMotion = false,
    this.onSelectedDayChanged,
    super.key,
  });

  final CyclePrediction prediction;
  final DateTime today;
  final bool discreet;
  final bool reduceMotion;
  final ValueChanged<int>? onSelectedDayChanged;

  @override
  State<MoonOrbTimeline> createState() => _MoonOrbTimelineState();
}

class _MoonOrbTimelineState extends State<MoonOrbTimeline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _selectedDay;

  int get _cycleLength => widget.prediction.cycleLengthDays ?? 28;

  @override
  void initState() {
    super.initState();
    _selectedDay = _initialSelectedDay();
    _controller = AnimationController(vsync: this, duration: AppMotion.ambient);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(MoonOrbTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.prediction != widget.prediction) {
      _selectedDay = _initialSelectedDay();
      _controller.value = 0;
    }
    _syncMotion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prediction = widget.prediction;
    final phase = _phaseForDay(_selectedDay);
    final phaseCopy = _copyForPhase(phase);
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;
    final hasEstimate = prediction.hasAnchorDate;
    final primary = !hasEstimate
        ? 'Timeline begins soon'
        : widget.discreet
        ? 'Private timeline'
        : 'Day $_selectedDay';
    final secondary = !hasEstimate
        ? 'Add history to see estimates'
        : widget.discreet
        ? 'Estimate hidden'
        : phaseCopy.label;
    final selectedDate = _selectedDate();
    final dateSemantics = selectedDate == null || widget.discreet
        ? ''
        : ' Approximate date ${_formatMonthDay(selectedDate)}.';

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, 430.0);
        return Semantics(
          liveRegion: true,
          label:
              '$primary. $secondary.$dateSemantics '
              '${phaseCopy.semanticDetail}. '
              'Based only on the information you entered.',
          value: hasEstimate ? 'Selected cycle day $_selectedDay' : null,
          increasedValue: hasEstimate
              ? 'Cycle day ${(_selectedDay + 1).clamp(1, _cycleLength)}'
              : null,
          decreasedValue: hasEstimate
              ? 'Cycle day ${(_selectedDay - 1).clamp(1, _cycleLength)}'
              : null,
          hint: hasEstimate
              ? 'Swipe up or down to move through estimated cycle days.'
              : null,
          onIncrease: hasEstimate ? () => _adjustSelectedDay(1) : null,
          onDecrease: hasEstimate ? () => _adjustSelectedDay(-1) : null,
          child: Center(
            child: SizedBox.square(
              dimension: side,
              child: Builder(
                builder: (gestureContext) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: hasEstimate
                        ? (details) => _selectFromPosition(
                            gestureContext,
                            details.localPosition,
                          )
                        : null,
                    onPanUpdate: hasEstimate
                        ? (details) => _selectFromPosition(
                            gestureContext,
                            details.localPosition,
                          )
                        : null,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final reduceMotion =
                            widget.reduceMotion ||
                            MediaQuery.disableAnimationsOf(context);
                        return RepaintBoundary(
                          child: CustomPaint(
                            isComplex: true,
                            willChange: !reduceMotion && hasEstimate,
                            painter: _MoonOrbTimelinePainter(
                              cycleLength: _cycleLength,
                              selectedDay: _selectedDay,
                              currentDay: prediction.cycleDay,
                              progress: prediction.progress.clamp(0, 1),
                              periodLength: _periodLength(prediction),
                              pulse: reduceMotion ? 0 : _controller.value,
                              phase: phase,
                              reduceMotion: reduceMotion,
                              auraGradient: lunaTheme.auraGradient,
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: Center(
                        child: FractionallySizedBox(
                          widthFactor: 0.54,
                          heightFactor: 0.54,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surface.withValues(alpha: 0.72),
                              borderRadius: AppRadius.pill,
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    primary,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    secondary,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: lunaTheme.supportText,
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
                },
              ),
            ),
          ),
        );
      },
    );
  }

  int _initialSelectedDay() {
    final day = widget.prediction.cycleDay ?? 1;
    return day.clamp(1, _cycleLength).toInt();
  }

  void _syncMotion() {
    final reduceMotion =
        widget.reduceMotion || MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || !widget.prediction.hasAnchorDate) {
      _controller.stop();
      _controller.value = 0;
      return;
    }

    if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  void _selectFromPosition(BuildContext context, Offset position) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox) {
      return;
    }

    final size = renderObject.size;
    final center = size.center(Offset.zero);
    final vector = position - center;
    final distance = vector.distance;
    if (distance < size.shortestSide * 0.2) {
      return;
    }

    var angle = math.atan2(vector.dy, vector.dx) + math.pi / 2;
    if (angle < 0) {
      angle += math.pi * 2;
    }

    final selectedDay = (angle / (math.pi * 2) * _cycleLength).floor() + 1;
    _setSelectedDay(selectedDay.clamp(1, _cycleLength).toInt());
  }

  void _setSelectedDay(int day) {
    if (day == _selectedDay) {
      return;
    }

    setState(() {
      _selectedDay = day;
    });
    widget.onSelectedDayChanged?.call(day);
  }

  void _adjustSelectedDay(int delta) {
    _setSelectedDay((_selectedDay + delta).clamp(1, _cycleLength).toInt());
  }

  MoonOrbPhase _phaseForDay(int day) {
    if (!widget.prediction.hasAnchorDate) {
      return MoonOrbPhase.waiting;
    }

    final periodLength = _periodLength(widget.prediction);
    if (day <= periodLength) {
      return MoonOrbPhase.period;
    }

    final fertileWindow = _estimatedFertileWindow(
      cycleLength: _cycleLength,
      periodLength: periodLength,
    );
    if (day >= fertileWindow.start && day <= fertileWindow.end) {
      return MoonOrbPhase.estimatedFertile;
    }

    if (day < fertileWindow.start) {
      return MoonOrbPhase.follicular;
    }

    return MoonOrbPhase.luteal;
  }

  DateTime? _selectedDate() {
    final anchorDate = widget.prediction.anchorDate;
    if (anchorDate == null) {
      return widget.prediction.hasAnchorDate ? widget.today : null;
    }

    return DateTime(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
    ).add(Duration(days: _selectedDay - 1));
  }
}

class _PhaseCopy {
  const _PhaseCopy({required this.label, required this.semanticDetail});

  final String label;
  final String semanticDetail;
}

_PhaseCopy _copyForPhase(MoonOrbPhase phase) {
  return switch (phase) {
    MoonOrbPhase.waiting => const _PhaseCopy(
      label: 'No estimate yet',
      semanticDetail: 'The timeline is waiting for cycle history.',
    ),
    MoonOrbPhase.period => const _PhaseCopy(
      label: 'Period window',
      semanticDetail: 'This day is in the period window estimate.',
    ),
    MoonOrbPhase.follicular => const _PhaseCopy(
      label: 'Pattern building',
      semanticDetail: 'This day is shown as part of the cycle pattern.',
    ),
    MoonOrbPhase.estimatedFertile => const _PhaseCopy(
      label: 'Estimated fertile window',
      semanticDetail:
          'This day is in an estimated fertile window, not a certainty signal.',
    ),
    MoonOrbPhase.luteal => const _PhaseCopy(
      label: 'Late-cycle estimate',
      semanticDetail: 'This day is shown as a late-cycle estimate.',
    ),
  };
}

int _periodLength(CyclePrediction prediction) {
  final start = prediction.predictedPeriodStart;
  final end = prediction.predictedPeriodEnd;
  if (start == null || end == null) {
    return 5;
  }

  return end.difference(start).inDays.abs() + 1;
}

({int start, int end}) _estimatedFertileWindow({
  required int cycleLength,
  required int periodLength,
}) {
  final ovulationEstimate = (cycleLength - 14).clamp(
    periodLength + 2,
    cycleLength,
  );
  final start = (ovulationEstimate - 5).clamp(periodLength + 1, cycleLength);
  final end = (ovulationEstimate + 1).clamp(start, cycleLength);
  return (start: start.toInt(), end: end.toInt());
}

String _formatMonthDay(DateTime date) {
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

class _MoonOrbTimelinePainter extends CustomPainter {
  const _MoonOrbTimelinePainter({
    required this.cycleLength,
    required this.selectedDay,
    required this.currentDay,
    required this.progress,
    required this.periodLength,
    required this.pulse,
    required this.phase,
    required this.reduceMotion,
    required this.auraGradient,
  });

  final int cycleLength;
  final int selectedDay;
  final int? currentDay;
  final double progress;
  final int periodLength;
  final double pulse;
  final MoonOrbPhase phase;
  final bool reduceMotion;
  final LinearGradient auraGradient;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final shortestSide = size.shortestSide;
    final orbitRadius = shortestSide * 0.39;
    final orbRadius = shortestSide * 0.225;
    final phaseColors = _colorsForPhase(phase);
    final glowRadius = orbRadius * (reduceMotion ? 1.06 : 1.08 + pulse * 0.04);

    _drawAura(canvas, center, glowRadius, phaseColors);
    _drawOrbit(canvas, center, orbitRadius);
    _drawPhaseBeads(canvas, center, orbitRadius);
    _drawProgressArc(canvas, center, orbitRadius);
    _drawCentralOrb(canvas, center, orbRadius, phaseColors);
  }

  void _drawAura(
    Canvas canvas,
    Offset center,
    double radius,
    _PhaseColors colors,
  ) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          colors.primary.withValues(alpha: 0.34),
          colors.secondary.withValues(alpha: 0.16),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5));

    canvas.drawCircle(center, radius * 1.5, paint);
  }

  void _drawOrbit(Canvas canvas, Offset center, double radius) {
    final trackPaint = Paint()
      ..color = AppColors.moonIvory.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final shadowPaint = Paint()
      ..color = AppColors.deepPlum.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18;

    canvas.drawCircle(center, radius, shadowPaint);
    canvas.drawCircle(center, radius, trackPaint);
  }

  void _drawProgressArc(Canvas canvas, Offset center, double radius) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final progressPaint = Paint()
      ..shader = auraGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      progressPaint,
    );
  }

  void _drawPhaseBeads(Canvas canvas, Offset center, double orbitRadius) {
    final fertileWindow = _estimatedFertileWindow(
      cycleLength: cycleLength,
      periodLength: periodLength,
    );

    for (var day = 1; day <= cycleLength; day += 1) {
      final angle = _angleForDay(day);
      final beadCenter = Offset(
        center.dx + math.cos(angle) * orbitRadius,
        center.dy + math.sin(angle) * orbitRadius,
      );
      final selected = day == selectedDay;
      final current = currentDay == day;
      final color = _beadColorForDay(day, fertileWindow);
      final radius = selected
          ? 7.2
          : current
          ? 5.8
          : 3.8;
      final paint = Paint()
        ..color = color.withValues(alpha: selected || current ? 0.96 : 0.58);

      canvas.drawCircle(beadCenter, radius, paint);
      if (selected) {
        canvas.drawCircle(
          beadCenter,
          radius + 4,
          Paint()
            ..color = color.withValues(alpha: 0.18)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }

  Color _beadColorForDay(int day, ({int start, int end}) fertileWindow) {
    if (day <= periodLength) {
      return AppColors.roseShadow;
    }
    if (day >= fertileWindow.start && day <= fertileWindow.end) {
      return AppColors.sageCalm;
    }
    if (day < fertileWindow.start) {
      return AppColors.waterBlue;
    }
    return AppColors.lavenderDeep;
  }

  void _drawCentralOrb(
    Canvas canvas,
    Offset center,
    double radius,
    _PhaseColors colors,
  ) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final orbPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.32, -0.42),
        colors: <Color>[AppColors.moonIvory, colors.primary, colors.secondary],
        stops: const <double>[0.05, 0.56, 1],
      ).createShader(rect);

    canvas.drawCircle(center, radius, orbPaint);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.deepPlum.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final wavePaint = Paint()
      ..color = colors.accent.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < 3; index += 1) {
      final vertical = center.dy - radius * 0.12 + index * radius * 0.16;
      final path = Path()
        ..moveTo(center.dx - radius * 0.52, vertical)
        ..cubicTo(
          center.dx - radius * 0.18,
          vertical - radius * 0.16,
          center.dx + radius * 0.12,
          vertical + radius * 0.16,
          center.dx + radius * 0.5,
          vertical,
        );
      canvas.drawPath(path, wavePaint);
    }

    canvas.drawCircle(
      center.translate(-radius * 0.22, -radius * 0.24),
      radius * 0.18,
      Paint()..color = AppColors.moonIvory.withValues(alpha: 0.5),
    );
  }

  double _angleForDay(int day) {
    return -math.pi / 2 + (math.pi * 2 * (day - 1) / cycleLength);
  }

  @override
  bool shouldRepaint(covariant _MoonOrbTimelinePainter oldDelegate) {
    return oldDelegate.cycleLength != cycleLength ||
        oldDelegate.selectedDay != selectedDay ||
        oldDelegate.currentDay != currentDay ||
        oldDelegate.progress != progress ||
        oldDelegate.periodLength != periodLength ||
        oldDelegate.pulse != pulse ||
        oldDelegate.phase != phase ||
        oldDelegate.reduceMotion != reduceMotion ||
        oldDelegate.auraGradient != auraGradient;
  }
}

class _PhaseColors {
  const _PhaseColors({
    required this.primary,
    required this.secondary,
    required this.accent,
  });

  final Color primary;
  final Color secondary;
  final Color accent;
}

_PhaseColors _colorsForPhase(MoonOrbPhase phase) {
  return switch (phase) {
    MoonOrbPhase.waiting => const _PhaseColors(
      primary: AppColors.lavenderMist,
      secondary: AppColors.waterBlue,
      accent: AppColors.sageCalm,
    ),
    MoonOrbPhase.period => const _PhaseColors(
      primary: AppColors.roseQuartz,
      secondary: AppColors.coralSoft,
      accent: AppColors.roseShadow,
    ),
    MoonOrbPhase.follicular => const _PhaseColors(
      primary: AppColors.waterBlue,
      secondary: AppColors.sageMist,
      accent: AppColors.sageCalm,
    ),
    MoonOrbPhase.estimatedFertile => const _PhaseColors(
      primary: AppColors.sageMist,
      secondary: AppColors.waterBlue,
      accent: AppColors.sageCalm,
    ),
    MoonOrbPhase.luteal => const _PhaseColors(
      primary: AppColors.lavenderMist,
      secondary: AppColors.roseQuartz,
      accent: AppColors.lavenderDeep,
    ),
  };
}
