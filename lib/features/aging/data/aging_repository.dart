import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/lab_notification_service.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

final agingRepositoryProvider = Provider<AgingRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AgingRepository(db);
});

final activeAgingBatchesStreamProvider =
    StreamProvider<List<AgingBatche>>((ref) {
  final repo = ref.watch(agingRepositoryProvider);
  return repo.watchActiveBatches();
});

class AgingRepository {
  final AppDatabase _db;
  AgingRepository(this._db);

  Stream<List<AgingBatche>> watchActiveBatches() {
    return (_db.select(_db.agingBatches)
          ..where((t) => t.status.equals('active'))
          ..orderBy([
            (t) => OrderingTerm(expression: t.startDate, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Stream<List<AgingEvaluation>> watchEvaluationsForBatch(String batchId) {
    return (_db.select(_db.agingEvaluations)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([
            (t) => OrderingTerm(
                expression: t.evaluationDate, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  Future<void> logEvaluation(AgingEvaluationsCompanion eval) {
    return _db.into(_db.agingEvaluations).insert(eval);
  }

  Future<void> updateAgingBatch(AgingBatchesCompanion batch) async {
    await _db.into(_db.agingBatches).insertOnConflictUpdate(batch);
    if (batch.id.present &&
        batch.name.present &&
        batch.startDate.present &&
        batch.targetAgingDays.present) {
      final readyAt = batch.startDate.value
          .add(Duration(days: batch.targetAgingDays.value));
      await LabNotificationService.instance.scheduleAgingReadyNotification(
        batchId: batch.id.value,
        batchTitle: batch.name.value,
        readyAt: readyAt,
      );
    }
  }

  Future<int> deleteAgingBatch(String id) async {
    await LabNotificationService.instance.cancelAgingNotification(id);
    return (_db.delete(_db.agingBatches)..where((t) => t.id.equals(id))).go();
  }

  Future<void> completeAgingBatch(String id) async {
    await LabNotificationService.instance.cancelAgingNotification(id);
    await (_db.update(_db.agingBatches)..where((t) => t.id.equals(id)))
        .write(const AgingBatchesCompanion(status: Value('completed')));
  }
}
