import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart' as db_pkg;
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/formulas/presentation/formulas_list_screen.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/materials/presentation/low_stock_shortage_screen.dart';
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

Widget _wrapHome({
  required db_pkg.AppDatabase db,
  Locale locale = const Locale('en'),
}) {
  final emptyCatalog = IfraCatalogData.parseFromStrings('[]', '[]');
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      databaseProvider.overrideWithValue(db),
      appPreferencesProvider.overrideWith(
        () => AppPreferencesNotifier(const AppPreferences()),
      ),
      ifraCatalogProvider.overrideWith((ref) async => emptyCatalog),
    ],
    child: CupertinoApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _CupertinoUiTestDelegate(),
      ],
      home: const FormulasListScreen(),
    ),
  );
}

Future<db_pkg.AppDatabase> _seedFormulasDb(WidgetTester tester) async {
  final db = db_pkg.AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(db.close);
  });

  final matRepo = MaterialsRepository(db);
  final formRepo = FormulasRepository(db);

  // Material 1: healthy stock, safe IFRA
  await matRepo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm_ok',
      name: 'Iso E Super',
      stockGrams: const Value(50.0),
      pyramidNote: const Value('base'),
    ),
  );
  // Material 2: low stock (0.2g <= 0.5g) and strict IFRA limit 0.40%
  await matRepo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm_low',
      name: 'Bergamot FCF',
      stockGrams: const Value(0.2),
      idealMaxPercent: const Value(0.40),
      pyramidNote: const Value('top'),
    ),
  );

  await formRepo.createFormula(
    db_pkg.FormulasCompanion.insert(
      id: 'f_safe',
      name: 'Amber Veil',
      targetConcentrationPercent: const Value(20.0),
    ),
  );
  await formRepo.addOrUpdateItem(
    db_pkg.FormulaItemsCompanion.insert(
      id: 'fi_1',
      formulaId: 'f_safe',
      materialId: 'm_ok',
      partsPerThousand: 1000.0,
    ),
  );

  await formRepo.createFormula(
    db_pkg.FormulasCompanion.insert(
      id: 'f_alert',
      name: 'Citrus Alert',
      targetConcentrationPercent: const Value(20.0),
    ),
  );
  await formRepo.addOrUpdateItem(
    db_pkg.FormulaItemsCompanion.insert(
      id: 'fi_2',
      formulaId: 'f_alert',
      materialId: 'm_low',
      partsPerThousand: 500.0,
    ),
  );

  return db;
}

void main() {
  testWidgets(
      'FormulasListScreen renders interactive 3-tile telemetry strip, toggles IFRA filter, opens LowStockShortageScreen, and flags low-stock formulas',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedFormulasDb(tester);
    await tester.pumpWidget(_wrapHome(db: db));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byKey(const ValueKey('kpi_ifra_filter')), findsOneWidget);
    expect(find.byKey(const ValueKey('kpi_stock_health')), findsOneWidget);
    expect(find.byKey(const ValueKey('kpi_catalog_reset')), findsOneWidget);
    expect(find.text('Amber Veil'), findsOneWidget);
    expect(find.text('Citrus Alert'), findsOneWidget);
    expect(find.byKey(const ValueKey('formula_low_stock_f_alert')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('formula_low_stock_f_safe')), findsNothing);
    expect(tester.takeException(), isNull);

    // Tapping IFRA KPI filters to non-compliant formula only
    await tester.tap(find.byKey(const ValueKey('kpi_ifra_filter')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Citrus Alert'), findsOneWidget);
    expect(find.text('Amber Veil'), findsNothing);

    // Tapping Catalog tile resets filter back to all formulas
    await tester.tap(find.byKey(const ValueKey('kpi_catalog_reset')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Amber Veil'), findsOneWidget);
    expect(find.text('Citrus Alert'), findsOneWidget);

    // Tapping Stock KPI pushes LowStockShortageScreen
    await tester.tap(find.byKey(const ValueKey('kpi_stock_health')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(LowStockShortageScreen), findsOneWidget);
  });

  testWidgets('FormulasListScreen renders cleanly on 360px Arabic RTL',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedFormulasDb(tester);
    await tester.pumpWidget(_wrapHome(db: db, locale: const Locale('ar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.byKey(const ValueKey('kpi_ifra_filter')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
