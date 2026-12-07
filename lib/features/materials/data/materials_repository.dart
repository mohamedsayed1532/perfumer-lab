import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:perfumery_lab/core/database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final materialsRepositoryProvider = Provider<MaterialsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return MaterialsRepository(db);
});

final materialsStreamProvider = StreamProvider<List<Material>>((ref) {
  final repo = ref.watch(materialsRepositoryProvider);
  return repo.watchAllMaterials();
});

class MaterialsRepository {
  final AppDatabase _db;
  MaterialsRepository(this._db);

  Stream<List<Material>> watchAllMaterials() {
    return (_db.select(_db.materials)
          ..orderBy([
            (t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)
          ]))
        .watch();
  }

  Future<Material?> getMaterialById(String id) {
    return (_db.select(_db.materials)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> createOrUpdateMaterial(MaterialsCompanion material) {
    return _db.into(_db.materials).insertOnConflictUpdate(material);
  }

  Future<int> deleteMaterial(String id) {
    return _db.transaction(() async {
      await (_db.delete(_db.formulaItems)
            ..where((t) => t.materialId.equals(id)))
          .go();
      await (_db.delete(_db.inventoryLogs)
            ..where((t) => t.materialId.equals(id)))
          .go();
      return (_db.delete(_db.materials)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Creates (or tops up) a diluted bottle from [source], deducting [sourceGrams]
  /// from [source.stockGrams] and crediting [batchGrams] to the diluted bottle.
  Future<({String dilutedId, double sourceUsedGrams, double solventGrams})>
      createDilutionFromMaterial({
    required Material source,
    required double targetConcentrationPercent,
    required double batchGrams,
    required String solvent,
    double solventCostPerGram = 0.0,
  }) async {
    final safeTarget = targetConcentrationPercent.clamp(0.1, source.dilutionPercent);
    final sourceUsed = (safeTarget / source.dilutionPercent) * batchGrams;
    final solventGrams = (batchGrams - sourceUsed).clamp(0.0, batchGrams);
    final concLabel = safeTarget % 1 == 0
        ? safeTarget.toStringAsFixed(0)
        : safeTarget.toStringAsFixed(1);
    final dilutedName = '${source.name} $concLabel% ($solvent)';
    final unitCost = batchGrams > 0
        ? ((sourceUsed * source.costPerGram) +
                (solventGrams * solventCostPerGram)) /
            batchGrams
        : 0.0;

    final dilutedId = await _db.transaction(() async {
      final newSourceStock =
          (source.stockGrams - sourceUsed).clamp(0.0, double.infinity);
      await (_db.update(_db.materials)..where((t) => t.id.equals(source.id)))
          .write(
        MaterialsCompanion(
          stockGrams: Value(newSourceStock),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final existing = await (_db.select(_db.materials)
            ..where((t) => t.name.equals(dilutedName)))
          .getSingleOrNull();
      if (existing != null) {
        await (_db.update(_db.materials)
              ..where((t) => t.id.equals(existing.id)))
            .write(
          MaterialsCompanion(
            stockGrams: Value(existing.stockGrams + batchGrams),
            costPerGram: Value(unitCost > 0 ? unitCost : existing.costPerGram),
            updatedAt: Value(DateTime.now()),
          ),
        );
        return existing.id;
      }

      final newId = const Uuid().v4();
      await _db.into(_db.materials).insert(
            MaterialsCompanion.insert(
              id: newId,
              name: dilutedName,
              casNumber: Value(source.casNumber),
              botanicalName: Value(source.botanicalName),
              pyramidNote: Value(source.pyramidNote),
              categoriesJson: Value(source.categoriesJson),
              odorProfilesJson: Value(source.odorProfilesJson),
              density: Value(source.density),
              dilutionPercent: Value(safeTarget),
              defaultSolvent: Value(solvent),
              intensity: Value(source.intensity),
              idealMaxPercent: Value(source.idealMaxPercent),
              stockGrams: Value(batchGrams),
              costPerGram: Value(unitCost),
            ),
          );
      return newId;
    });

    return (
      dilutedId: dilutedId,
      sourceUsedGrams: sourceUsed,
      solventGrams: solventGrams,
    );
  }
}
