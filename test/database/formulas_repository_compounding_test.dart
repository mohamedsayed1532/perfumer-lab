import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';

void main() {
  late AppDatabase db;
  late FormulasRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = FormulasRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('duplicateFormulaAsMod duplicates formula header and all items', () async {
    const originalFormulaId = 'formula-orig';
    const mat1Id = 'mat-1';
    const mat2Id = 'mat-2';

    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: mat1Id,
            name: 'Hedione',
            stockGrams: const Value(100.0),
          ),
        );
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: mat2Id,
            name: 'Ambroxan',
            stockGrams: const Value(50.0),
          ),
        );

    await repo.createFormula(
      FormulasCompanion.insert(
        id: originalFormulaId,
        name: 'Ocean Accord',
        version: const Value('1.0'),
        targetConcentrationPercent: const Value(20.0),
      ),
    );

    await repo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'item-1',
        formulaId: originalFormulaId,
        materialId: mat1Id,
        partsPerThousand: 800.0,
      ),
    );

    await repo.addOrUpdateItem(
      FormulaItemsCompanion.insert(
        id: 'item-2',
        formulaId: originalFormulaId,
        materialId: mat2Id,
        partsPerThousand: 200.0,
      ),
    );

    final newFormulaId = await repo.duplicateFormulaAsMod(
      sourceFormulaId: originalFormulaId,
      newName: 'Ocean Accord Mod 2',
      newVersion: '2.0',
    );

    expect(newFormulaId.isNotEmpty, isTrue);
    expect(newFormulaId, isNot(equals(originalFormulaId)));

    final newFormula = await (db.select(db.formulas)
          ..where((t) => t.id.equals(newFormulaId)))
        .getSingle();
    expect(newFormula.name, 'Ocean Accord Mod 2');
    expect(newFormula.version, '2.0');

    final newItems = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals(newFormulaId)))
        .get();
    expect(newItems.length, 2);
    expect(newItems.map((i) => i.materialId).toSet(), containsAll([mat1Id, mat2Id]));
  });

  test('compoundBatchAndDeductStock atomically deducts stock and writes inventory logs',
      () async {
    const matId = 'mat-iso-e';
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: matId,
            name: 'Iso E Super',
            stockGrams: const Value(100.0),
          ),
        );

    const formulaId = 'formula-woody';
    await repo.createFormula(
      FormulasCompanion.insert(
        id: formulaId,
        name: 'Woody Base',
      ),
    );

    final result = await repo.compoundBatchAndDeductStock(
      formulaId: formulaId,
      formulaName: 'Woody Base',
      batchNumber: 'MAT-2026-TEST',
      targetBatchGrams: 50.0,
      weighedGramsByMaterialId: {
        matId: 25.5,
      },
    );

    expect(result.batchNumber, 'MAT-2026-TEST');
    expect(result.totalWeighedGrams, 25.5);
    expect(result.itemResults.length, 1);
    expect(result.itemResults.first.previousStockGrams, 100.0);
    expect(result.itemResults.first.remainingStockGrams, closeTo(74.5, 0.001));

    // Check material stock updated in database
    final material = await (db.select(db.materials)..where((t) => t.id.equals(matId)))
        .getSingle();
    expect(material.stockGrams, closeTo(74.5, 0.001));

    // Check aging batch created
    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(result.batchId)))
        .getSingle();
    expect(batch.batchNumber, 'MAT-2026-TEST');
    expect(batch.stage, 'maturation');

    // Check inventory logs written
    final logs = await (db.select(db.inventoryLogs)
          ..where((t) => t.referenceBatchId.equals(result.batchId)))
        .get();
    expect(logs.length, 1);
    expect(logs.first.materialId, matId);
    expect(logs.first.deltaGrams, -25.5);
    expect(logs.first.remainingStockGrams, closeTo(74.5, 0.001));
    expect(logs.first.reason, 'compounding');
  });

  test(
      'updateFormulaPricingOverrides and saveFormulaCostSnapshot persist and duplicateFormulaAsMod copies overrides but clears snapshot',
      () async {
    const sourceId = 'formula-overrides-src';
    await repo.createFormula(
      FormulasCompanion.insert(
        id: sourceId,
        name: 'Amber Accord',
      ),
    );

    final overridesJson = const PricingOverrides(
      multiplier: 3.2,
      customAlcoholCostPerLiter: 25.0,
    ).toJsonString();

    await repo.updateFormulaPricingOverrides(sourceId, overridesJson);
    await repo.saveFormulaCostSnapshot(sourceId, 1.45);

    final updated = await (db.select(db.formulas)
          ..where((t) => t.id.equals(sourceId)))
        .getSingle();
    expect(updated.pricingOverridesJson, overridesJson);
    expect(updated.snapshotCostPerGram, closeTo(1.45, 0.0001));
    expect(updated.snapshotSavedAt, isNotNull);

    final modId = await repo.duplicateFormulaAsMod(
      sourceFormulaId: sourceId,
      newName: 'Amber Accord Mod 2',
      newVersion: '2.0',
    );
    final modFormula = await (db.select(db.formulas)
          ..where((t) => t.id.equals(modId)))
        .getSingle();
    expect(modFormula.pricingOverridesJson, overridesJson);
    expect(modFormula.snapshotCostPerGram, isNull);
    expect(modFormula.snapshotSavedAt, isNull);

    await repo.updateFormulaPricingOverrides(sourceId, null);
    final cleared = await (db.select(db.formulas)
          ..where((t) => t.id.equals(sourceId)))
        .getSingle();
    expect(cleared.pricingOverridesJson, isNull);
  });

  test(
      'compoundBatchAndDeductStock writes cost snapshot for priced/partially priced batches and nulls snapshot when totalCost is 0',
      () async {
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-priced',
            name: 'Oud Assafi',
            stockGrams: const Value(50.0),
            costPerGram: const Value(2.0),
          ),
        );
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-unpriced',
            name: 'Unpriced Musk',
            stockGrams: const Value(50.0),
            costPerGram: const Value(0.0),
          ),
        );

    const formulaId = 'formula-cost-test';
    await repo.createFormula(
      FormulasCompanion.insert(
        id: formulaId,
        name: 'Oud Musk',
      ),
    );

    final pricedResult = await repo.compoundBatchAndDeductStock(
      formulaId: formulaId,
      formulaName: 'Oud Musk',
      batchNumber: 'MAT-2026-COST',
      targetBatchGrams: 50.0,
      weighedGramsByMaterialId: {
        'mat-priced': 20.0,
        'mat-unpriced': 5.0,
      },
      currencyCode: 'EUR',
    );

    final pricedBatch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(pricedResult.batchId)))
        .getSingle();
    expect(pricedBatch.snapshotTotalCost, closeTo(40.0, 0.0001));
    expect(pricedBatch.snapshotCostPerGram, closeTo(1.6, 0.0001));
    expect(pricedBatch.snapshotCurrencyCode, 'EUR');
    expect(pricedBatch.snapshotUnpricedCount, 1);

    final zeroResult = await repo.compoundBatchAndDeductStock(
      formulaId: formulaId,
      formulaName: 'Oud Musk',
      batchNumber: 'MAT-2026-ZERO',
      targetBatchGrams: 25.0,
      weighedGramsByMaterialId: {
        'mat-unpriced': 10.0,
      },
      currencyCode: 'EUR',
    );

    final zeroBatch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(zeroResult.batchId)))
        .getSingle();
    expect(zeroBatch.snapshotTotalCost, isNull);
    expect(zeroBatch.snapshotCostPerGram, isNull);
    expect(zeroBatch.snapshotCurrencyCode, isNull);
    expect(zeroBatch.snapshotUnpricedCount, isNull);
  });

  test(
      'ReadyOilsRepository persists overrides and computes maceration cost snapshots accurately',
      () async {
    final readyRepo = ReadyOilsRepository(db);
    await readyRepo.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(
        id: 'ro-priced',
        name: 'Aventus FO',
        stockGrams: const Value(100.0),
        costPerGram: const Value(0.50),
      ),
    );
    await readyRepo.createOrUpdateReadyOil(
      ReadyOilsCompanion.insert(
        id: 'ro-unpriced',
        name: 'Mystery FO',
        stockGrams: const Value(100.0),
        costPerGram: const Value(0.0),
      ),
    );

    final oilOverrides = const PricingOverrides(
      customAlcoholCostPerLiter: 40.5,
      customAlcoholDensity: 0.81,
    ).toJsonString();
    await readyRepo.updateReadyOilPricingOverrides('ro-priced', oilOverrides);

    final updatedOil = await (db.select(db.readyOils)
          ..where((t) => t.id.equals('ro-priced')))
        .getSingle();
    expect(updatedOil.pricingOverridesJson, oilOverrides);

    // 100g batch: 20% oil (20g @ 0.50 = 10.0), 3% water (3g), 77g alcohol
    // alcoholCostPerGram = 40.5 / (1000 * 0.81) = 0.05 -> 77 * 0.05 = 3.85
    // total = 13.85, perGram = 0.1385, unpricedCount = 0
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-priced-override',
        batchNumber: 'MAC-1',
        name: 'Aventus 20%',
        sourceType: 'ready_oil',
        sourceId: 'ro-priced',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        waterPercent: const Value(3.0),
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: 'ro-priced',
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 10.0, // overridden by ro-priced's customAlcoholCostPerLiter
      alcoholDensity: 0.85, // overridden by ro-priced's customAlcoholDensity
      currencyCode: 'SAR',
    );

    final mac1 = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-priced-override')))
        .getSingle();
    expect(mac1.snapshotTotalCost, closeTo(13.85, 0.0001));
    expect(mac1.snapshotCostPerGram, closeTo(0.1385, 0.0001));
    expect(mac1.snapshotCurrencyCode, 'SAR');
    expect(mac1.snapshotUnpricedCount, 0);

    // Priced oil + 0.0 alcohol cost: should NOT count 0 alcohol in snapshotUnpricedCount
    await readyRepo.updateReadyOilPricingOverrides('ro-priced', null);
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-zero-alc',
        batchNumber: 'MAC-2',
        name: 'Aventus Zero Alc',
        sourceType: 'ready_oil',
        sourceId: 'ro-priced',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        waterPercent: const Value(0.0),
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: 'ro-priced',
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 0.0,
      currencyCode: 'USD',
    );

    final mac2 = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-zero-alc')))
        .getSingle();
    expect(mac2.snapshotTotalCost, closeTo(10.0, 0.0001));
    expect(mac2.snapshotCostPerGram, closeTo(0.10, 0.0001));
    expect(mac2.snapshotCurrencyCode, 'USD');
    expect(mac2.snapshotUnpricedCount, 0);

    // Unpriced oil + priced alcohol -> unpricedCount = 1
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-unpriced-oil',
        batchNumber: 'MAC-3',
        name: 'Mystery 20%',
        sourceType: 'ready_oil',
        sourceId: 'ro-unpriced',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        waterPercent: const Value(0.0),
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: 'ro-unpriced',
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 40.5,
      alcoholDensity: 0.81,
      currencyCode: 'USD',
    );

    final mac3 = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-unpriced-oil')))
        .getSingle();
    expect(mac3.snapshotTotalCost, closeTo(4.0, 0.0001)); // 80g * 0.05
    expect(mac3.snapshotCostPerGram, closeTo(0.04, 0.0001));
    expect(mac3.snapshotCurrencyCode, 'USD');
    expect(mac3.snapshotUnpricedCount, 1);

    // Unpriced oil + 0 alcohol -> totalCost == 0 -> snapshot fields null
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-all-zero',
        batchNumber: 'MAC-4',
        name: 'Mystery Zero',
        sourceType: 'ready_oil',
        sourceId: 'ro-unpriced',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: 'ro-unpriced',
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 0.0,
      currencyCode: 'USD',
    );

    final mac4 = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-all-zero')))
        .getSingle();
    expect(mac4.snapshotTotalCost, isNull);
    expect(mac4.snapshotCostPerGram, isNull);
    expect(mac4.snapshotCurrencyCode, isNull);
    expect(mac4.snapshotUnpricedCount, isNull);
  });

  test(
      'unlinked FO maceration with priced alcohol flags snapshotUnpricedCount = 1 and handles non-finite density',
      () async {
    final readyRepo = ReadyOilsRepository(db);

    // 100g batch, 20% custom/unlinked FO (readyOilId == null), 0% water -> 80g alcohol @ 40.5/L, 0.81 density = 4.0
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-custom-fo',
        batchNumber: 'MAC-CUSTOM-1',
        name: 'Custom FO 20%',
        sourceType: 'ready_oil',
        sourceId: 'custom-fo',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        waterPercent: const Value(0.0),
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: null,
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 40.5,
      alcoholDensity: 0.81,
      currencyCode: 'USD',
    );

    final customMac = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-custom-fo')))
        .getSingle();
    expect(customMac.snapshotTotalCost, closeTo(4.0, 0.0001));
    expect(customMac.snapshotCostPerGram, closeTo(0.04, 0.0001));
    expect(customMac.snapshotCurrencyCode, 'USD');
    expect(customMac.snapshotUnpricedCount, 1);

    // Non-finite alcoholDensity falls back safely to 0.81
    await readyRepo.startMacerationAndDeductStock(
      batch: AgingBatchesCompanion.insert(
        id: 'mac-nan-density',
        batchNumber: 'MAC-CUSTOM-2',
        name: 'Custom FO NaN Density',
        sourceType: 'ready_oil',
        sourceId: 'custom-fo',
        stage: 'maceration',
        totalWeightGrams: 100.0,
        concentrationPercent: 20.0,
        waterPercent: const Value(0.0),
        startDate: DateTime(2026, 11, 29),
      ),
      readyOilId: null,
      oilGramsToDeduct: 20.0,
      alcoholCostPerLiter: 40.5,
      alcoholDensity: double.nan,
      currencyCode: 'USD',
    );

    final nanDensityMac = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('mac-nan-density')))
        .getSingle();
    expect(nanDensityMac.snapshotTotalCost, closeTo(4.0, 0.0001));
    expect(nanDensityMac.snapshotUnpricedCount, 1);
  });

  test(
      'compoundBatchAndDeductStock increments snapshotUnpricedCount when a weighed materialId is missing',
      () async {
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-known',
            name: 'Bergamot',
            stockGrams: const Value(50.0),
            costPerGram: const Value(2.0),
          ),
        );

    const formulaId = 'formula-missing-mat';
    await repo.createFormula(
      FormulasCompanion.insert(
        id: formulaId,
        name: 'Missing Mat Accord',
      ),
    );

    final result = await repo.compoundBatchAndDeductStock(
      formulaId: formulaId,
      formulaName: 'Missing Mat Accord',
      batchNumber: 'MAT-2026-MISS',
      targetBatchGrams: 25.0,
      weighedGramsByMaterialId: {
        'mat-known': 20.0,
        'mat-deleted': 5.0,
      },
      currencyCode: 'USD',
    );

    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals(result.batchId)))
        .getSingle();
    expect(batch.snapshotTotalCost, closeTo(40.0, 0.0001));
    expect(batch.snapshotCostPerGram, closeTo(1.6, 0.0001));
    expect(batch.snapshotCurrencyCode, 'USD');
    expect(batch.snapshotUnpricedCount, 1);
  });
}
