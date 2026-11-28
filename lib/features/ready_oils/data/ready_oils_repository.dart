import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

final readyOilsRepositoryProvider = Provider<ReadyOilsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return ReadyOilsRepository(db);
});

final readyOilsStreamProvider = StreamProvider<List<ReadyOil>>((ref) {
  final repo = ref.watch(readyOilsRepositoryProvider);
  return repo.watchAllReadyOils();
});

class ReadyOilsRepository {
  final AppDatabase _db;
  ReadyOilsRepository(this._db);

  Stream<List<ReadyOil>> watchAllReadyOils() {
    return (_db.select(_db.readyOils)
          ..orderBy([
            (t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)
          ]))
        .watch();
  }

  Future<void> createOrUpdateReadyOil(ReadyOilsCompanion oil) {
    return _db.into(_db.readyOils).insertOnConflictUpdate(oil);
  }

  Future<int> deleteReadyOil(String id) {
    return (_db.delete(_db.readyOils)..where((t) => t.id.equals(id))).go();
  }

  /// Inserts a maceration batch and atomically deducts [oilGramsToDeduct]
  /// from [readyOilId] when provided.
  Future<void> startMacerationAndDeductStock({
    required AgingBatchesCompanion batch,
    String? readyOilId,
    double oilGramsToDeduct = 0.0,
  }) {
    return _db.transaction(() async {
      await _db.into(_db.agingBatches).insert(batch);
      if (readyOilId != null && oilGramsToDeduct > 0) {
        final oil = await (_db.select(_db.readyOils)
              ..where((t) => t.id.equals(readyOilId)))
            .getSingleOrNull();
        if (oil != null) {
          final nextStock =
              (oil.stockGrams - oilGramsToDeduct).clamp(0.0, double.infinity);
          await (_db.update(_db.readyOils)
                ..where((t) => t.id.equals(readyOilId)))
              .write(ReadyOilsCompanion(stockGrams: Value(nextStock)));
        }
      }
    });
  }
}
