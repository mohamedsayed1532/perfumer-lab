import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/theme/lab_motion.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/features/formulas/presentation/widgets/concentration_dial.dart';

void main() {
  testWidgets('LiquidGlassSlideAction triggers only when dragged >= 80%',
      (WidgetTester tester) async {
    var triggered = 0;

    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: SizedBox(
              width: 300,
              child: LiquidGlassSlideAction(
                label: 'Slide to Compound',
                onSlideComplete: () async {
                  triggered++;
                },
              ),
            ),
          ),
        ),
      ),
    );

    // Partial drag should not trigger.
    await tester.drag(
      find.byKey(const ValueKey('liquid_glass_slide_thumb')),
      const Offset(80, 0),
    );
    await tester.pump();
    expect(triggered, 0);

    // Full drag >= 80% should trigger.
    await tester.drag(
      find.byKey(const ValueKey('liquid_glass_slide_thumb')),
      const Offset(260, 0),
    );
    await tester.pump();
    expect(triggered, 1);
  });

  testWidgets('ConcentrationDial renders and selects Extrait 30% preset',
      (WidgetTester tester) async {
    double? selected;

    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: ConcentrationDial(
              valuePercent: 20,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      ),
    );

    expect(find.text('20%'), findsOneWidget);
    expect(find.text('Eau de Parfum'), findsOneWidget);

    await tester.tap(find.text('Extrait 30%'));
    await tester.pump();
    expect(selected, 30.0);
  });

  testWidgets(
      'ConcentrationDialRing sweeps smoothly and resolves immediately with disableAnimations',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: ConcentrationDialRing(valuePercent: 20),
          ),
        ),
      ),
    );

    final tweenBuilder = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(tweenBuilder.duration, LabMotion.dial);
    await tester.pumpAndSettle();
    expect(find.text('20%'), findsOneWidget);
    expect(find.text('EdP'), findsOneWidget);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: CupertinoApp(
          home: CupertinoPageScaffold(
            child: Center(
              child: ConcentrationDialRing(valuePercent: 25),
            ),
          ),
        ),
      ),
    );
    final reducedTween = tester.widget<TweenAnimationBuilder<double>>(
      find.byType(TweenAnimationBuilder<double>),
    );
    expect(reducedTween.duration, Duration.zero);
    expect(find.text('25%'), findsOneWidget);
    expect(find.text('Extrait'), findsOneWidget);
  });
}
