import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart' as db_pkg;
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/materials_catalog_service.dart';
import 'package:perfumery_lab/features/aging/data/aging_repository.dart';
import 'package:perfumery_lab/features/aging/presentation/aging_batch_detail_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/create_material_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/material_detail_sheet.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/create_or_edit_ready_oil_sheet.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _FixedPrefsNotifier extends AppPreferencesNotifier {
  final AppPreferences initial;
  _FixedPrefsNotifier(this.initial);

  @override
  AppPreferences build() => initial;
}

class _FakeAgingRepository implements AgingRepository {
  @override
  Stream<List<db_pkg.AgingBatche>> watchActiveBatches() =>
      Stream.value(const []);

  @override
  Stream<List<db_pkg.AgingEvaluation>> watchEvaluationsForBatch(
          String batchId) =>
      Stream.value(const []);

  @override
  Future<void> completeAgingBatch(String id) async {}

  @override
  Future<int> deleteAgingBatch(String id) async => 0;

  @override
  Future<void> logEvaluation(db_pkg.AgingEvaluationsCompanion eval) async {}

  @override
  Future<void> updateAgingBatch(db_pkg.AgingBatchesCompanion batch) async {}
}

void main() {
  const egpPrefs = AppPreferences(
    pricingDefaults: PricingDefaults(currencyCode: 'EGP'),
  );
  final emptyIfra = IfraCatalogData.parseFromStrings('[]', '[]');
  final emptyMatCat = MaterialsCatalogData.parseFromString('[]');

  testWidgets('MaterialDetailSheet displays active currency EGP (E£)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final material = db_pkg.Material(
      id: 'm1',
      name: 'Bergamot Calabrian',
      pyramidNote: 'top',
      categoriesJson: '["Natural"]',
      odorProfilesJson: '[]',
      dilutionPercent: 100.0,
      intensity: 3,
      hazardPictogramsJson: '[]',
      stockGrams: 100.0,
      costPerGram: 1.50,
      createdAt: DateTime(2026, 11, 29),
      updatedAt: DateTime(2026, 11, 29),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(() => _FixedPrefsNotifier(egpPrefs)),
          ifraCatalogProvider.overrideWith((ref) async => emptyIfra),
        ],
        child: CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MaterialDetailSheet(material: material),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cost per Gram (E£)'), findsOneWidget);
    expect(find.text('\u200EE£1.50 / g'), findsOneWidget);
    expect(find.text('\u200EE£150.00'), findsOneWidget);
  });

  testWidgets('CreateMaterialSheet displays active currency EGP (E£) label',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(() => _FixedPrefsNotifier(egpPrefs)),
          ifraCatalogProvider.overrideWith((ref) async => emptyIfra),
          materialsCatalogProvider.overrideWith((ref) async => emptyMatCat),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreateMaterialSheet(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cost per Gram (E£)'), findsOneWidget);
  });

  testWidgets(
      'CreateOrEditReadyOilSheet displays active currency EGP (E£) label',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appPreferencesProvider.overrideWith(() => _FixedPrefsNotifier(egpPrefs)),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreateOrEditReadyOilSheet(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cost / Gram (E£)'), findsOneWidget);
  });

  testWidgets(
      'AgingBatchDetailSheet renders Production Cost with snapshot currency and unpriced warning badge',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final batchWithCost = db_pkg.AgingBatche(
      id: 'b_cost',
      batchNumber: 'MAC-2026-01',
      name: 'Amber Reserve',
      sourceType: 'formula',
      sourceId: 'f1',
      stage: 'maceration',
      totalWeightGrams: 100.0,
      concentrationPercent: 20.0,
      waterPercent: 0.0,
      startDate: DateTime(2026, 11, 20),
      targetAgingDays: 30,
      status: 'active',
      snapshotTotalCost: 50.0,
      snapshotCostPerGram: 0.50,
      snapshotCurrencyCode: 'EGP',
      snapshotUnpricedCount: 2,
      createdAt: DateTime(2026, 11, 20),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          agingRepositoryProvider.overrideWithValue(_FakeAgingRepository()),
          appPreferencesProvider.overrideWith(
            () => _FixedPrefsNotifier(const AppPreferences()),
          ),
        ],
        child: CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AgingBatchDetailSheet(batch: batchWithCost),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Production Cost'), findsOneWidget);
    expect(find.text('\u200EE£50.00 (\u200EE£0.50 / g)'), findsOneWidget);
    expect(find.text('(+2 unpriced)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
      'AgingBatchDetailSheet hides Production Cost when snapshotTotalCost is null',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final batchWithoutCost = db_pkg.AgingBatche(
      id: 'b_nocost',
      batchNumber: 'MAC-2026-02',
      name: 'Unpriced Trial',
      sourceType: 'formula',
      sourceId: 'f2',
      stage: 'maceration',
      totalWeightGrams: 100.0,
      concentrationPercent: 20.0,
      waterPercent: 0.0,
      startDate: DateTime(2026, 11, 20),
      targetAgingDays: 30,
      status: 'active',
      createdAt: DateTime(2026, 11, 20),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          agingRepositoryProvider.overrideWithValue(_FakeAgingRepository()),
          appPreferencesProvider.overrideWith(
            () => _FixedPrefsNotifier(const AppPreferences()),
          ),
        ],
        child: CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AgingBatchDetailSheet(batch: batchWithoutCost),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Production Cost'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  test('tabCosting localizations stay single-word across en, ar, fr, it',
      () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    final it = await AppLocalizations.delegate.load(const Locale('it'));

    expect(en.tabCosting, 'Costing');
    expect(ar.tabCosting, 'التكلفة');
    expect(fr.tabCosting, 'Coûts');
    expect(it.tabCosting, 'Costi');
  });
}
