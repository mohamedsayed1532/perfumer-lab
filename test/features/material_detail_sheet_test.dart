import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart' as db_pkg;
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/materials/presentation/material_detail_sheet.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _FixedPrefsNotifier extends AppPreferencesNotifier {
  @override
  AppPreferences build() => const AppPreferences();
}

class _FailingDeleteMaterialsRepository extends MaterialsRepository {
  _FailingDeleteMaterialsRepository(super.db);

  @override
  Future<int> deleteMaterial(String id) async {
    throw StateError('simulated delete failure');
  }
}

Widget _wrapWithHost({
  required db_pkg.Material material,
  required MaterialsRepository repo,
}) {
  final emptyIfra = IfraCatalogData.parseFromStrings('[]', '[]');
  return ProviderScope(
    overrides: [
      appPreferencesProvider.overrideWith(_FixedPrefsNotifier.new),
      ifraCatalogProvider.overrideWith((ref) async => emptyIfra),
      materialsRepositoryProvider.overrideWithValue(repo),
    ],
    child: CupertinoApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => CupertinoPageScaffold(
          child: Center(
            child: CupertinoButton(
              onPressed: () {
                showCupertinoModalPopup<void>(
                  context: context,
                  builder: (_) => MaterialDetailSheet(material: material),
                );
              },
              child: const Text('Open Sheet'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  final sampleMaterial = db_pkg.Material(
    id: 'mat-ui-1',
    name: 'Bergamot UI Test',
    pyramidNote: 'top',
    categoriesJson: '[]',
    odorProfilesJson: '[]',
    dilutionPercent: 100.0,
    intensity: 3,
    hazardPictogramsJson: '[]',
    stockGrams: 50.0,
    costPerGram: 0.5,
    createdAt: DateTime(2026, 12, 7),
    updatedAt: DateTime(2026, 12, 7),
  );

  testWidgets(
      'MaterialDetailSheet confirms delete with FK references and closes sheet',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = db_pkg.AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = MaterialsRepository(db);

    await db.into(db.materials).insert(
          db_pkg.MaterialsCompanion.insert(
            id: sampleMaterial.id,
            name: sampleMaterial.name,
            stockGrams: const Value(50.0),
          ),
        );
    await db.into(db.formulas).insert(
          db_pkg.FormulasCompanion.insert(
            id: 'form-ui-1',
            name: 'Citrus UI Formula',
          ),
        );
    await db.into(db.formulaItems).insert(
          db_pkg.FormulaItemsCompanion.insert(
            id: 'fi-ui-1',
            formulaId: 'form-ui-1',
            materialId: sampleMaterial.id,
            partsPerThousand: 100.0,
          ),
        );
    await db.into(db.inventoryLogs).insert(
          db_pkg.InventoryLogsCompanion.insert(
            id: 'log-ui-1',
            materialId: sampleMaterial.id,
            deltaGrams: -5.0,
            remainingStockGrams: 45.0,
            reason: 'compounding',
          ),
        );

    await tester.pumpWidget(_wrapWithHost(material: sampleMaterial, repo: repo));
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Delete Material'), 200.0);
    await tester.tap(find.text('Delete Material'));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    await tester.tap(find.text('Delete'));
    for (var i = 0;
        i < 20 && find.byType(MaterialDetailSheet).evaluate().isNotEmpty;
        i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }

    expect(find.byType(CupertinoAlertDialog), findsNothing);
    expect(await repo.getMaterialById(sampleMaterial.id), isNull);
    expect(find.byType(MaterialDetailSheet), findsNothing);
    expect(
      await (db.select(db.formulaItems)
            ..where((t) => t.materialId.equals(sampleMaterial.id)))
          .get(),
      isEmpty,
    );
    expect(
      await (db.select(db.inventoryLogs)
            ..where((t) => t.materialId.equals(sampleMaterial.id)))
          .get(),
      isEmpty,
    );
  });

  testWidgets(
      'MaterialDetailSheet shows error dialog and stays open when deleteMaterial fails',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final db = db_pkg.AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final failingRepo = _FailingDeleteMaterialsRepository(db);

    await tester.pumpWidget(
      _wrapWithHost(material: sampleMaterial, repo: failingRepo),
    );
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Delete Material'), 200.0);
    await tester.tap(find.text('Delete Material'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialDetailSheet), findsOneWidget);
    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(find.textContaining('simulated delete failure'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoAlertDialog), findsNothing);
    expect(find.byType(MaterialDetailSheet), findsOneWidget);
  });
}
