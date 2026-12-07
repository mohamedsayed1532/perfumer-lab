import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

void _createV3SchemaAndSeed(dynamic rawDb) {
  rawDb.execute('''
    CREATE TABLE materials (
      id TEXT NOT NULL PRIMARY KEY,
      name TEXT NOT NULL,
      cas_number TEXT NULL,
      secondary_cas TEXT NULL,
      einecs TEXT NULL,
      ec_number TEXT NULL,
      fema TEXT NULL,
      jecfa TEXT NULL,
      flavis TEXT NULL,
      iupac_name TEXT NULL,
      botanical_name TEXT NULL,
      image_url TEXT NULL,
      description TEXT NULL,
      pyramid_note TEXT NOT NULL DEFAULT 'heart',
      categories_json TEXT NOT NULL DEFAULT '[]',
      odor_profiles_json TEXT NOT NULL DEFAULT '[]',
      density REAL NULL,
      dilution_percent REAL NOT NULL DEFAULT 100.0,
      default_solvent TEXT NULL,
      intensity INTEGER NOT NULL DEFAULT 3,
      relative_impact REAL NULL,
      odor_life TEXT NULL,
      ideal_max_percent REAL NULL,
      molecular_weight TEXT NULL,
      molecular_formula TEXT NULL,
      flash_point TEXT NULL,
      boiling_point TEXT NULL,
      melting_point TEXT NULL,
      log_p TEXT NULL,
      vapor_pressure TEXT NULL,
      biodegradability TEXT NULL,
      renewable_carbon_percent REAL NULL,
      hazard_pictograms_json TEXT NOT NULL DEFAULT '[]',
      tgsc_url TEXT NULL,
      pubchem_cid TEXT NULL,
      scentree_url TEXT NULL,
      wikipedia_url TEXT NULL,
      stock_grams REAL NOT NULL DEFAULT 0.0,
      cost_per_gram REAL NOT NULL DEFAULT 0.0,
      created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)),
      updated_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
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
      pricing_overrides_json TEXT NULL,
      created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)),
      updated_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
    );
  ''');

  rawDb.execute('''
    CREATE TABLE formulas (
      id TEXT NOT NULL PRIMARY KEY,
      name TEXT NOT NULL,
      version TEXT NOT NULL DEFAULT '1.0',
      description TEXT NULL,
      target_concentration_percent REAL NOT NULL DEFAULT 20.0,
      pricing_overrides_json TEXT NULL,
      snapshot_cost_per_gram REAL NULL,
      snapshot_saved_at INTEGER NULL,
      created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP)),
      updated_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
    );
  ''');

  rawDb.execute('''
    CREATE TABLE formula_items (
      id TEXT NOT NULL PRIMARY KEY,
      formula_id TEXT NOT NULL REFERENCES formulas (id) ON DELETE CASCADE,
      material_id TEXT NOT NULL REFERENCES materials (id),
      parts_per_thousand REAL NOT NULL,
      specified_dilution_percent REAL NOT NULL DEFAULT 100.0,
      notes TEXT NULL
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
      snapshot_total_cost REAL NULL,
      snapshot_cost_per_gram REAL NULL,
      snapshot_currency_code TEXT NULL,
      snapshot_unpriced_count INTEGER NULL,
      created_at INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
    );
  ''');

  rawDb.execute('''
    CREATE TABLE aging_evaluations (
      id TEXT NOT NULL PRIMARY KEY,
      batch_id TEXT NOT NULL REFERENCES aging_batches (id) ON DELETE CASCADE,
      evaluation_date INTEGER NOT NULL,
      day_number INTEGER NOT NULL,
      clarity TEXT NOT NULL,
      color_description TEXT NOT NULL,
      alcohol_softness INTEGER NOT NULL,
      harmony_score INTEGER NOT NULL,
      perfumer_notes TEXT NULL,
      is_chill_filtered INTEGER NOT NULL DEFAULT 0 CHECK (is_chill_filtered IN (0, 1))
    );
  ''');

  rawDb.execute('''
    CREATE TABLE inventory_logs (
      id TEXT NOT NULL PRIMARY KEY,
      material_id TEXT NOT NULL REFERENCES materials (id),
      delta_grams REAL NOT NULL,
      remaining_stock_grams REAL NOT NULL,
      reason TEXT NOT NULL,
      reference_batch_id TEXT NULL,
      timestamp INTEGER NOT NULL DEFAULT (strftime('%s', CURRENT_TIMESTAMP))
    );
  ''');

  rawDb.execute('''
    INSERT INTO materials (id, name, cas_number, pyramid_note, stock_grams, cost_per_gram, created_at, updated_at)
    VALUES ('mat-v3', 'Iso E Super', '54464-57-2', 'base', 250.0, 0.14, 1700000000, 1700000100);
  ''');
  rawDb.execute('''
    INSERT INTO formulas (id, name, version, target_concentration_percent, created_at, updated_at)
    VALUES ('form-v3', 'Legacy Woody', '1.0', 20.0, 1700000000, 1700000100);
  ''');
  rawDb.execute('''
    INSERT INTO formula_items (id, formula_id, material_id, parts_per_thousand, specified_dilution_percent)
    VALUES ('fi-v3', 'form-v3', 'mat-v3', 450.0, 100.0);
  ''');
  rawDb.execute('''
    INSERT INTO aging_batches (id, batch_number, name, source_type, source_id, stage, total_weight_grams, concentration_percent, start_date, status, created_at)
    VALUES ('batch-v3', 'B-2026-V3', 'Legacy Woody Batch', 'formula', 'form-v3', 'maceration', 50.0, 20.0, 1700000000, 'active', 1700000100);
  ''');
  rawDb.execute('''
    INSERT INTO aging_evaluations (id, batch_id, evaluation_date, day_number, clarity, color_description, alcohol_softness, harmony_score)
    VALUES ('eval-v3', 'batch-v3', 1700500000, 7, 'crystal_clear', 'Pale Straw', 4, 4);
  ''');
  rawDb.execute('''
    INSERT INTO inventory_logs (id, material_id, delta_grams, remaining_stock_grams, reason, reference_batch_id, timestamp)
    VALUES ('log-v3', 'mat-v3', -10.0, 240.0, 'compounding', 'batch-v3', 1700000200);
  ''');
  rawDb.execute('PRAGMA user_version = 3;');
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test(
      'AppDatabase enables foreign_keys pragma and creates performance indexes without data loss',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 4);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final sync = await db.customSelect('PRAGMA synchronous;').getSingle();
    expect(sync.read<int>('synchronous'), 2);

    final busy = await db.customSelect('PRAGMA busy_timeout;').getSingle();
    expect(busy.read<int>('timeout'), 5000);

    final journal = await db.customSelect('PRAGMA journal_mode;').getSingle();
    expect(journal.read<String>('journal_mode').toLowerCase(), 'memory');

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%';",
        )
        .get();
    final names = indexes.map((r) => r.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'idx_formula_items_formula_id',
        'idx_formula_items_material_id',
        'idx_aging_evaluations_batch_id',
        'idx_aging_batches_status',
        'idx_inventory_logs_material_id',
      ]),
    );

    final expectedPlans = <String, String>{
      "EXPLAIN QUERY PLAN SELECT * FROM formula_items WHERE formula_id = 'f1';":
          'idx_formula_items_formula_id',
      "EXPLAIN QUERY PLAN SELECT * FROM formula_items WHERE material_id = 'm1';":
          'idx_formula_items_material_id',
      "EXPLAIN QUERY PLAN SELECT * FROM aging_evaluations WHERE batch_id = 'b1';":
          'idx_aging_evaluations_batch_id',
      "EXPLAIN QUERY PLAN SELECT * FROM aging_batches WHERE status = 'active';":
          'idx_aging_batches_status',
      "EXPLAIN QUERY PLAN SELECT * FROM inventory_logs WHERE material_id = 'm1';":
          'idx_inventory_logs_material_id',
    };
    for (final entry in expectedPlans.entries) {
      final plan = await db.customSelect(entry.key).get();
      expect(
        plan.map((r) => r.read<String>('detail')).join(' '),
        contains(entry.value),
      );
    }

    await expectLater(
      () => db.into(db.formulaItems).insert(
            FormulaItemsCompanion.insert(
              id: 'orphan-item',
              formulaId: 'missing-formula',
              materialId: 'missing-material',
              partsPerThousand: 10.0,
            ),
          ),
      throwsException,
    );
  });

  test('File-backed AppDatabase activates WAL journal mode and pragmas across reopen',
      () async {
    final tmpDir = await Directory.systemTemp.createTemp('app_db_wal_');
    addTearDown(() => tmpDir.delete(recursive: true));

    final dbFile = File(p.join(tmpDir.path, 'perfumery_test.sqlite'));
    final db = AppDatabase(NativeDatabase(dbFile));
    var dbClosed = false;
    addTearDown(() async {
      if (!dbClosed) await db.close();
    });

    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-wal',
            name: 'Ambroxan WAL',
          ),
        );

    final journal = await db.customSelect('PRAGMA journal_mode;').getSingle();
    expect(journal.read<String>('journal_mode').toLowerCase(), 'wal');

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final sync = await db.customSelect('PRAGMA synchronous;').getSingle();
    expect(sync.read<int>('synchronous'), 2);

    final busy = await db.customSelect('PRAGMA busy_timeout;').getSingle();
    expect(busy.read<int>('timeout'), 5000);

    await db.close();
    dbClosed = true;

    final reopened = AppDatabase(NativeDatabase(dbFile));
    addTearDown(reopened.close);

    final row = await (reopened.select(reopened.materials)
          ..where((t) => t.id.equals('mat-wal')))
        .getSingle();
    expect(row.name, 'Ambroxan WAL');

    final reopenedJournal =
        await reopened.customSelect('PRAGMA journal_mode;').getSingle();
    expect(reopenedJournal.read<String>('journal_mode').toLowerCase(), 'wal');

    final reopenedFk =
        await reopened.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(reopenedFk.read<int>('foreign_keys'), 1);

    final reopenedSync =
        await reopened.customSelect('PRAGMA synchronous;').getSingle();
    expect(reopenedSync.read<int>('synchronous'), 2);

    final reopenedBusy =
        await reopened.customSelect('PRAGMA busy_timeout;').getSingle();
    expect(reopenedBusy.read<int>('timeout'), 5000);
  });

  test('v3 to v4 migration preserves all seeded rows and creates all 5 indexes',
      () async {
    final db = AppDatabase(
      NativeDatabase.memory(setup: _createV3SchemaAndSeed),
    );
    addTearDown(db.close);

    expect(db.schemaVersion, 4);

    final version = await db.customSelect('PRAGMA user_version;').getSingle();
    expect(version.read<int>('user_version'), 4);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final fkErrors = await db.customSelect('PRAGMA foreign_key_check;').get();
    expect(fkErrors, isEmpty);

    final material = await (db.select(db.materials)
          ..where((t) => t.id.equals('mat-v3')))
        .getSingle();
    expect(material.name, 'Iso E Super');
    expect(material.stockGrams, 250.0);

    final formula = await (db.select(db.formulas)
          ..where((t) => t.id.equals('form-v3')))
        .getSingle();
    expect(formula.name, 'Legacy Woody');

    final item = await (db.select(db.formulaItems)
          ..where((t) => t.id.equals('fi-v3')))
        .getSingle();
    expect(item.formulaId, 'form-v3');
    expect(item.materialId, 'mat-v3');
    expect(item.partsPerThousand, 450.0);

    final batch = await (db.select(db.agingBatches)
          ..where((t) => t.id.equals('batch-v3')))
        .getSingle();
    expect(batch.batchNumber, 'B-2026-V3');
    expect(batch.status, 'active');

    final evalRow = await (db.select(db.agingEvaluations)
          ..where((t) => t.id.equals('eval-v3')))
        .getSingle();
    expect(evalRow.batchId, 'batch-v3');
    expect(evalRow.dayNumber, 7);

    final logRow = await (db.select(db.inventoryLogs)
          ..where((t) => t.id.equals('log-v3')))
        .getSingle();
    expect(logRow.materialId, 'mat-v3');
    expect(logRow.deltaGrams, -10.0);

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%';",
        )
        .get();
    expect(
      indexes.map((r) => r.read<String>('name')).toSet(),
      containsAll([
        'idx_formula_items_formula_id',
        'idx_formula_items_material_id',
        'idx_aging_evaluations_batch_id',
        'idx_aging_batches_status',
        'idx_inventory_logs_material_id',
      ]),
    );

    final plan = await db
        .customSelect(
          "EXPLAIN QUERY PLAN SELECT * FROM formula_items WHERE formula_id = 'form-v3';",
        )
        .get();
    expect(
      plan.map((r) => r.read<String>('detail')).join(' '),
      contains('idx_formula_items_formula_id'),
    );
  });

  test('v3 to v4 migration is idempotent when an index already exists',
      () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) {
          _createV3SchemaAndSeed(rawDb);
          rawDb.execute(
            'CREATE INDEX idx_formula_items_formula_id ON formula_items(formula_id);',
          );
        },
      ),
    );
    addTearDown(db.close);

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%';",
        )
        .get();
    expect(
      indexes.map((r) => r.read<String>('name')).toSet(),
      containsAll([
        'idx_formula_items_formula_id',
        'idx_formula_items_material_id',
        'idx_aging_evaluations_batch_id',
        'idx_aging_batches_status',
        'idx_inventory_logs_material_id',
      ]),
    );
  });

  test('onUpgrade skips indexes for missing tables in partial legacy v2 DB',
      () async {
    final db = AppDatabase(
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
          rawDb.execute('PRAGMA user_version = 2;');
        },
      ),
    );
    addTearDown(db.close);

    final indexes = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%';",
        )
        .get();
    expect(
      indexes.map((r) => r.read<String>('name')).toSet(),
      equals({'idx_aging_batches_status'}),
    );
  });

  test(
      'MaterialsRepository.deleteMaterial removes referenced formula_items and inventory_logs atomically under foreign_keys = ON',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = MaterialsRepository(db);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-del',
            name: 'Bergamot Del',
            stockGrams: const Value(100.0),
          ),
        );
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(
            id: 'mat-keep',
            name: 'Sandalwood Keep',
            stockGrams: const Value(100.0),
          ),
        );

    await db.into(db.formulas).insert(
          FormulasCompanion.insert(id: 'form-1', name: 'Citrus Accord'),
        );
    await db.into(db.formulas).insert(
          FormulasCompanion.insert(id: 'form-2', name: 'Woody Base'),
        );

    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'fi-del-1',
            formulaId: 'form-1',
            materialId: 'mat-del',
            partsPerThousand: 150.0,
          ),
        );
    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'fi-del-2',
            formulaId: 'form-2',
            materialId: 'mat-del',
            partsPerThousand: 50.0,
          ),
        );
    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'fi-keep',
            formulaId: 'form-1',
            materialId: 'mat-keep',
            partsPerThousand: 200.0,
          ),
        );

    await db.into(db.inventoryLogs).insert(
          InventoryLogsCompanion.insert(
            id: 'log-del-1',
            materialId: 'mat-del',
            deltaGrams: -5.0,
            remainingStockGrams: 95.0,
            reason: 'compounding',
            referenceBatchId: const Value('batch-1'),
          ),
        );
    await db.into(db.inventoryLogs).insert(
          InventoryLogsCompanion.insert(
            id: 'log-keep',
            materialId: 'mat-keep',
            deltaGrams: 10.0,
            remainingStockGrams: 110.0,
            reason: 'restock',
          ),
        );

    final deletedCount = await repo.deleteMaterial('mat-del');
    expect(deletedCount, 1);

    expect(await repo.getMaterialById('mat-del'), isNull);
    expect(await repo.getMaterialById('mat-keep'), isNotNull);

    final remainingDelItems = await (db.select(db.formulaItems)
          ..where((t) => t.materialId.equals('mat-del')))
        .get();
    expect(remainingDelItems, isEmpty);

    final remainingKeepItems = await (db.select(db.formulaItems)
          ..where((t) => t.materialId.equals('mat-keep')))
        .get();
    expect(remainingKeepItems.map((e) => e.id).toList(), ['fi-keep']);

    final remainingDelLogs = await (db.select(db.inventoryLogs)
          ..where((t) => t.materialId.equals('mat-del')))
        .get();
    expect(remainingDelLogs, isEmpty);

    final remainingKeepLogs = await (db.select(db.inventoryLogs)
          ..where((t) => t.materialId.equals('mat-keep')))
        .get();
    expect(remainingKeepLogs.map((e) => e.id).toList(), ['log-keep']);

    final remainingFormulas = await db.select(db.formulas).get();
    expect(
      remainingFormulas.map((f) => f.id).toSet(),
      equals({'form-1', 'form-2'}),
    );

    final fkErrors = await db.customSelect('PRAGMA foreign_key_check;').get();
    expect(fkErrors, isEmpty);
  });

  test(
      'MaterialsRepository.deleteMaterial succeeds on v3 to v4 upgraded database with FK references',
      () async {
    final db = AppDatabase(
      NativeDatabase.memory(setup: _createV3SchemaAndSeed),
    );
    addTearDown(db.close);
    final repo = MaterialsRepository(db);

    final deletedCount = await repo.deleteMaterial('mat-v3');
    expect(deletedCount, 1);

    expect(await repo.getMaterialById('mat-v3'), isNull);
    expect(
      await (db.select(db.formulaItems)
            ..where((t) => t.materialId.equals('mat-v3')))
          .get(),
      isEmpty,
    );
    expect(
      await (db.select(db.inventoryLogs)
            ..where((t) => t.materialId.equals('mat-v3')))
          .get(),
      isEmpty,
    );
    expect(
      await (db.select(db.formulas)..where((t) => t.id.equals('form-v3')))
          .getSingleOrNull(),
      isNotNull,
    );

    final fkErrors = await db.customSelect('PRAGMA foreign_key_check;').get();
    expect(fkErrors, isEmpty);
  });

  test(
      'LabBackupService.importBackupMap restores valid rows and skips orphaned formula_items and aging_evaluations under foreign_keys = ON',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final backupService = LabBackupService(db);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final now = DateTime.utc(2026, 12, 7, 12, 0);

    // Pre-seed parent rows to verify child backup rows referencing existing DB parents are kept.
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(id: 'mat-pre', name: 'Pre-existing Oakmoss'),
        );
    await db.into(db.formulas).insert(
          FormulasCompanion.insert(id: 'form-pre', name: 'Pre-existing Chypre'),
        );
    await db.into(db.agingBatches).insert(
          AgingBatchesCompanion.insert(
            id: 'batch-pre',
            batchNumber: 'B-PRE-1',
            name: 'Pre-existing Batch',
            sourceType: 'formula',
            sourceId: 'form-pre',
            stage: 'maceration',
            totalWeightGrams: 100.0,
            concentrationPercent: 20.0,
            startDate: now,
          ),
        );

    final backupData = <String, dynamic>{
      'version': 1,
      'materials': [
        Material(
          id: 'mat-bak',
          name: 'Backup Bergamot',
          pyramidNote: 'top',
          categoriesJson: '[]',
          odorProfilesJson: '[]',
          dilutionPercent: 100.0,
          intensity: 3,
          hazardPictogramsJson: '[]',
          stockGrams: 50.0,
          costPerGram: 1.2,
          createdAt: now,
          updatedAt: now,
        ).toJson(),
      ],
      'formulas': [
        Formula(
          id: 'form-bak',
          name: 'Backup Cologne',
          version: '1.0',
          targetConcentrationPercent: 15.0,
          createdAt: now,
          updatedAt: now,
        ).toJson(),
      ],
      'readyOils': [
        ReadyOil(
          id: 'ro-bak',
          name: 'Backup Ready Oil',
          stockGrams: 25.0,
          costPerGram: 0.8,
          createdAt: now,
          updatedAt: now,
        ).toJson(),
      ],
      'agingBatches': [
        AgingBatche(
          id: 'batch-bak',
          batchNumber: 'B-BAK-1',
          name: 'Backup Batch',
          sourceType: 'formula',
          sourceId: 'form-bak',
          stage: 'maceration',
          totalWeightGrams: 50.0,
          concentrationPercent: 15.0,
          waterPercent: 0.0,
          startDate: now,
          targetAgingDays: 30,
          status: 'active',
          createdAt: now,
        ).toJson(),
      ],
      'formulaItems': [
        const FormulaItem(
          id: 'fi-valid-new',
          formulaId: 'form-bak',
          materialId: 'mat-bak',
          partsPerThousand: 200.0,
          specifiedDilutionPercent: 100.0,
        ).toJson(),
        const FormulaItem(
          id: 'fi-valid-pre',
          formulaId: 'form-pre',
          materialId: 'mat-pre',
          partsPerThousand: 300.0,
          specifiedDilutionPercent: 100.0,
        ).toJson(),
        const FormulaItem(
          id: 'fi-orphan-formula',
          formulaId: 'missing-formula',
          materialId: 'mat-bak',
          partsPerThousand: 50.0,
          specifiedDilutionPercent: 100.0,
        ).toJson(),
        const FormulaItem(
          id: 'fi-orphan-material',
          formulaId: 'form-bak',
          materialId: 'missing-material',
          partsPerThousand: 75.0,
          specifiedDilutionPercent: 100.0,
        ).toJson(),
      ],
      'agingEvaluations': [
        AgingEvaluation(
          id: 'ev-valid-new',
          batchId: 'batch-bak',
          evaluationDate: now,
          dayNumber: 7,
          clarity: 'crystal_clear',
          colorDescription: 'Pale Straw',
          alcoholSoftness: 4,
          harmonyScore: 4,
          isChillFiltered: false,
        ).toJson(),
        AgingEvaluation(
          id: 'ev-valid-pre',
          batchId: 'batch-pre',
          evaluationDate: now,
          dayNumber: 14,
          clarity: 'crystal_clear',
          colorDescription: 'Amber',
          alcoholSoftness: 5,
          harmonyScore: 5,
          isChillFiltered: true,
        ).toJson(),
        AgingEvaluation(
          id: 'ev-orphan-batch',
          batchId: 'missing-batch',
          evaluationDate: now,
          dayNumber: 21,
          clarity: 'hazy',
          colorDescription: 'Cloudy',
          alcoholSoftness: 2,
          harmonyScore: 2,
          isChillFiltered: false,
        ).toJson(),
      ],
    };

    final restoredCount = await backupService.importBackupMap(backupData);
    expect(restoredCount, 4);

    expect(
      (await db.select(db.materials).get()).map((e) => e.id).toSet(),
      equals({'mat-pre', 'mat-bak'}),
    );
    expect(
      (await db.select(db.formulas).get()).map((e) => e.id).toSet(),
      equals({'form-pre', 'form-bak'}),
    );
    expect(
      (await db.select(db.readyOils).get()).map((e) => e.id).toSet(),
      equals({'ro-bak'}),
    );
    expect(
      (await db.select(db.agingBatches).get()).map((e) => e.id).toSet(),
      equals({'batch-pre', 'batch-bak'}),
    );
    expect(
      (await db.select(db.formulaItems).get()).map((e) => e.id).toSet(),
      equals({'fi-valid-new', 'fi-valid-pre'}),
    );
    expect(
      (await db.select(db.agingEvaluations).get()).map((e) => e.id).toSet(),
      equals({'ev-valid-new', 'ev-valid-pre'}),
    );

    final fkErrors = await db.customSelect('PRAGMA foreign_key_check;').get();
    expect(fkErrors, isEmpty);
  });

  test(
      'FormulasRepository.addFormulaItemsBatch and explodeAccordInFormula skip stale materialIds cleanly under foreign_keys = ON',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final formRepo = FormulasRepository(db);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    await db.into(db.materials).insert(
          MaterialsCompanion.insert(id: 'mat-live-1', name: 'Bergamot'),
        );
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(id: 'mat-live-2', name: 'Ambroxan'),
        );
    await db.into(db.materials).insert(
          MaterialsCompanion.insert(id: 'mat-accord', name: 'Citrus Accord'),
        );
    await db.into(db.formulas).insert(
          FormulasCompanion.insert(id: 'form-acc', name: 'Accord Test Formula'),
        );
    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'accord-item-1',
            formulaId: 'form-acc',
            materialId: 'mat-accord',
            partsPerThousand: 100.0,
            notes: const Value('Accord:a1'),
          ),
        );

    // Batch with a mix of valid, deleted/stale, and zero-ppt entries.
    await formRepo.addFormulaItemsBatch('form-acc', [
      (
        materialId: 'mat-live-1',
        ppt: 120.0,
        dilutionPercent: 100.0,
        notes: 'Valid',
      ),
      (
        materialId: 'mat-deleted-stale',
        ppt: 80.0,
        dilutionPercent: 100.0,
        notes: 'Stale',
      ),
      (
        materialId: 'mat-live-2',
        ppt: 0.0,
        dilutionPercent: 100.0,
        notes: 'Zero',
      ),
    ]);

    // Single stale accord insertion also succeeds cleanly with 0 inserted rows.
    await formRepo.addFormulaItemsBatch('form-acc', [
      (
        materialId: 'mat-deleted-accord-link',
        ppt: 50.0,
        dilutionPercent: 100.0,
        notes: 'Accord:stale',
      ),
    ]);

    var items = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('form-acc')))
        .get();
    expect(items.map((e) => e.materialId).toSet(), {'mat-accord', 'mat-live-1'});

    // Exploding accord deletes accord-item-1, skips stale mat-deleted-part, and inserts surviving mat-live-2.
    await formRepo.explodeAccordInFormula(
      formulaId: 'form-acc',
      accordItemId: 'accord-item-1',
      parts: [
        (materialId: 'mat-live-2', ppt: 60.0, dilutionPercent: 100.0),
        (materialId: 'mat-deleted-part', ppt: 40.0, dilutionPercent: 100.0),
      ],
    );

    items = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('form-acc')))
        .get();
    expect(items.any((e) => e.id == 'accord-item-1'), isFalse);
    expect(items.map((e) => e.materialId).toSet(), {'mat-live-1', 'mat-live-2'});

    // Exploding an accord when all parts are stale still deletes the accord row cleanly.
    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: 'accord-item-2',
            formulaId: 'form-acc',
            materialId: 'mat-accord',
            partsPerThousand: 25.0,
            notes: const Value('Accord:a2'),
          ),
        );
    await formRepo.explodeAccordInFormula(
      formulaId: 'form-acc',
      accordItemId: 'accord-item-2',
      parts: [
        (materialId: 'mat-deleted-all', ppt: 25.0, dilutionPercent: 100.0),
      ],
    );

    items = await (db.select(db.formulaItems)
          ..where((t) => t.formulaId.equals('form-acc')))
        .get();
    expect(items.any((e) => e.id == 'accord-item-2'), isFalse);
    expect(items.map((e) => e.materialId).toSet(), {'mat-live-1', 'mat-live-2'});

    final fkErrors = await db.customSelect('PRAGMA foreign_key_check;').get();
    expect(fkErrors, isEmpty);
  });
}
