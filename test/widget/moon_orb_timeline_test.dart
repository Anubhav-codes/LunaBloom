import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunabloom/app/theme/app_theme.dart';
import 'package:lunabloom/domain/prediction/cycle_prediction_service.dart';
import 'package:lunabloom/shared/widgets/moon_orb_timeline.dart';

void main() {
  testWidgets('MoonOrbTimeline renders conservative phase copy', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TimelineHost(prediction: _prediction(cycleDay: 3, progress: 2 / 28)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MoonOrbTimeline), findsOneWidget);
    expect(find.text('Day 3'), findsOneWidget);
    expect(find.text('Period window'), findsOneWidget);
    expect(find.textContaining('guaranteed'), findsNothing);
  });

  testWidgets('MoonOrbTimeline supports tap selection', (
    WidgetTester tester,
  ) async {
    var selectedDay = 0;

    await tester.pumpWidget(
      _TimelineHost(
        prediction: _prediction(cycleDay: 3, progress: 2 / 28),
        onSelectedDayChanged: (day) => selectedDay = day,
      ),
    );
    await tester.pumpAndSettle();

    final center = tester.getCenter(find.byType(MoonOrbTimeline));
    await tester.tapAt(center.translate(0, -155));
    await tester.pumpAndSettle();

    expect(selectedDay, 1);
    expect(find.text('Day 1'), findsOneWidget);
  });

  testWidgets('MoonOrbTimeline exposes adjustable semantics', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      _TimelineHost(prediction: _prediction(cycleDay: 3, progress: 2 / 28)),
    );
    await tester.pumpAndSettle();

    final node = tester.getSemantics(find.bySemanticsLabel(RegExp('Day 3')));
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.increase), isTrue);
    expect(data.hasAction(SemanticsAction.decrease), isTrue);
    semantics.dispose();
  });

  testWidgets('MoonOrbTimeline renders with reduced motion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: _TimelineHost(
          prediction: _prediction(cycleDay: 11, progress: 10 / 28),
          reduceMotion: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Day 11'), findsOneWidget);
    expect(find.text('Estimated fertile window'), findsOneWidget);
  });

  testWidgets('MoonOrbTimeline shows a waiting state without history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _TimelineHost(
        prediction: const CyclePrediction(
          hasAnchorDate: false,
          anchorDate: null,
          predictedPeriodStart: null,
          predictedPeriodEnd: null,
          cycleLengthDays: null,
          cycleDay: null,
          progress: 0,
          confidenceLabel: 'Not enough information yet',
          explanation: 'Add cycle history to see estimates.',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Timeline begins soon'), findsOneWidget);
    expect(find.text('Add history to see estimates'), findsOneWidget);
  });
}

class _TimelineHost extends StatelessWidget {
  const _TimelineHost({
    required this.prediction,
    this.reduceMotion = false,
    this.onSelectedDayChanged,
  });

  final CyclePrediction prediction;
  final bool reduceMotion;
  final ValueChanged<int>? onSelectedDayChanged;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: MoonOrbTimeline(
              prediction: prediction,
              today: DateTime(2026, 5, 21),
              reduceMotion: reduceMotion,
              onSelectedDayChanged: onSelectedDayChanged,
            ),
          ),
        ),
      ),
    );
  }
}

CyclePrediction _prediction({required int cycleDay, required double progress}) {
  return CyclePrediction(
    hasAnchorDate: true,
    anchorDate: DateTime(2026, 5, 1),
    predictedPeriodStart: DateTime(2026, 5, 29),
    predictedPeriodEnd: DateTime(2026, 6, 2),
    cycleLengthDays: 28,
    cycleDay: cycleDay,
    progress: progress,
    confidenceLabel: 'Low confidence estimate',
    explanation: 'Based only on the information you entered.',
  );
}
