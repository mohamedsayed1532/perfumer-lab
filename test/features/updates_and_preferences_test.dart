import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';
import 'package:perfumery_lab/main.dart';

void main() {
  test(
      'FormulasRepository streams react immediately to formula rename and ingredient additions',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final matRepo = MaterialsRepository(db);
    final formRepo = FormulasRepository(db);

    await matRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(
        id: 'm_top',
        name: 'Bergamot Oil',
        pyramidNote: const Value('top'),
      ),
    );
    await matRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(
        id: 'm_base',
        name: 'Ambroxan',
        pyramidNote: const Value('base'),
      ),
    );

    await formRepo.createFormula(
      FormulasCompanion.insert(id: 'f1', name: 'Initial Name'),
    );

    final detailEvents = <FormulaWithMaterials?>[];
    final listEvents = <List<FormulaWithMaterials>>[];
    final sub1 = formRepo.watchFormulaWithItems('f1').listen(detailEvents.add);
    final sub2 = formRepo.watchAllFormulasWithItems().listen(listEvents.add);
    addTearDown(() async {
      await sub1.cancel();
      await sub2.cancel();
    });

    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(detailEvents.last?.formula.name, 'Initial Name');
    expect(detailEvents.last?.items, isEmpty);

    // 1. Rename formula -> emits immediately
    await formRepo.updateFormula(
      const FormulasCompanion(
        id: Value('f1'),
        name: Value('Renamed Accord'),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(detailEvents.last?.formula.name, 'Renamed Accord');
    expect(listEvents.last.first.formula.name, 'Renamed Accord');

    // 2 & 3. Add Top + Base ingredients -> both detail and list streams emit live with updated PPT
    await formRepo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'i1',
        formulaId: 'f1',
        materialId: 'm_top',
        partsPerThousand: 300.0,
      ),
    );
    await formRepo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'i2',
        formulaId: 'f1',
        materialId: 'm_base',
        partsPerThousand: 700.0,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(detailEvents.last?.items.length, 2);
    expect(detailEvents.last?.totalPpt, closeTo(1000.0, 0.01));
    expect(listEvents.last.first.items.length, 2);
    expect(listEvents.last.first.totalPpt, closeTo(1000.0, 0.01));
  });

  testWidgets('App supports Light Theme and Arabic RTL localization live',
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
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Formulas Lab'), findsWidgets);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(PerfumeryLabApp)),
    );
    // State updates synchronously before async disk persistence (`_persist`).
    // Do not await `_persist` here because `path_provider` has no plugin
    // implementation in headless widget tests.
    container.read(appPreferencesProvider.notifier).setLocaleCode('ar');
    container
        .read(appPreferencesProvider.notifier)
        .setThemeMode(AppThemeMode.light);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('مختبر التركيبات'), findsWidgets);
    expect(find.text('المواد الخام'), findsWidgets);

    final dir = Directionality.of(
      tester.element(find.text('مختبر التركيبات').first),
    );
    expect(dir, TextDirection.rtl);

    final brightness = CupertinoTheme.brightnessOf(
      tester.element(find.text('مختبر التركيبات').first),
    );
    expect(brightness, Brightness.light);
  });

  test(
      'ReadyOilsRepository.startMacerationAndDeductStock inserts batch and deducts FO stock',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = ReadyOilsRepository(db);

    await repo.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(
        id: 'ro_1',
        name: 'Aventus FO',
        stockGrams: const Value(50.0),
      ),
    );

    await repo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'b_1',
        batchNumber: 'MAC-TEST-1',
        name: 'Aventus 20% EdP',
        sourceType: 'ready_oil',
        sourceId: 'ro_1',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        startDate: DateTime(2026, 11, 28),
      ),
      readyOilId: 'ro_1',
      oilGramsToDeduct: 20.0,
    );

    final oils = await repo.watchAllReadyOils().first;
    expect(oils.singleWhere((o) => o.id == 'ro_1').stockGrams, closeTo(30.0, 0.001));
  });
}
