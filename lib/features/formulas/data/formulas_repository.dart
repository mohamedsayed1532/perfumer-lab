import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

final formulasRepositoryProvider = Provider<FormulasRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return FormulasRepository(db);
});

final formulasStreamProvider = StreamProvider<List<Formula>>((ref) {
  final repo = ref.watch(formulasRepositoryProvider);
  return repo.watchAllFormulas();
});

final formulasWithItemsStreamProvider =
    StreamProvider<List<FormulaWithMaterials>>((ref) {
  final repo = ref.watch(formulasRepositoryProvider);
  return repo.watchAllFormulasWithItems();
});

class FormulaWithMaterials {
  final Formula formula;
  final List<FormulaItemWithMaterial> items;
  FormulaWithMaterials({required this.formula, required this.items});

  double get totalPpt =>
      items.fold(0.0, (sum, i) => sum + i.item.partsPerThousand);
}

class FormulaItemWithMaterial {
  final FormulaItem item;
  final Material material;
  FormulaItemWithMaterial({required this.item, required this.material});
}

class CompoundedBatchItemResult {
  final String materialId;
  final String materialName;
  final double weighedGrams;
  final double previousStockGrams;
  final double remainingStockGrams;

  CompoundedBatchItemResult({
    required this.materialId,
    required this.materialName,
    required this.weighedGrams,
    required this.previousStockGrams,
    required this.remainingStockGrams,
  });
}

class CompoundingExecutionResult {
  final String batchId;
  final String batchNumber;
  final double totalWeighedGrams;
  final List<CompoundedBatchItemResult> itemResults;

  CompoundingExecutionResult({
    required this.batchId,
    required this.batchNumber,
    required this.totalWeighedGrams,
    required this.itemResults,
  });
}

class FormulasRepository {
  final AppDatabase _db;
  FormulasRepository(this._db);

  Stream<List<Formula>> watchAllFormulas() {
    return (_db.select(_db.formulas)
          ..orderBy([
            (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Stream<List<FormulaWithMaterials>> watchAllFormulasWithItems() {
    final query = _db.select(_db.formulas).join([
      leftOuterJoin(
        _db.formulaItems,
        _db.formulaItems.formulaId.equalsExp(_db.formulas.id),
      ),
      leftOuterJoin(
        _db.materials,
        _db.materials.id.equalsExp(_db.formulaItems.materialId),
      ),
    ])
      ..orderBy([
        OrderingTerm(expression: _db.formulas.updatedAt, mode: OrderingMode.desc),
      ]);

    return query.watch().map((rows) {
      final formulasById = <String, Formula>{};
      final itemsByFormula = <String, List<FormulaItemWithMaterial>>{};

      for (final row in rows) {
        final formula = row.readTable(_db.formulas);
        formulasById.putIfAbsent(formula.id, () => formula);
        final item = row.readTableOrNull(_db.formulaItems);
        final mat = row.readTableOrNull(_db.materials);
        if (item != null && mat != null) {
          itemsByFormula.putIfAbsent(formula.id, () => []).add(
                FormulaItemWithMaterial(item: item, material: mat),
              );
        }
      }

      return formulasById.values
          .map((f) => FormulaWithMaterials(
                formula: f,
                items: itemsByFormula[f.id] ?? const [],
              ))
          .toList();
    });
  }

  Stream<FormulaWithMaterials?> watchFormulaWithItems(String formulaId) {
    final query = _db.select(_db.formulas).join([
      leftOuterJoin(
        _db.formulaItems,
        _db.formulaItems.formulaId.equalsExp(_db.formulas.id),
      ),
      leftOuterJoin(
        _db.materials,
        _db.materials.id.equalsExp(_db.formulaItems.materialId),
      ),
    ])
      ..where(_db.formulas.id.equals(formulaId));

    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final formula = rows.first.readTable(_db.formulas);
      final items = <FormulaItemWithMaterial>[];
      for (final row in rows) {
        final item = row.readTableOrNull(_db.formulaItems);
        final mat = row.readTableOrNull(_db.materials);
        if (item != null && mat != null) {
          items.add(FormulaItemWithMaterial(item: item, material: mat));
        }
      }
      return FormulaWithMaterials(formula: formula, items: items);
    });
  }

  Future<void> createFormula(FormulasCompanion formula) {
    return _db.into(_db.formulas).insertOnConflictUpdate(formula);
  }

  Future<void> updateFormula(FormulasCompanion formula) {
    return (_db.update(_db.formulas)
          ..where((t) => t.id.equals(formula.id.value)))
        .write(formula);
  }

  Future<void> updateFormulaPricingOverrides(
    String formulaId,
    String? overridesJson,
  ) {
    return (_db.update(_db.formulas)..where((t) => t.id.equals(formulaId)))
        .write(
      FormulasCompanion(
        pricingOverridesJson: Value(overridesJson),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> saveFormulaCostSnapshot(String formulaId, double costPerGram) {
    return (_db.update(_db.formulas)..where((t) => t.id.equals(formulaId)))
        .write(
      FormulasCompanion(
        snapshotCostPerGram: Value(costPerGram),
        snapshotSavedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteFormula(String formulaId) {
    return (_db.delete(_db.formulas)..where((t) => t.id.equals(formulaId))).go();
  }

  Future<void> addOrUpdateItem(FormulaItemsCompanion item) async {
    await _db.transaction(() async {
      await _db.into(_db.formulaItems).insertOnConflictUpdate(item);
      await (_db.update(_db.formulas)
            ..where((t) => t.id.equals(item.formulaId.value)))
          .write(FormulasCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  Future<int> deleteItem(String itemId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.formulaItems)
            ..where((t) => t.id.equals(itemId)))
          .getSingleOrNull();
      final deleted = await (_db.delete(_db.formulaItems)
            ..where((t) => t.id.equals(itemId)))
          .go();
      if (existing != null) {
        await (_db.update(_db.formulas)
              ..where((t) => t.id.equals(existing.formulaId)))
            .write(FormulasCompanion(updatedAt: Value(DateTime.now())));
      }
      return deleted;
    });
  }

  /// Duplicates a formula as an iterative variation ("Mod"), copying all line items.
  Future<String> duplicateFormulaAsMod({
    required String sourceFormulaId,
    required String newName,
    String? newVersion,
  }) async {
    final newFormulaId = const Uuid().v4();
    final sourceFormula = await (_db.select(_db.formulas)
          ..where((t) => t.id.equals(sourceFormulaId)))
        .getSingle();

    final sourceItems = await (_db.select(_db.formulaItems)
          ..where((t) => t.formulaId.equals(sourceFormulaId)))
        .get();

    await _db.transaction(() async {
      await _db.into(_db.formulas).insert(
            FormulasCompanion.insert(
              id: newFormulaId,
              name: newName,
              version: Value(newVersion ?? 'Mod 2'),
              description: Value(sourceFormula.description),
              targetConcentrationPercent:
                  Value(sourceFormula.targetConcentrationPercent),
              pricingOverridesJson: Value(sourceFormula.pricingOverridesJson),
            ),
          );

      for (final item in sourceItems) {
        await _db.into(_db.formulaItems).insert(
              FormulaItemsCompanion.insert(
                id: const Uuid().v4(),
                formulaId: newFormulaId,
                materialId: item.materialId,
                partsPerThousand: item.partsPerThousand,
                specifiedDilutionPercent:
                    Value(item.specifiedDilutionPercent),
                notes: Value(item.notes),
              ),
            );
      }
    });

    return newFormulaId;
  }

  /// Scales all ingredients in [formulaId] so their sum equals 1,000.00 ppt.
  Future<void> normalizeFormulaTo1000(String formulaId) async {
    await _db.transaction(() async {
      final items = await (_db.select(_db.formulaItems)
            ..where((t) => t.formulaId.equals(formulaId)))
          .get();
      final total = items.fold<double>(0.0, (s, i) => s + i.partsPerThousand);
      if (total <= 0) return;
      final factor = 1000.0 / total;
      for (final item in items) {
        final scaled =
            double.parse((item.partsPerThousand * factor).toStringAsFixed(2));
        await (_db.update(_db.formulaItems)
              ..where((t) => t.id.equals(item.id)))
            .write(FormulaItemsCompanion(partsPerThousand: Value(scaled)));
      }
      await (_db.update(_db.formulas)..where((t) => t.id.equals(formulaId)))
          .write(FormulasCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  Future<void> _insertValidFormulaItems(
    String formulaId,
    Iterable<({String materialId, double ppt, double dilutionPercent, String? notes})>
        entries,
  ) async {
    final requestedIds =
        entries.where((e) => e.ppt > 0).map((e) => e.materialId).toSet();
    if (requestedIds.isEmpty) return;

    final existingMaterials = await (_db.select(_db.materials)
          ..where((m) => m.id.isIn(requestedIds)))
        .get();
    final validMaterialIds = existingMaterials.map((m) => m.id).toSet();

    for (final entry in entries) {
      if (entry.ppt <= 0 || !validMaterialIds.contains(entry.materialId)) {
        continue;
      }
      await _db.into(_db.formulaItems).insert(
            FormulaItemsCompanion.insert(
              id: const Uuid().v4(),
              formulaId: formulaId,
              materialId: entry.materialId,
              partsPerThousand: entry.ppt,
              specifiedDilutionPercent: Value(entry.dilutionPercent),
              notes: Value(entry.notes),
            ),
          );
    }
  }

  /// Inserts or adds [entries] into [formulaId] inside a single transaction.
  Future<void> addFormulaItemsBatch(
    String formulaId,
    List<({String materialId, double ppt, double dilutionPercent, String? notes})>
        entries,
  ) async {
    await _db.transaction(() async {
      await _insertValidFormulaItems(formulaId, entries);
      await (_db.update(_db.formulas)..where((t) => t.id.equals(formulaId)))
          .write(FormulasCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  /// Replaces a single Accord line item with its constituent raw materials.
  Future<void> explodeAccordInFormula({
    required String formulaId,
    required String accordItemId,
    required List<({String materialId, double ppt, double dilutionPercent})>
        parts,
  }) async {
    await _db.transaction(() async {
      await (_db.delete(_db.formulaItems)
            ..where((t) => t.id.equals(accordItemId)))
          .go();
      await _insertValidFormulaItems(
        formulaId,
        parts.map(
          (p) => (
            materialId: p.materialId,
            ppt: p.ppt,
            dilutionPercent: p.dilutionPercent,
            notes: null,
          ),
        ),
      );
      await (_db.update(_db.formulas)..where((t) => t.id.equals(formulaId)))
          .write(FormulasCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  /// Atomically finishes compounding: records an aging batch, updates bottle stock in-place,
  /// and writes an immutable audit log entry in [InventoryLogs].
  Future<CompoundingExecutionResult> compoundBatchAndDeductStock({
    required String formulaId,
    required String formulaName,
    required String batchNumber,
    required double targetBatchGrams,
    required Map<String, double> weighedGramsByMaterialId,
    int targetAgingDays = 14,
    String currencyCode = 'USD',
  }) async {
    final batchId = const Uuid().v4();
    final itemResults = <CompoundedBatchItemResult>[];
    double totalWeighed = 0.0;
    double totalCost = 0.0;
    int unpricedCount = 0;

    await _db.transaction(() async {
      // 1. Create Aging Batches record
      await _db.into(_db.agingBatches).insert(
            AgingBatchesCompanion.insert(
              id: batchId,
              batchNumber: batchNumber,
              name: '$formulaName Concentrate',
              sourceType: 'formula',
              sourceId: formulaId,
              stage: 'maturation',
              totalWeightGrams: targetBatchGrams,
              concentrationPercent: 100.0, // Concentrate
              startDate: DateTime.now(),
              targetAgingDays: Value(targetAgingDays),
            ),
          );

      // 2. Process stock deduction for each weighed material
      for (final entry in weighedGramsByMaterialId.entries) {
        final matId = entry.key;
        final weighedGrams = entry.value;
        if (!weighedGrams.isFinite || weighedGrams <= 0) continue;

        totalWeighed += weighedGrams;

        final material = await (_db.select(_db.materials)
              ..where((t) => t.id.equals(matId)))
            .getSingleOrNull();

        if (material != null) {
          if (!material.costPerGram.isFinite || material.costPerGram <= 0) {
            unpricedCount += 1;
          } else {
            totalCost += weighedGrams * material.costPerGram;
          }

          final prevStock = material.stockGrams;
          final remainingStock = prevStock - weighedGrams;

          // Update material stock
          await (_db.update(_db.materials)..where((t) => t.id.equals(matId))).write(
            MaterialsCompanion(
              stockGrams: Value(remainingStock),
            ),
          );

          // Write audit log in InventoryLogs
          await _db.into(_db.inventoryLogs).insert(
                InventoryLogsCompanion.insert(
                  id: const Uuid().v4(),
                  materialId: matId,
                  deltaGrams: -weighedGrams,
                  remainingStockGrams: remainingStock,
                  reason: 'compounding',
                  referenceBatchId: Value(batchId),
                ),
              );

          itemResults.add(
            CompoundedBatchItemResult(
              materialId: matId,
              materialName: material.name,
              weighedGrams: weighedGrams,
              previousStockGrams: prevStock,
              remainingStockGrams: remainingStock,
            ),
          );
        } else {
          unpricedCount += 1;
        }
      }

      if (totalCost > 0 && totalWeighed > 0) {
        await (_db.update(_db.agingBatches)
              ..where((t) => t.id.equals(batchId)))
            .write(
          AgingBatchesCompanion(
            snapshotTotalCost: Value(totalCost),
            snapshotCostPerGram: Value(totalCost / totalWeighed),
            snapshotCurrencyCode: Value(currencyCode),
            snapshotUnpricedCount: Value(unpricedCount),
          ),
        );
      }
    });

    return CompoundingExecutionResult(
      batchId: batchId,
      batchNumber: batchNumber,
      totalWeighedGrams: totalWeighed,
      itemResults: itemResults,
    );
  }
}

