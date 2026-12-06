import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/lab_export_service.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/features/formulas/presentation/widgets/odor_radar_chart.dart';

void main() {
  test('LabExportService builds valid CSV and XLSX bytes for materials', () {
    final now = DateTime(2026, 12, 4);
    final materials = [
      Material(
        id: 'm1',
        name: 'Ambroxan',
        casNumber: '6790-58-5',
        pyramidNote: 'base',
        categoriesJson: '["Synthetic"]',
        dilutionPercent: 100.0,
        stockGrams: 25.0,
        costPerGram: 3.5,
        intensity: 4,
        density: 0.98,
        idealMaxPercent: 10.0,
        odorProfilesJson: '[]',
        hazardPictogramsJson: '[]',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final csvOut = LabExportService.buildMaterialsCsv(materials);
    expect(csvOut, contains('Ambroxan'));
    expect(csvOut, contains('6790-58-5'));

    final xlsxBytes = LabExportService.buildMaterialsExcelBytes(materials);
    expect(xlsxBytes.length, greaterThan(500));
    // XLSX is a ZIP container starting with "PK"
    expect(String.fromCharCodes(xlsxBytes.take(2)), 'PK');
  });

  test('AppPreferences preserves biometricLockEnabled across JSON round-trip',
      () {
    const prefs = AppPreferences(biometricLockEnabled: true);
    final decoded = AppPreferences.fromJson(prefs.toJson());
    expect(decoded.biometricLockEnabled, isTrue);
  });

  testWidgets('OdorRadarChart renders cleanly when given 3+ axes',
      (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: OdorRadarChart(
              axes: [
                OdorRadarAxis(label: 'Woody', value: 0.9),
                OdorRadarAxis(label: 'Amber', value: 0.7),
                OdorRadarAxis(label: 'Citrus', value: 0.4),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(OdorRadarChart), findsOneWidget);
  });

  testWidgets('Skeleton load pages render cleanly for formulas and materials',
      (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: CustomScrollView(slivers: [FormulasSkeletonSliver()]),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(FormulasSkeletonSliver), findsOneWidget);

    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: CustomScrollView(slivers: [MaterialsSkeletonSliver()]),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(MaterialsSkeletonSliver), findsOneWidget);

    await tester.pumpWidget(
      const CupertinoApp(
        home: GlassListSkeletonPage(withNavigationBar: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(GlassListSkeletonPage), findsOneWidget);
  });
}
