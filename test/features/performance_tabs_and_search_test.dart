import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart' as db_pkg;
import 'package:perfumery_lab/core/presentation/app_tab_scaffold.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/features/aging/presentation/aging_dashboard_screen.dart';
import 'package:perfumery_lab/features/costing/presentation/costing_dashboard_screen.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/formulas/presentation/formulas_list_screen.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/materials/presentation/dilution_maker_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/materials_list_screen.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/ready_oils_screen.dart';
import 'package:perfumery_lab/features/utilities/presentation/lab_utilities_screen.dart';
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

Widget _wrapApp({
  required Widget home,
  required db_pkg.AppDatabase db,
  AppPreferences initialPrefs = const AppPreferences(),
  IfraCatalogData? ifraCatalog,
}) {
  final catalog = ifraCatalog ?? IfraCatalogData.parseFromStrings('[]', '[]');
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      databaseProvider.overrideWithValue(db),
      appPreferencesProvider.overrideWith(
        () => AppPreferencesNotifier(initialPrefs),
      ),
      ifraCatalogProvider.overrideWith((ref) async => catalog),
    ],
    child: CupertinoApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _CupertinoUiTestDelegate(),
      ],
      home: home,
    ),
  );
}

db_pkg.AppDatabase _createMemoryDb(WidgetTester tester) {
  final db = db_pkg.AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(db.close);
  });
  return db;
}

Future<void> _seedTwoMaterials(db_pkg.AppDatabase db) async {
  final repo = MaterialsRepository(db);
  await repo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm_bergamot',
      name: 'Bergamot Oil',
      casNumber: const Value('8007-75-8'),
      pyramidNote: const Value('top'),
      stockGrams: const Value(50.0),
    ),
  );
  await repo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm_ambroxan',
      name: 'Ambroxan',
      casNumber: const Value('6790-58-5'),
      pyramidNote: const Value('base'),
      stockGrams: const Value(30.0),
    ),
  );
}

TickerMode _closestTickerMode(WidgetTester tester, Finder target) {
  return tester.widget<TickerMode>(
    find.ancestor(
      of: target,
      matching: find.byType(TickerMode, skipOffstage: false),
    ).first,
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'AppTabScaffold lazily mounts tabs on visit, pauses background TickerMode, and preserves visited state',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);

    await tester.pumpWidget(
      _wrapApp(home: const AppTabScaffold(), db: db),
    );
    await tester.pump();

    // Frame 1: only initial Formulas tab is mounted; unvisited tabs are absent.
    expect(
      find.byType(FormulasListScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      _closestTickerMode(
        tester,
        find.byType(FormulasListScreen, skipOffstage: false),
      ).enabled,
      isTrue,
    );
    expect(find.byType(MaterialsListScreen, skipOffstage: false), findsNothing);
    expect(find.byType(ReadyOilsScreen, skipOffstage: false), findsNothing);
    expect(
      find.byType(CostingDashboardScreen, skipOffstage: false),
      findsNothing,
    );
    expect(
      find.byType(AgingDashboardScreen, skipOffstage: false),
      findsNothing,
    );
    expect(find.byType(LabUtilitiesScreen, skipOffstage: false), findsNothing);

    // Visit Materials: mounts Materials, pauses Formulas TickerMode, leaves Costing unmounted.
    await tester.tap(find.byKey(const ValueKey('tab_Materials')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byType(MaterialsListScreen, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      _closestTickerMode(
        tester,
        find.byType(MaterialsListScreen, skipOffstage: false),
      ).enabled,
      isTrue,
    );
    expect(
      _closestTickerMode(
        tester,
        find.byType(FormulasListScreen, skipOffstage: false),
      ).enabled,
      isFalse,
    );
    expect(
      find.byType(CostingDashboardScreen, skipOffstage: false),
      findsNothing,
    );

    // Mutate state in Materials (select 'Top' filter), switch to Formulas, and switch back.
    await tester.tap(find.text('Top'));
    await tester.pump();
    expect(
      tester
          .widget<LiquidGlassSegmentedControl<String>>(
            find.byType(LiquidGlassSegmentedControl<String>),
          )
          .groupValue,
      'top',
    );

    await tester.tap(
      find.byKey(const ValueKey('tab_Formulas')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(
      _closestTickerMode(
        tester,
        find.byType(FormulasListScreen, skipOffstage: false),
      ).enabled,
      isTrue,
    );
    expect(
      _closestTickerMode(
        tester,
        find.byType(MaterialsListScreen, skipOffstage: false),
      ).enabled,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('tab_Materials')));
    await tester.pump();
    expect(
      _closestTickerMode(
        tester,
        find.byType(MaterialsListScreen, skipOffstage: false),
      ).enabled,
      isTrue,
    );
    expect(
      tester
          .widget<LiquidGlassSegmentedControl<String>>(
            find.byType(LiquidGlassSegmentedControl<String>),
          )
          .groupValue,
      'top',
    );
  });

  testWidgets(
      'MaterialsListScreen debounces non-empty search by 180ms, clears immediately, and scopes rebuilds',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);
    await _seedTwoMaterials(db);

    await tester.pumpWidget(
      _wrapApp(home: const MaterialsListScreen(), db: db),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsOneWidget);

    var screenRebuilds = 0;
    final prevRebuildCallback = debugOnRebuildDirtyWidget;
    addTearDown(() => debugOnRebuildDirtyWidget = prevRebuildCallback);
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is MaterialsListScreen) {
        screenRebuilds++;
      }
    };

    // Rapid typing resets debounce timer and keeps both rows until 180ms settles.
    final searchField = find.byType(CupertinoSearchTextField);
    await tester.enterText(searchField, 'Berg');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Ambroxan'), findsOneWidget);
    expect(find.text('Bergamot Oil'), findsOneWidget);

    await tester.enterText(searchField, 'Ambrox');
    await tester.pump(const Duration(milliseconds: 100));
    // 200ms since 'Berg', only 100ms since 'Ambrox': still not filtered yet.
    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    // 200ms since 'Ambrox': now filtered without rebuilding top-level MaterialsListScreen.
    expect(find.text('Ambroxan'), findsOneWidget);
    expect(find.text('Bergamot Oil'), findsNothing);
    expect(screenRebuilds, 0);

    // Clearing text to "" updates immediately without waiting 180ms.
    await tester.enterText(searchField, '');
    await tester.pump();
    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsOneWidget);
    expect(screenRebuilds, 0);
  });

  testWidgets(
      'MaterialsListScreen onSubmitted flushes non-empty search immediately without waiting 180ms',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);
    await _seedTwoMaterials(db);

    await tester.pumpWidget(
      _wrapApp(home: const MaterialsListScreen(), db: db),
    );
    await tester.pumpAndSettle();

    var screenRebuilds = 0;
    final prevRebuildCallback = debugOnRebuildDirtyWidget;
    addTearDown(() => debugOnRebuildDirtyWidget = prevRebuildCallback);
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is MaterialsListScreen) {
        screenRebuilds++;
      }
    };

    final searchField = find.byType(CupertinoSearchTextField);
    await tester.enterText(searchField, 'Berg');
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsNothing);
    expect(screenRebuilds, 0);

    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.takeException(), isNull);
    expect(find.text('Bergamot Oil'), findsOneWidget);
    expect(find.text('Ambroxan'), findsNothing);
  });

  testWidgets(
      'MaterialsListScreen cancels pending search debounce timer cleanly when popped mid-debounce',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);
    await _seedTwoMaterials(db);

    await tester.pumpWidget(
      _wrapApp(
        db: db,
        home: Builder(
          builder: (context) => CupertinoPageScaffold(
            child: Center(
              child: CupertinoButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute<void>(
                      builder: (_) => const MaterialsListScreen(),
                    ),
                  );
                },
                child: const Text('Open Materials'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Materials'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(CupertinoSearchTextField), 'Berg');
    await tester.pump(const Duration(milliseconds: 50));

    // Pop route mid-180ms debounce and advance past 180ms.
    Navigator.of(tester.element(find.byType(MaterialsListScreen))).pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 250));

    expect(tester.takeException(), isNull);
    expect(find.byType(MaterialsListScreen), findsNothing);
  });

  testWidgets(
      'DilutionMakerScreen and LabUtilitiesScreen narrow appPreferencesProvider watches via select',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);
    await _seedTwoMaterials(db);

    await tester.pumpWidget(
      _wrapApp(home: const DilutionMakerScreen(), db: db),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    var dilutionRebuilds = 0;
    final prevRebuildCallback = debugOnRebuildDirtyWidget;
    addTearDown(() => debugOnRebuildDirtyWidget = prevRebuildCallback);
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is DilutionMakerScreen) {
        dilutionRebuilds++;
      }
    };

    final container1 = ProviderScope.containerOf(
      tester.element(find.byType(DilutionMakerScreen)),
    );
    // State updates synchronously before async disk persistence (`_persist`).
    container1.read(appPreferencesProvider.notifier).setPricingDefaults(
          const PricingDefaults(defaultMultiplier: 4.0, solventCostPerGram: 0.0),
        );
    container1
        .read(appPreferencesProvider.notifier)
        .setBiometricLockEnabled(true);
    await tester.pump();
    expect(dilutionRebuilds, 0);

    container1.read(appPreferencesProvider.notifier).setPricingDefaults(
          const PricingDefaults(defaultMultiplier: 4.0, solventCostPerGram: 0.25),
        );
    await tester.pump();
    expect(dilutionRebuilds, 1);

    // LabUtilitiesScreen ignores pricingDefaults/odorTaxonomy and rebuilds on theme/locale/biometrics.
    await tester.pumpWidget(
      _wrapApp(home: const LabUtilitiesScreen(), db: db),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    var utilitiesRebuilds = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is LabUtilitiesScreen) {
        utilitiesRebuilds++;
      }
    };

    final container2 = ProviderScope.containerOf(
      tester.element(find.byType(LabUtilitiesScreen)),
    );
    container2.read(appPreferencesProvider.notifier).setPricingDefaults(
          const PricingDefaults(defaultMultiplier: 3.5),
        );
    container2
        .read(appPreferencesProvider.notifier)
        .setOdorTaxonomy('scentree');
    await tester.pump();
    expect(utilitiesRebuilds, 0);

    container2
        .read(appPreferencesProvider.notifier)
        .setThemeMode(AppThemeMode.light);
    await tester.pump();
    expect(utilitiesRebuilds, 1);
    expect(
      tester
          .widget<LiquidGlassSegmentedControl<AppThemeMode>>(
            find.byType(LiquidGlassSegmentedControl<AppThemeMode>),
          )
          .groupValue,
      AppThemeMode.light,
    );
  });

  test('formulasIfraComplianceProvider derives compliant counts and per-formula map from streams and catalog', () async {
    final now = DateTime(2026, 12, 7);
    final compliantMaterial = db_pkg.Material(
      id: 'm_ok',
      name: 'Bergamot FCF',
      casNumber: '8007-75-8',
      pyramidNote: 'top',
      categoriesJson: '[]',
      odorProfilesJson: '[]',
      dilutionPercent: 100.0,
      intensity: 3,
      hazardPictogramsJson: '[]',
      stockGrams: 10.0,
      costPerGram: 1.0,
      createdAt: now,
      updatedAt: now,
    );
    final restrictedMaterial = db_pkg.Material(
      id: 'm_iso',
      name: 'Isoeugenol',
      casNumber: '97-54-1',
      pyramidNote: 'heart',
      categoriesJson: '[]',
      odorProfilesJson: '[]',
      dilutionPercent: 100.0,
      intensity: 4,
      hazardPictogramsJson: '[]',
      stockGrams: 10.0,
      costPerGram: 1.0,
      createdAt: now,
      updatedAt: now,
    );
    final prohibitedMaterial = db_pkg.Material(
      id: 'm_prohib',
      name: 'Lyral',
      casNumber: '31906-04-4',
      pyramidNote: 'heart',
      categoriesJson: '[]',
      odorProfilesJson: '[]',
      dilutionPercent: 100.0,
      intensity: 4,
      hazardPictogramsJson: '[]',
      stockGrams: 10.0,
      costPerGram: 1.0,
      createdAt: now,
      updatedAt: now,
    );

    final fCompliant = FormulaWithMaterials(
      formula: db_pkg.Formula(
        id: 'f_ok',
        name: 'Safe Citrus',
        version: '1.0',
        targetConcentrationPercent: 20.0,
        createdAt: now,
        updatedAt: now,
      ),
      items: [
        FormulaItemWithMaterial(
          item: const db_pkg.FormulaItem(
            id: 'i1',
            formulaId: 'f_ok',
            materialId: 'm_ok',
            partsPerThousand: 100.0,
            specifiedDilutionPercent: 100.0,
          ),
          material: compliantMaterial,
        ),
      ],
    );
    final fViolation = FormulaWithMaterials(
      formula: db_pkg.Formula(
        id: 'f_viol',
        name: 'High Isoeugenol',
        version: '1.0',
        targetConcentrationPercent: 20.0,
        createdAt: now,
        updatedAt: now,
      ),
      items: [
        FormulaItemWithMaterial(
          item: const db_pkg.FormulaItem(
            id: 'i2',
            formulaId: 'f_viol',
            materialId: 'm_iso',
            partsPerThousand: 500.0,
            specifiedDilutionPercent: 100.0,
          ),
          material: restrictedMaterial,
        ),
      ],
    );
    final fProhibited = FormulaWithMaterials(
      formula: db_pkg.Formula(
        id: 'f_prohib',
        name: 'Banned Floral',
        version: '1.0',
        targetConcentrationPercent: 20.0,
        createdAt: now,
        updatedAt: now,
      ),
      items: [
        FormulaItemWithMaterial(
          item: const db_pkg.FormulaItem(
            id: 'i3',
            formulaId: 'f_prohib',
            materialId: 'm_prohib',
            partsPerThousand: 10.0,
            specifiedDilutionPercent: 100.0,
          ),
          material: prohibitedMaterial,
        ),
      ],
    );

    const stdJson = '''[
      {"key":"iso","name":"Isoeugenol","cas":["97-54-1"],"type":"RESTRICTION","categories":{"Cat 4":0.11}},
      {"key":"lyral","name":"Lyral","cas":["31906-04-4"],"type":"PROHIBITION","categories":{}}
    ]''';
    final catalog = IfraCatalogData.parseFromStrings(stdJson, '[]');

    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        formulasWithItemsStreamProvider.overrideWith(
          (ref) => Stream.value([fCompliant, fViolation, fProhibited]),
        ),
        ifraCatalogProvider.overrideWith((ref) async => catalog),
      ],
    );
    addTearDown(container.dispose);

    final sub = container.listen(formulasIfraComplianceProvider, (_, _) {});
    addTearDown(sub.close);

    // Before async streams/catalog resolve, empty/loading returns empty compliance cache.
    final initial = container.read(formulasIfraComplianceProvider);
    expect(initial.compliantCount, 0);
    expect(initial.byFormulaId, isEmpty);

    await container.read(formulasWithItemsStreamProvider.future);
    await container.read(ifraCatalogProvider.future);

    final compliance = container.read(formulasIfraComplianceProvider);
    expect(compliance.compliantCount, 1);
    expect(compliance.byFormulaId, {
      'f_ok': true,
      'f_viol': false,
      'f_prohib': false,
    });
    // Subsequent reads return the same cached instance without recomputing.
    expect(
      identical(container.read(formulasIfraComplianceProvider), compliance),
      isTrue,
    );
  });

  testWidgets(
      'FormulasListScreen displays cached IFRA compliance badges across filter switches',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = _createMemoryDb(tester);
    final matRepo = MaterialsRepository(db);
    final formRepo = FormulasRepository(db);

    await matRepo.createOrUpdateMaterial(
      db_pkg.MaterialsCompanion.insert(
        id: 'm_berg',
        name: 'Bergamot FCF',
        casNumber: const Value('8007-75-8'),
        pyramidNote: const Value('top'),
      ),
    );
    await matRepo.createOrUpdateMaterial(
      db_pkg.MaterialsCompanion.insert(
        id: 'm_iso',
        name: 'Isoeugenol',
        casNumber: const Value('97-54-1'),
        pyramidNote: const Value('heart'),
      ),
    );

    await formRepo.createFormula(
      db_pkg.FormulasCompanion.insert(
        id: 'f_safe',
        name: 'Safe EdP',
        targetConcentrationPercent: const Value(20.0),
      ),
    );
    await formRepo.addOrUpdateItem(
      db_pkg.FormulaItemsCompanion.insert(
        id: 'fi_safe',
        formulaId: 'f_safe',
        materialId: 'm_berg',
        partsPerThousand: 100.0,
      ),
    );

    await formRepo.createFormula(
      db_pkg.FormulasCompanion.insert(
        id: 'f_alert',
        name: 'Alert Concentrate',
        targetConcentrationPercent: const Value(100.0),
      ),
    );
    await formRepo.addOrUpdateItem(
      db_pkg.FormulaItemsCompanion.insert(
        id: 'fi_alert',
        formulaId: 'f_alert',
        materialId: 'm_iso',
        partsPerThousand: 500.0,
      ),
    );

    const stdJson = '''[
      {"key":"iso","name":"Isoeugenol","cas":["97-54-1"],"type":"RESTRICTION","categories":{"Cat 4":0.11}}
    ]''';
    final catalog = IfraCatalogData.parseFromStrings(stdJson, '[]');

    await tester.pumpWidget(
      _wrapApp(
        home: const FormulasListScreen(),
        db: db,
        ifraCatalog: catalog,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Safe EdP'), findsOneWidget);
    expect(find.text('Alert Concentrate'), findsOneWidget);

    await tester.tap(find.text('Concentrate').first);
    await tester.pump();
    expect(find.text('Alert Concentrate'), findsOneWidget);
    expect(find.text('Safe EdP'), findsNothing);
    expect(find.text('1/2'), findsOneWidget);
  });
}
