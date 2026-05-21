import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/luna_theme_extension.dart';

class CycleBloomOrb extends StatefulWidget {
  const CycleBloomOrb({
    required this.progress,
    required this.primaryLabel,
    required this.secondaryLabel,
    super.key,
  });

  final double progress;
  final String primaryLabel;
  final String secondaryLabel;

  @override
  State<CycleBloomOrb> createState() => _CycleBloomOrbState();
}

class _CycleBloomOrbState extends State<CycleBloomOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.ambient);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(CycleBloomOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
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
    final textTheme = Theme.of(context).textTheme;
    final lunaTheme = context.lunaTheme;

    return Semantics(
      label:
          '${widget.primaryLabel}. ${widget.secondaryLabel}. Cycle overview visualization.',
      child: AspectRatio(
        aspectRatio: 1,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            return RepaintBoundary(
              child: CustomPaint(
                isComplex: true,
                willChange: !reduceMotion,
                painter: _CycleBloomOrbPainter(
                  progress: widget.progress.clamp(0, 1).toDouble(),
                  pulse: reduceMotion ? 0 : _controller.value,
                  auraGradient: lunaTheme.auraGradient,
                ),
                child: Center(
                  child: Container(
                    width: 172,
                    height: 172,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surface.withValues(alpha: 0.72),
                      borderRadius: AppRadius.pill,
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          widget.primaryLabel,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          widget.secondaryLabel,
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
            );
          },
        ),
      ),
    );
  }

  void _syncMotion() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0;
      return;
    }

    if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }
}

class _CycleBloomOrbPainter extends CustomPainter {
  const _CycleBloomOrbPainter({
    required this.progress,
    required this.pulse,
    required this.auraGradient,
  });

  final double progress;
  final double pulse;
  final LinearGradient auraGradient;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final shortestSide = math.min(size.width, size.height);
    final radius = shortestSide * 0.42;
    final petalRadius = shortestSide * 0.055;
    final activePetals = (progress * 18).round();

    final auraPaint = Paint()
      ..shader = auraGradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    final trackPaint = Paint()
      ..color = AppColors.moonIvory.withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    final petalPaint = Paint()..color = AppColors.lavenderDeep;
    final inactivePetalPaint = Paint()
      ..color = AppColors.deepPlum.withValues(alpha: 0.12);

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      auraPaint,
    );

    for (var index = 0; index < 18; index += 1) {
      final angle = (-math.pi / 2) + (math.pi * 2 * index / 18);
      final bloom = index < activePetals;
      final lift = bloom ? 1 + (pulse * 0.12) : 1.0;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * (radius + petalRadius * 1.4),
        center.dy + math.sin(angle) * (radius + petalRadius * 1.4),
      );

      canvas.save();
      canvas.translate(petalCenter.dx, petalCenter.dy);
      canvas.rotate(angle + math.pi / 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: petalRadius * 1.6 * lift,
            height: petalRadius * 2.4 * lift,
          ),
          Radius.circular(petalRadius),
        ),
        bloom ? petalPaint : inactivePetalPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CycleBloomOrbPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.pulse != pulse ||
        oldDelegate.auraGradient != auraGradient;
  }
}
