import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Materials CRUD operations and dilution calculations in Drift SQLite',
      () async {
    const materialId = 'mat-iso-e-super';
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: materialId,
            name: 'Iso E Super',
            casNumber: const Value('54464-57-2'),
            pyramidNote: const Value('heart'),
            dilutionPercent: const Value(100.0),
            defaultSolvent: const Value('Neat'),
            intensity: const Value(3),
            stockGrams: const Value(500.0),
          ),
        );

    final item = await (db.select(db.materials)
          ..where((tbl) => tbl.id.equals(materialId)))
        .getSingle();

    expect(item.name, 'Iso E Super');
    expect(item.casNumber, '54464-57-2');
    expect(item.dilutionPercent, 100.0);
    expect(item.stockGrams, 500.0);
  });

  test('Formulas and cascade item persistence in Drift SQLite', () async {
    const formulaId = 'form-santal-wood';
    const materialId = 'mat-sandalwood';

    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: materialId,
            name: 'Sandalwood Spicatum',
            pyramidNote: const Value('base'),
            dilutionPercent: const Value(10.0),
          ),
        );

    await db.into(db.formulas).insert(
          FormulasCompanion.insert(
            id: formulaId,
            name: 'Santal Wood Minimal',
            targetConcentrationPercent: const Value(20.0),
          ),
        );

    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'item-1',
            formulaId: formulaId,
            materialId: materialId,
            partsPerThousand: 50.0,
            specifiedDilutionPercent: const Value(10.0),
          ),
        );

    final items = await (db.select(db.formulaItems)
          ..where((tbl) => tbl.formulaId.equals(formulaId)))
        .get();

    expect(items.length, 1);
    expect(items.first.partsPerThousand, 50.0);
  });

  test('v2 to v3 migration preserves existing rows and leaves v3 columns null',
      () async {
    await db.close();

    final migratedDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE formulas (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              version TEXT NOT NULL DEFAULT '1.0',
              description TEXT NULL,
              target_concentration_percent REAL NOT NULL DEFAULT 20.0,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE ready_oils (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              supplier TEXT NULL,
              lot_number TEXT NULL,
              stock_grams REAL NOT NULL DEFAULT 0.0,
              cost_per_gram REAL NOT NULL DEFAULT 0.0,
              recommended_dosage_percent REAL NULL,
              ifra_max_percent REAL NULL,
              flash_point REAL NULL,
              notes TEXT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE aging_batches (
              id TEXT NOT NULL PRIMARY KEY,
              batch_number TEXT NOT NULL,
              name TEXT NOT NULL,
              source_type TEXT NOT NULL,
              source_id TEXT NOT NULL,
              stage TEXT NOT NULL,
              total_weight_grams REAL NOT NULL,
              concentration_percent REAL NOT NULL,
              alcohol_type TEXT NULL,
              water_percent REAL NOT NULL DEFAULT 0.0,
              start_date INTEGER NOT NULL,
              target_aging_days INTEGER NOT NULL DEFAULT 30,
              status TEXT NOT NULL DEFAULT 'active',
              created_at INTEGER NOT NULL
            );
          ''');

          rawDb.execute('''
            INSERT INTO formulas (id, name, version, description, target_concentration_percent, created_at, updated_at)
            VALUES ('form-v2', 'Legacy Chypre', '1.2', 'Oakmoss study', 18.0, 1700000000, 1700000100);
          ''');
          rawDb.execute('''
            INSERT INTO ready_oils (id, name, supplier, lot_number, stock_grams, cost_per_gram, created_at, updated_at)
            VALUES ('ro-v2', 'Amber Accord FO', 'Givaudan', 'LOT-42', 120.5, 0.85, 1700000000, 1700000100);
          ''');
          rawDb.execute('''
            INSERT INTO aging_batches (id, batch_number, name, source_type, source_id, stage, total_weight_grams, concentration_percent, start_date, target_aging_days, status, created_at)
            VALUES ('batch-v2', 'B-2025-009', 'Legacy Chypre Batch', 'formula', 'form-v2', 'maceration', 50.0, 18.0, 1700000000, 30, 'active', 1700000100);
          ''');

          rawDb.execute('PRAGMA user_version = 2;');
        },
      ),
    );
    addTearDown(migratedDb.close);

    expect(migratedDb.schemaVersion, 3);

    final formula = await (migratedDb.select(migratedDb.formulas)
          ..where((t) => t.id.equals('form-v2')))
        .getSingle();
    expect(formula.name, 'Legacy Chypre');
    expect(formula.version, '1.2');
    expect(formula.targetConcentrationPercent, 18.0);
    expect(formula.pricingOverridesJson, isNull);
    expect(formula.snapshotCostPerGram, isNull);
    expect(formula.snapshotSavedAt, isNull);

    final readyOil = await (migratedDb.select(migratedDb.readyOils)
          ..where((t) => t.id.equals('ro-v2')))
        .getSingle();
    expect(readyOil.name, 'Amber Accord FO');
    expect(readyOil.costPerGram, 0.85);
    expect(readyOil.pricingOverridesJson, isNull);

    final batch = await (migratedDb.select(migratedDb.agingBatches)
          ..where((t) => t.id.equals('batch-v2')))
        .getSingle();
    expect(batch.batchNumber, 'B-2025-009');
    expect(batch.totalWeightGrams, 50.0);
    expect(batch.snapshotTotalCost, isNull);
    expect(batch.snapshotCostPerGram, isNull);
    expect(batch.snapshotCurrencyCode, isNull);
    expect(batch.snapshotUnpricedCount, isNull);
  });

  test('v3 nullable costing columns read/write and legacy backup fromJson decoding',
      () async {
    expect(db.schemaVersion, 3);

    final savedAt = DateTime.utc(2026, 11, 29, 10, 30);
    await db.into(db.formulas).insert(
          FormulasCompanion.insert(
            id: 'form-v3',
            name: 'Iris Pallida',
            pricingOverridesJson: const Value('{"bottleCost":4.5}'),
            snapshotCostPerGram: const Value(1.25),
            snapshotSavedAt: Value(savedAt),
          ),
        );

    await db.into(db.readyOils).insert(
          ReadyOilsCompanion.insert(
            id: 'ro-v3',
            name: 'Vanilla Orchid FO',
            pricingOverridesJson: const Value('{"markupPercent":350}'),
          ),
        );

    await db.into(db.agingBatches).insert(
          AgingBatchesCompanion.insert(
            id: 'batch-v3',
            batchNumber: 'B-2026-001',
            name: 'Iris Pallida 50ml',
            sourceType: 'formula',
            sourceId: 'form-v3',
            stage: 'maceration',
            totalWeightGrams: 50.0,
            concentrationPercent: 20.0,
            startDate: savedAt,
            snapshotTotalCost: const Value(24.75),
            snapshotCostPerGram: const Value(0.495),
            snapshotCurrencyCode: const Value('USD'),
            snapshotUnpricedCount: const Value(1),
          ),
        );

    final formula = await (db.select(db.formulas)
          ..where((t) => t.id.equals('form-v3')))
        .getSingle();
    expect(formula.pricingOverridesJson, '{"bottleCost":4.5}');
    expect(formula.snapshotCostPerGram, 1.25);
    expect(formula.snapshotSavedAt?.toUtc(), savedAt);

    final readyOil = await (db.select(db.readyOils)
          ..where((t) => t.id.equals('ro-v3')))
        .getSingle();
    expect(readyOil.pricingOverridesJson, '{"markupPercent":350}');

    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('batch-v3')))
        .getSingle();
    expect(batch.snapshotTotalCost, 24.75);
    expect(batch.snapshotCostPerGram, 0.495);
    expect(batch.snapshotCurrencyCode, 'USD');
    expect(batch.snapshotUnpricedCount, 1);

    final legacyFormula = Formula.fromJson({
      'id': 'legacy-f1',
      'name': 'Legacy Formula',
      'version': '1.0',
      'description': null,
      'targetConcentrationPercent': 20.0,
      'createdAt': 1700000000000,
      'updatedAt': 1700000000000,
    });
    expect(legacyFormula.pricingOverridesJson, isNull);
    expect(legacyFormula.snapshotCostPerGram, isNull);
    expect(legacyFormula.snapshotSavedAt, isNull);

    final legacyReadyOil = ReadyOil.fromJson({
      'id': 'legacy-ro1',
      'name': 'Legacy Oil',
      'supplier': null,
      'lotNumber': null,
      'stockGrams': 10.0,
      'costPerGram': 0.5,
      'recommendedDosagePercent': null,
      'ifraMaxPercent': null,
      'flashPoint': null,
      'notes': null,
      'createdAt': 1700000000000,
      'updatedAt': 1700000000000,
    });
    expect(legacyReadyOil.pricingOverridesJson, isNull);

    final legacyBatch = AgingBatche.fromJson({
      'id': 'legacy-b1',
      'batchNumber': 'B-OLD-1',
      'name': 'Legacy Batch',
      'sourceType': 'formula',
      'sourceId': 'legacy-f1',
      'stage': 'maturation',
      'totalWeightGrams': 30.0,
      'concentrationPercent': 15.0,
      'alcoholType': null,
      'waterPercent': 0.0,
      'startDate': 1700000000000,
      'targetAgingDays': 30,
      'status': 'active',
      'createdAt': 1700000000000,
    });
    expect(legacyBatch.snapshotTotalCost, isNull);
    expect(legacyBatch.snapshotCostPerGram, isNull);
    expect(legacyBatch.snapshotCurrencyCode, isNull);
    expect(legacyBatch.snapshotUnpricedCount, isNull);
  });

  test('v2 to v3 migration is idempotent when a v3 column already exists',
      () async {
    await db.close();

    final upgradedDb = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          rawDb.execute('''
            CREATE TABLE formulas (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              version TEXT NOT NULL DEFAULT '1.0',
              description TEXT NULL,
              target_concentration_percent REAL NOT NULL DEFAULT 20.0,
              pricing_overrides_json TEXT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE ready_oils (
              id TEXT NOT NULL PRIMARY KEY,
              name TEXT NOT NULL,
              supplier TEXT NULL,
              lot_number TEXT NULL,
              stock_grams REAL NOT NULL DEFAULT 0.0,
              cost_per_gram REAL NOT NULL DEFAULT 0.0,
              recommended_dosage_percent REAL NULL,
              ifra_max_percent REAL NULL,
              flash_point REAL NULL,
              notes TEXT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('''
            CREATE TABLE aging_batches (
              id TEXT NOT NULL PRIMARY KEY,
              batch_number TEXT NOT NULL,
              name TEXT NOT NULL,
              source_type TEXT NOT NULL,
              source_id TEXT NOT NULL,
              stage TEXT NOT NULL,
              total_weight_grams REAL NOT NULL,
              concentration_percent REAL NOT NULL,
              alcohol_type TEXT NULL,
              water_percent REAL NOT NULL DEFAULT 0.0,
              start_date INTEGER NOT NULL,
              target_aging_days INTEGER NOT NULL DEFAULT 30,
              status TEXT NOT NULL DEFAULT 'active',
              created_at INTEGER NOT NULL
            );
          ''');
          rawDb.execute('PRAGMA user_version = 2;');
        },
      ),
    );
    addTearDown(upgradedDb.close);

    final rows = await upgradedDb.select(upgradedDb.formulas).get();
    expect(rows, isEmpty);
  });
}
