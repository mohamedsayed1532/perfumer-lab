import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/features/formulas/presentation/create_formula_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/create_material_sheet.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/create_or_edit_ready_oil_sheet.dart';
import 'package:perfumery_lab/main.dart';

void main() {
  testWidgets(
      'PerfumeryLabApp loads and presents Liquid Glass tab bar navigation with Large Titles',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: PerfumeryLabApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Verify Tab Bar items
    expect(find.text('Formulas'), findsWidgets);
    expect(find.text('Materials'), findsWidgets);
    expect(find.text('Ready Oils'), findsWidgets);
    expect(find.text('More'), findsWidgets);

    // Initial tab is Formulas (CupertinoSliverNavigationBar creates a large title and a collapsed title)
    expect(find.text('Formulas Lab'), findsWidgets);

    // Tap satellite + on Formulas tab -> directly opens CreateFormulaSheet
    await tester.tap(find.byKey(const ValueKey('satellite_quick_add')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CreateFormulaSheet), findsOneWidget);

    // Dismiss sheet
    await tester.tap(find.text('Cancel').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Materials tab -> satellite + directly opens CreateMaterialSheet
    await tester.tap(find.byKey(const ValueKey('tab_Materials')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Raw Materials'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('satellite_quick_add')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CreateMaterialSheet), findsOneWidget);
    await tester.tap(find.text('Cancel').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Ready Oils tab -> satellite + directly opens CreateOrEditReadyOilSheet
    await tester.tap(find.byKey(const ValueKey('tab_Ready Oils')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ready Fragrance Oils'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('satellite_quick_add')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CreateOrEditReadyOilSheet), findsOneWidget);
    await tester.tap(find.text('Cancel').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tap More -> Costing
    await tester.tap(find.byKey(const ValueKey('tab_More')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('more_Costing')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Costing & Pricing'), findsWidgets);

    // Tap More -> Aging
    await tester.tap(find.byKey(const ValueKey('tab_More')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('more_Aging')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Aging & Batches'), findsWidgets);

    // Tap More -> Utilities
    await tester.tap(find.byKey(const ValueKey('tab_More')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('more_Utilities')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Lab Utilities'), findsWidgets);
  });
}
