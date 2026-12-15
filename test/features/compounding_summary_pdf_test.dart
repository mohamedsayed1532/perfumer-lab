import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/features/formulas/data/formula_pdf_exporter.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/formulas/presentation/compounding_summary_sheet.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _CupertinoUiTestDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoUiTestDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_CupertinoUiTestDelegate old) => false;
}

FormulaWithMaterials _sampleFormulaData() {
  final now = DateTime(2026, 12, 16);
  return FormulaWithMaterials(
    formula: Formula(
      id: 'f1',
      name: 'Amber Night',
      version: 'v1.0',
      targetConcentrationPercent: 20,
      createdAt: now,
      updatedAt: now,
    ),
    items: const [],
  );
}

CompoundingExecutionResult _sampleResult() {
  return CompoundingExecutionResult(
    batchId: 'b1',
    batchNumber: 'MAT-2026-3160',
    totalWeighedGrams: 10.39,
    itemResults: [
      CompoundedBatchItemResult(
        materialId: 'm1',
        materialName: 'Hedione',
        weighedGrams: 0.300,
        previousStockGrams: 10.0,
        remainingStockGrams: 9.7,
      ),
    ],
  );
}

void main() {
  testWidgets(
      'CompoundingSummarySheet renders on 360px Arabic RTL screen without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          _CupertinoUiTestDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: CompoundingSummarySheet(
          result: _sampleResult(),
          formulaData: _sampleFormulaData(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text('تصدير ورقة تشغيلة المختبر (طباعة / مشاركة)'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  test('FormulaPdfExporter.buildBatchWorksheetPdfBytes builds valid PDF bytes',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final bytes = await FormulaPdfExporter.buildBatchWorksheetPdfBytes(
      _sampleResult(),
      _sampleFormulaData(),
    );

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
