import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/theme/lab_motion.dart';

void main() {
  testWidgets(
      'LabMotion.duration resolves normal durations and collapses to Duration.zero under disableAnimations',
      (WidgetTester tester) async {
    Duration? normalDuration;
    Duration? reducedDuration;

    await tester.pumpWidget(
      CupertinoApp(
        home: Builder(
          builder: (ctx) {
            normalDuration = LabMotion.duration(ctx, LabMotion.press);
            return MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Builder(
                builder: (rCtx) {
                  reducedDuration = LabMotion.duration(rCtx, LabMotion.press);
                  return const SizedBox.shrink();
                },
              ),
            );
          },
        ),
      ),
    );

    expect(normalDuration, const Duration(milliseconds: 110));
    expect(reducedDuration, Duration.zero);
  });

  testWidgets(
      'GlassPressScale scales down on pointer down, resets on up, and skips scaling under disableAnimations',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: GlassPressScale(
              child: SizedBox(
                key: ValueKey('target_box'),
                width: 120,
                height: 48,
              ),
            ),
          ),
        ),
      ),
    );

    AnimatedScale scaleWidget() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale));

    expect(scaleWidget().scale, 1.0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('target_box'))),
    );
    await tester.pump();
    expect(scaleWidget().scale, 0.975);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scaleWidget().scale, 1.0);

    // Verify reduced motion suppresses scaling completely.
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: CupertinoApp(
          home: CupertinoPageScaffold(
            child: Center(
              child: GlassPressScale(
                child: SizedBox(
                  key: ValueKey('reduced_box'),
                  width: 120,
                  height: 48,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final reducedGesture = await tester.startGesture(
      tester.getCenter(find.byKey(const ValueKey('reduced_box'))),
    );
    await tester.pump();
    expect(scaleWidget().scale, 1.0);
    expect(scaleWidget().duration, Duration.zero);
    await reducedGesture.up();
  });
}
