import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart' as db_pkg;
import 'package:perfumery_lab/core/presentation/app_tab_scaffold.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/features/costing/presentation/bottle_pricing_detail_sheet.dart';
import 'package:perfumery_lab/features/costing/presentation/costing_dashboard_screen.dart';
import 'package:perfumery_lab/features/costing/presentation/pricing_settings_sheet.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _TestPrefsNotifier extends AppPreferencesNotifier {
  final AppPreferences initial;
  _TestPrefsNotifier(this.initial);

  @override
  AppPreferences build() => initial;
}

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
  required List<dynamic> overrides,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: CupertinoApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _CupertinoUiTestDelegate(),
      ],
      home: home,
    ),
  );
}

Future<db_pkg.AppDatabase> _seedDatabase(WidgetTester tester) async {
  final db = db_pkg.AppDatabase(NativeDatabase.memory());

  final matRepo = MaterialsRepository(db);
  final formRepo = FormulasRepository(db);
  final oilRepo = ReadyOilsRepository(db);

  // Material 1: 100g @ $2.00/g = $200.00, density 0.90
  await matRepo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm1',
      name: 'Bergamot Oil',
      stockGrams: const Value(100.0),
      costPerGram: const Value(2.0),
      density: const Value(0.90),
    ),
  );
  // Material 2: 50g @ $4.00/g = $200.00, density 1.00
  await matRepo.createOrUpdateMaterial(
    db_pkg.MaterialsCompanion.insert(
      id: 'm2',
      name: 'Iso E Super',
      stockGrams: const Value(50.0),
      costPerGram: const Value(4.0),
      density: const Value(1.00),
    ),
  );

  // Formula: 500 ppt m1 ($2.00) + 500 ppt m2 ($4.00) -> $3.00/g, autoOilDensity = 0.95
  await formRepo.createFormula(
    db_pkg.FormulasCompanion.insert(
      id: 'f1',
      name: 'Amber Mist',
      targetConcentrationPercent: const Value(20.0),
    ),
  );
  await formRepo.addOrUpdateItem(
    db_pkg.FormulaItemsCompanion.insert(
      id: 'fi1',
      formulaId: 'f1',
      materialId: 'm1',
      partsPerThousand: 500.0,
    ),
  );
  await formRepo.addOrUpdateItem(
    db_pkg.FormulaItemsCompanion.insert(
      id: 'fi2',
      formulaId: 'f1',
      materialId: 'm2',
      partsPerThousand: 500.0,
    ),
  );

  // Ready Oil: 50g @ $3.00/g = $150.00
  // Combined Inventory Valuation = $200 + $200 + $150 = $550.00 ($400 materials + $150 ready oils)
  await oilRepo.createOrUpdateReadyOil(
    db_pkg.ReadyOilsCompanion.insert(
      id: 'ro1',
      name: 'Velvet Oud FO',
      supplier: const Value('Givaudan'),
      stockGrams: const Value(50.0),
      costPerGram: const Value(3.0),
      recommendedDosagePercent: const Value(20.0),
    ),
  );

  return db;
}

Future<void> _closeDb(WidgetTester tester, db_pkg.AppDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  var closed = false;
  db.close().whenComplete(() => closed = true);
  for (var i = 0; i < 20 && !closed; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(closed, isTrue);
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets(
      'CostingDashboardScreen shows inventory valuation, switches Formulas/Ready Oils, and opens BottlePricingDetailSheet',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedDatabase(tester);

    await tester.pumpWidget(
      _wrapApp(
        home: const CostingDashboardScreen(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(const AppPreferences()),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Inventory Valuation totals: Materials $400.00, Ready Oils $150.00, Total $550.00
    expect(find.text('Lab Inventory Valuation'), findsOneWidget);
    expect(find.text('\u200E\$400.00'), findsOneWidget);
    expect(find.text('\u200E\$150.00'), findsOneWidget);
    expect(find.text('\u200E\$550.00'), findsOneWidget);

    // Formulas segment active initially -> shows Amber Mist
    expect(find.text('Amber Mist'), findsOneWidget);
    expect(find.text('Velvet Oud FO'), findsNothing);

    // Switch to Ready Oils -> shows Velvet Oud FO
    await tester.tap(find.text('Ready Oils'));
    await tester.pumpAndSettle();
    expect(find.text('Velvet Oud FO'), findsOneWidget);
    expect(find.text('Amber Mist'), findsNothing);

    // Switch back to Formulas and tap Amber Mist -> opens BottlePricingDetailSheet
    await tester.tap(find.text('Formulas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Amber Mist'));
    await tester.pumpAndSettle();

    expect(find.byType(BottlePricingDetailSheet), findsOneWidget);
    expect(find.text('\u200E\$3.00'), findsWidgets);

    await _closeDb(tester, db);
  });

  testWidgets(
      'BottlePricingDetailSheet toggles Multiplier/Margin, updates prices live, edits/resets oil density & packaging, saves overrides and snapshot delta',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedDatabase(tester);
    final formulaRow = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f1')))
        .getSingle();
    final itemRows = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('f1')))
        .get();
    final matRows = await db.select(db.materials).get();
    final matsById = {for (final m in matRows) m.id: m};
    final amber = FormulaWithMaterials(
      formula: formulaRow,
      items: itemRows
          .map(
            (i) => FormulaItemWithMaterial(
              item: i,
              material: matsById[i.materialId]!,
            ),
          )
          .toList(),
    );

    const pricing = PricingService();
    const defaults = PricingDefaults();

    // Baseline 50 ml with $3/g, 20% conc, 0.95 oil density, 0.81 alc density, 0 alcohol cost, 0 pkg, x2.5
    final baseline50 = pricing.calculateStandardBottles(
      concentrateCostPerGram: 3.0,
      defaultConcentrationPercent: 20.0,
      defaults: defaults,
      autoOilDensity: 0.95,
    )[2]; // index 2 = 50 ml

    await tester.pumpWidget(
      _wrapApp(
        home: BottlePricingDetailSheet(formulaWithMaterials: amber),
        overrides: [
          databaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(const AppPreferences()),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Scroll 50 ml bottle into view and verify baseline selling price
    final listScrollable = find.byType(Scrollable).first;
    final bottle50Finder = find.text('50 ml');
    await tester.scrollUntilVisible(
      bottle50Finder,
      200,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();
    expect(
      find.text(pricing.formatMoney(baseline50.sellingPrice, 'USD')),
      findsWidgets,
    );

    // Toggle to Margin % (default 60% -> identical to x2.5, then tap 70% chip)
    final marginToggle = find.text('Margin %');
    await tester.scrollUntilVisible(
      marginToggle,
      -200,
      scrollable: listScrollable,
    );
    await tester.tap(marginToggle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('70%'));
    await tester.pumpAndSettle();

    final margin70Bottle50 = pricing.calculateStandardBottles(
      concentrateCostPerGram: 3.0,
      defaultConcentrationPercent: 20.0,
      defaults: defaults,
      autoOilDensity: 0.95,
      overrides: const PricingOverrides(
        pricingMode: PricingMode.marginPercent,
        marginPercent: 70.0,
      ),
    )[2];
    await tester.scrollUntilVisible(
      bottle50Finder,
      200,
      scrollable: listScrollable,
    );
    await tester.pumpAndSettle();
    expect(
      find.text(pricing.formatMoney(margin70Bottle50.sellingPrice, 'USD')),
      findsWidgets,
    );

    // Edit Oil Density to 0.85, then reset to Auto (0.95)
    final oilDensityField = find.byKey(const ValueKey('oil_density_field'));
    await tester.scrollUntilVisible(
      oilDensityField,
      -200,
      scrollable: listScrollable,
    );
    await tester.enterText(oilDensityField, '0.85');
    await tester.pumpAndSettle();
    expect(find.text('0.85'), findsWidgets);

    final resetAutoBtn = find.byKey(const ValueKey('reset_auto_oil_density'));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('concentration_percent_field')),
      -200,
      scrollable: listScrollable,
    );
    await tester.drag(listScrollable, const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.tap(resetAutoBtn);
    await tester.pumpAndSettle();
    expect(find.text('0.95'), findsWidgets);

    // Edit 50 ml packaging cost to 5.00
    final pkg50Field = find.byKey(const ValueKey('packaging_50_field'));
    await tester.scrollUntilVisible(
      pkg50Field,
      200,
      scrollable: listScrollable,
    );
    await tester.enterText(pkg50Field, '5.0');
    await tester.pumpAndSettle();

    final withPkg50 = pricing.calculateStandardBottles(
      concentrateCostPerGram: 3.0,
      defaultConcentrationPercent: 20.0,
      defaults: defaults,
      autoOilDensity: 0.95,
      overrides: const PricingOverrides(
        pricingMode: PricingMode.marginPercent,
        marginPercent: 70.0,
        bottlePackagingCosts: {50: 5.0},
      ),
    )[2];
    expect(
      find.text(pricing.formatMoney(withPkg50.sellingPrice, 'USD')),
      findsWidgets,
    );

    // Save Price Snapshot (Formulas only)
    final snapshotBtn = find.text('Save Price Snapshot');
    await tester.scrollUntilVisible(
      snapshotBtn,
      200,
      scrollable: listScrollable,
    );
    await tester.tap(snapshotBtn);
    await tester.pumpAndSettle();

    // Verify snapshot saved in DB and delta badge displayed
    final updatedAfterSnap = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f1')))
        .getSingle();
    expect(updatedAfterSnap.snapshotCostPerGram, closeTo(3.0, 0.001));
    final savedDeltaFinder = find.textContaining('Saved: \u200E\$3.00');
    await tester.scrollUntilVisible(
      savedDeltaFinder,
      -200,
      scrollable: listScrollable,
    );
    expect(savedDeltaFinder, findsOneWidget);

    // Re-enter oil density 0.88 and Save Custom Pricing
    await tester.scrollUntilVisible(
      oilDensityField,
      200,
      scrollable: listScrollable,
    );
    await tester.enterText(oilDensityField, '0.88');
    await tester.pumpAndSettle();

    final saveOverridesBtn = find.text('Save Custom Pricing');
    await tester.scrollUntilVisible(
      saveOverridesBtn,
      200,
      scrollable: listScrollable,
    );
    await tester.tap(saveOverridesBtn);
    await tester.pumpAndSettle();

    final updatedAfterSave = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f1')))
        .getSingle();
    final parsed = PricingOverrides.tryParse(
      updatedAfterSave.pricingOverridesJson,
    );
    expect(parsed, isNotNull);
    expect(parsed!.pricingMode, PricingMode.marginPercent);
    expect(parsed.marginPercent, closeTo(70.0, 0.01));
    expect(parsed.customOilDensity, closeTo(0.88, 0.001));
    expect(parsed.bottlePackagingCosts?[50], closeTo(5.0, 0.01));

    await _closeDb(tester, db);
  });

  testWidgets(
      'PricingSettingsSheet updates currency (EGP), alcohol cost/L, and default multiplier',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(const AppPreferences()),
          ),
        ],
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            return const CupertinoApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: [
                ...AppLocalizations.localizationsDelegates,
                _CupertinoUiTestDelegate(),
              ],
              home: PricingSettingsSheet(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Select EGP currency (verify >= 44px tap target height)
    final egpButton = find.byKey(const ValueKey('currency_EGP'));
    expect(tester.getSize(egpButton).height, greaterThanOrEqualTo(44.0));
    await tester.tap(find.text('EGP'));
    await tester.pumpAndSettle();

    // Enter alcohol cost/L = 250
    await tester.enterText(
      find.byKey(const ValueKey('alcohol_cost_per_liter_field')),
      '250',
    );
    // Enter default multiplier = 3.2
    final multField = find.byKey(const ValueKey('default_multiplier_field'));
    await tester.ensureVisible(multField);
    await tester.enterText(multField, '3.2');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = container.read(appPreferencesProvider).pricingDefaults;
    expect(saved.currencyCode, 'EGP');
    expect(saved.alcoholCostPerLiter, closeTo(250.0, 0.01));
    expect(saved.defaultMultiplier, closeTo(3.2, 0.01));
  });

  for (final locale in [const Locale('en'), const Locale('ar')]) {
    testWidgets(
        'AppTabScaffold renders all 6 tabs at 390x844 in ${locale.languageCode} with zero overflow errors',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = db_pkg.AppDatabase(NativeDatabase.memory());

      final emptyIfra = IfraCatalogData.parseFromStrings('[]', '[]');

      await tester.pumpWidget(
        _wrapApp(
          locale: locale,
          home: const AppTabScaffold(),
          overrides: [
            databaseProvider.overrideWithValue(db),
            appPreferencesProvider.overrideWith(
              () => _TestPrefsNotifier(
                AppPreferences(localeCode: locale.languageCode),
              ),
            ),
            ifraCatalogProvider.overrideWith((ref) async => emptyIfra),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('tab_Formulas')), findsOneWidget);
      expect(find.byKey(const ValueKey('tab_Materials')), findsOneWidget);
      expect(find.byKey(const ValueKey('tab_Ready Oils')), findsOneWidget);
      expect(find.byKey(const ValueKey('tab_More')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tab_More')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const ValueKey('more_Costing')), findsOneWidget);
      expect(find.byKey(const ValueKey('more_Aging')), findsOneWidget);
      expect(find.byKey(const ValueKey('more_Utilities')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('more_Costing')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
      expect(find.byType(CostingDashboardScreen), findsOneWidget);

      await _closeDb(tester, db);
    });
  }

  testWidgets(
      'BottlePricingDetailSheet localizes bottle weights (including water > 0) in Arabic, isolates + delta inside LRM, and meets 44px touch targets',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedDatabase(tester);
    await FormulasRepository(db).saveFormulaCostSnapshot('f1', 2.0);

    final formulaRow = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f1')))
        .getSingle();
    final itemRows = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('f1')))
        .get();
    final matRows = await db.select(db.materials).get();
    final matsById = {for (final m in matRows) m.id: m};
    final amber = FormulaWithMaterials(
      formula: formulaRow,
      items: itemRows
          .map(
            (i) => FormulaItemWithMaterial(
              item: i,
              material: matsById[i.materialId]!,
            ),
          )
          .toList(),
    );

    await tester.pumpWidget(
      _wrapApp(
        locale: const Locale('ar'),
        home: BottlePricingDetailSheet(formulaWithMaterials: amber),
        overrides: [
          databaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(const AppPreferences(localeCode: 'ar')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Positive snapshot delta has '+' inside '\u200E' isolate (not '+\u200E')
    expect(find.textContaining('(\u200E+\$1.00)'), findsOneWidget);

    // 44px minimum touch targets on Auto reset button and quick chips
    expect(
      tester.getSize(find.byKey(const ValueKey('reset_auto_oil_density'))).height,
      greaterThanOrEqualTo(44.0),
    );
    expect(
      tester.getSize(find.widgetWithText(CupertinoButton, '×2.5')).height,
      greaterThanOrEqualTo(44.0),
    );

    // Arabic bottle weight breakdown without water
    final listScrollable = find.byType(Scrollable).first;
    final firstOilWeight = find.textContaining('جم زيت').first;
    await tester.scrollUntilVisible(
      firstOilWeight,
      200,
      scrollable: listScrollable,
    );
    expect(find.textContaining('جم زيت'), findsWidgets);
    expect(find.textContaining('g oil'), findsNothing);
    expect(find.textContaining('جم ماء'), findsNothing);

    // Enter Water % = 5.0 -> water weight appears in Arabic breakdown
    final waterField = find.byKey(const ValueKey('water_percent_field'));
    await tester.scrollUntilVisible(
      waterField,
      -200,
      scrollable: listScrollable,
    );
    await tester.enterText(waterField, '5.0');
    await tester.pumpAndSettle();

    final waterWeight = find.textContaining('جم ماء').first;
    await tester.scrollUntilVisible(
      waterWeight,
      200,
      scrollable: listScrollable,
    );
    expect(find.textContaining('جم ماء'), findsWidgets);

    await _closeDb(tester, db);
  });

  testWidgets(
      'PricingSettingsSheet preserves 4-decimal solventCostPerGram and 3-decimal densities across reopen and re-save',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const initialDefaults = PricingDefaults(
      solventCostPerGram: 0.004,
      defaultAlcoholDensity: 0.806,
      defaultOilDensityFallback: 0.965,
    );

    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(
              const AppPreferences(pricingDefaults: initialDefaults),
            ),
          ),
        ],
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            return const CupertinoApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: [
                ...AppLocalizations.localizationsDelegates,
                _CupertinoUiTestDelegate(),
              ],
              home: PricingSettingsSheet(key: ValueKey('sheet_1')),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final solventField =
        tester.widget<CupertinoTextField>(
          find.byKey(const ValueKey('solvent_cost_per_gram_field')),
        );
    final alcField = tester.widget<CupertinoTextField>(
      find.byKey(const ValueKey('alcohol_density_field')),
    );
    final oilField = tester.widget<CupertinoTextField>(
      find.byKey(const ValueKey('oil_density_fallback_field')),
    );
    expect(solventField.controller!.text, '0.004');
    expect(alcField.controller!.text, '0.806');
    expect(oilField.controller!.text, '0.965');

    // Change only currency, then Save
    await tester.tap(find.byKey(const ValueKey('currency_EGP')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved1 = container.read(appPreferencesProvider).pricingDefaults;
    expect(saved1.currencyCode, 'EGP');
    expect(saved1.solventCostPerGram, closeTo(0.004, 1e-6));
    expect(saved1.defaultAlcoholDensity, closeTo(0.806, 1e-6));
    expect(saved1.defaultOilDensityFallback, closeTo(0.965, 1e-6));

    // Reopen with saved defaults, change only multiplier, then re-Save
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(AppPreferences(pricingDefaults: saved1)),
          ),
        ],
        child: Builder(
          builder: (context) {
            container = ProviderScope.containerOf(context);
            return const CupertinoApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: [
                ...AppLocalizations.localizationsDelegates,
                _CupertinoUiTestDelegate(),
              ],
              home: PricingSettingsSheet(key: ValueKey('sheet_2')),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final multField = find.byKey(const ValueKey('default_multiplier_field'));
    await tester.ensureVisible(multField);
    await tester.enterText(multField, '3.0');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved2 = container.read(appPreferencesProvider).pricingDefaults;
    expect(saved2.defaultMultiplier, closeTo(3.0, 0.01));
    expect(saved2.solventCostPerGram, closeTo(0.004, 1e-6));
    expect(saved2.defaultAlcoholDensity, closeTo(0.806, 1e-6));
    expect(saved2.defaultOilDensityFallback, closeTo(0.965, 1e-6));
  });

  testWidgets(
      'BottlePricingDetailSheet does not falsely lock customOilDensity when autoOilDensity has >3 decimals',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = await _seedDatabase(tester);
    final formRepo = FormulasRepository(db);

    // 332.9 ppt @ 0.90 + 667.1 ppt @ 1.00 => autoOilDensity = 0.96671 -> '0.967'
    await formRepo.createFormula(
      db_pkg.FormulasCompanion.insert(
        id: 'f_prec',
        name: 'Precision Mist',
        targetConcentrationPercent: const Value(20.0),
      ),
    );
    await formRepo.addOrUpdateItem(
      db_pkg.FormulaItemsCompanion.insert(
        id: 'fi_prec_1',
        formulaId: 'f_prec',
        materialId: 'm1',
        partsPerThousand: 332.9,
      ),
    );
    await formRepo.addOrUpdateItem(
      db_pkg.FormulaItemsCompanion.insert(
        id: 'fi_prec_2',
        formulaId: 'f_prec',
        materialId: 'm2',
        partsPerThousand: 667.1,
      ),
    );

    final formulaRow = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f_prec')))
        .getSingle();
    final itemRows = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('f_prec')))
        .get();
    final matRows = await db.select(db.materials).get();
    final matsById = {for (final m in matRows) m.id: m};
    final precisionFormula = FormulaWithMaterials(
      formula: formulaRow,
      items: itemRows
          .map(
            (i) => FormulaItemWithMaterial(
              item: i,
              material: matsById[i.materialId]!,
            ),
          )
          .toList(),
    );

    await tester.pumpWidget(
      _wrapApp(
        home: BottlePricingDetailSheet(formulaWithMaterials: precisionFormula),
        overrides: [
          databaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWith(
            () => _TestPrefsNotifier(const AppPreferences()),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final oilDensityField = find.byKey(const ValueKey('oil_density_field'));
    expect(
      tester.widget<CupertinoTextField>(oilDensityField).controller!.text,
      '0.967',
    );

    // Edit oil density, then tap Auto to reset back to '0.967'
    await tester.enterText(oilDensityField, '0.85');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reset_auto_oil_density')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CupertinoTextField>(oilDensityField).controller!.text,
      '0.967',
    );

    // Change only 50 ml packaging and tap Save Custom Pricing
    final listScrollable = find.byType(Scrollable).first;
    final pkg50Field = find.byKey(const ValueKey('packaging_50_field'));
    await tester.scrollUntilVisible(
      pkg50Field,
      200,
      scrollable: listScrollable,
    );
    await tester.enterText(pkg50Field, '5.0');
    await tester.pumpAndSettle();

    final saveOverridesBtn = find.text('Save Custom Pricing');
    await tester.scrollUntilVisible(
      saveOverridesBtn,
      200,
      scrollable: listScrollable,
    );
    await tester.tap(saveOverridesBtn);
    await tester.pumpAndSettle();

    final updated = await (db.select(db.formulas)
          ..where((t) => t.id.equals('f_prec')))
        .getSingle();
    final parsed = PricingOverrides.tryParse(updated.pricingOverridesJson);
    expect(parsed, isNotNull);
    expect(parsed!.bottlePackagingCosts?[50], closeTo(5.0, 0.01));
    expect(parsed.customOilDensity, isNull);

    await _closeDb(tester, db);
  });
}
