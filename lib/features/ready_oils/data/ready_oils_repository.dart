import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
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

  Future<void> updateReadyOilPricingOverrides(
    String readyOilId,
    String? overridesJson,
  ) {
    return (_db.update(_db.readyOils)..where((t) => t.id.equals(readyOilId)))
        .write(
      ReadyOilsCompanion(
        pricingOverridesJson: Value(overridesJson),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteReadyOil(String id) {
    return (_db.delete(_db.readyOils)..where((t) => t.id.equals(id))).go();
  }

  /// Inserts a maceration batch with a cost snapshot and atomically deducts
  /// [oilGramsToDeduct] from [readyOilId] when provided.
  Future<void> startMacerationAndDeductStock({
    required AgingBatchesCompanion batch,
    String? readyOilId,
    double oilGramsToDeduct = 0.0,
    double? alcoholCostPerLiter,
    double alcoholDensity = 0.81,
    String currencyCode = 'USD',
  }) {
    return _db.transaction(() async {
      final oil = readyOilId != null
          ? await (_db.select(_db.readyOils)
                ..where((t) => t.id.equals(readyOilId)))
              .getSingleOrNull()
          : null;

      final overrides = PricingOverrides.tryParse(oil?.pricingOverridesJson);
      final rawAlcCostPerLiter =
          overrides?.customAlcoholCostPerLiter ?? alcoholCostPerLiter ?? 0.0;
      final effectiveAlcoholCostPerLiter =
          (rawAlcCostPerLiter.isFinite && rawAlcCostPerLiter > 0)
              ? rawAlcCostPerLiter
              : 0.0;
      final customDensity = overrides?.customAlcoholDensity;
      final effectiveAlcoholDensity = (customDensity != null &&
              customDensity.isFinite &&
              customDensity > 0)
          ? customDensity
          : (alcoholDensity.isFinite && alcoholDensity > 0
              ? alcoholDensity
              : 0.81);

      final totalBatchGrams =
          batch.totalWeightGrams.present ? batch.totalWeightGrams.value : 0.0;
      final concentrationPercent = batch.concentrationPercent.present
          ? batch.concentrationPercent.value
          : 0.0;
      final waterPercent =
          batch.waterPercent.present ? batch.waterPercent.value : 0.0;

      final oilGrams = totalBatchGrams * (concentrationPercent / 100.0);
      final waterGrams = totalBatchGrams * (waterPercent / 100.0);
      final alcoholGrams =
          math.max(0.0, totalBatchGrams - oilGrams - waterGrams);

      final alcoholCostPerGram =
          effectiveAlcoholCostPerLiter / (1000.0 * effectiveAlcoholDensity);
      final oilCost = (oil != null && oil.costPerGram.isFinite && oil.costPerGram > 0)
          ? oilGrams * oil.costPerGram
          : 0.0;
      final totalCost = oilCost + (alcoholGrams * alcoholCostPerGram);
      final unpricedCount = (oilGrams > 0 &&
              (oil == null || !oil.costPerGram.isFinite || oil.costPerGram <= 0))
          ? 1
          : 0;

      final batchToInsert = (totalCost > 0 && totalBatchGrams > 0)
          ? batch.copyWith(
              snapshotTotalCost: Value(totalCost),
              snapshotCostPerGram: Value(totalCost / totalBatchGrams),
              snapshotCurrencyCode: Value(currencyCode),
              snapshotUnpricedCount: Value(unpricedCount),
            )
          : batch.copyWith(
              snapshotTotalCost: const Value(null),
              snapshotCostPerGram: const Value(null),
              snapshotCurrencyCode: const Value(null),
              snapshotUnpricedCount: const Value(null),
            );

      await _db.into(_db.agingBatches).insert(batchToInsert);

      if (oil != null && oilGramsToDeduct > 0) {
        final nextStock =
            (oil.stockGrams - oilGramsToDeduct).clamp(0.0, double.infinity);
        await (_db.update(_db.readyOils)
              ..where((t) => t.id.equals(readyOilId!)))
            .write(ReadyOilsCompanion(stockGrams: Value(nextStock)));
      }
    });
  }
}
