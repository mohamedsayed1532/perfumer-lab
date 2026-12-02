import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

void main() {
  Widget wrapApp(Widget child, {Brightness brightness = Brightness.light}) {
    return CupertinoApp(
      theme: CupertinoThemeData(brightness: brightness),
      home: LiquidGlassBackground(
        child: CupertinoPageScaffold(
          backgroundColor: CupertinoColors.transparent,
          child: SafeArea(child: child),
        ),
      ),
    );
  }

  testWidgets('LiquidGlass defaults to zero-BackdropFilter lightweight glass',
      (tester) async {
    await tester.pumpWidget(
      wrapApp(
        const Center(
          child: LiquidGlass(
            padding: EdgeInsets.all(16),
            child: Text('Glass Card'),
          ),
        ),
      ),
    );

    expect(find.text('Glass Card'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LiquidGlass),
        matching: find.byType(BackdropFilter),
      ),
      findsNothing,
    );
  });

  testWidgets('LiquidGlassSearchField renders placeholder and emits onChanged',
      (tester) async {
    String latest = '';
    await tester.pumpWidget(
      wrapApp(
        Padding(
          padding: const EdgeInsets.all(16),
          child: LiquidGlassSearchField(
            placeholder: 'Search materials',
            onChanged: (v) => latest = v,
          ),
        ),
      ),
    );

    expect(find.text('Search materials'), findsOneWidget);
    await tester.enterText(find.byType(CupertinoSearchTextField), 'amber');
    await tester.pump();
    expect(latest, 'amber');
  });

  testWidgets('LiquidGlassSegmentedControl switches segments cleanly and meets 44px',
      (tester) async {
    String selected = 'all';
    await tester.pumpWidget(
      wrapApp(
        StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: LiquidGlassSegmentedControl<String>(
                groupValue: selected,
                children: const {
                  'all': Text('All'),
                  'top': Text('Top'),
                },
                onValueChanged: (v) {
                  if (v != null) setState(() => selected = v);
                },
              ),
            );
          },
        ),
      ),
    );

    final box = tester.renderObject<RenderBox>(
      find.byType(LiquidGlassSegmentedControl<String>),
    );
    expect(box.size.height, greaterThanOrEqualTo(44.0));

    await tester.tap(find.text('Top'));
    await tester.pumpAndSettle();
    expect(selected, 'top');
  });

  testWidgets('LiquidGlassSearchField focuses cleanly even without external FocusNode',
      (tester) async {
    await tester.pumpWidget(
      wrapApp(
        const Padding(
          padding: EdgeInsets.all(16),
          child: LiquidGlassSearchField(placeholder: 'Focus test'),
        ),
        brightness: Brightness.dark,
      ),
    );

    await tester.tap(find.byType(CupertinoSearchTextField));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'LiquidGlassButton supports primary/secondary/destructive with >=44px target',
      (tester) async {
    int taps = 0;
    await tester.pumpWidget(
      wrapApp(
        Column(
          children: [
            LiquidGlassButton(
              style: LiquidGlassButtonStyle.primary,
              onPressed: () => taps++,
              child: const Text('Primary'),
            ),
            LiquidGlassButton(
              style: LiquidGlassButtonStyle.secondary,
              onPressed: () => taps++,
              child: const Text('Secondary'),
            ),
            LiquidGlassButton(
              style: LiquidGlassButtonStyle.destructive,
              onPressed: () => taps++,
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );

    for (final label in ['Primary', 'Secondary', 'Delete']) {
      final box = tester.renderObject<RenderBox>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(LiquidGlassButton),
        ),
      );
      expect(box.size.height, greaterThanOrEqualTo(44.0));
      await tester.tap(find.text(label));
    }
    expect(taps, 3);
  });
}
