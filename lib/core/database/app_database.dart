import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/materials_table.dart';
import 'tables/ready_oils_table.dart';
import 'tables/formulas_table.dart';
import 'tables/aging_tables.dart';
import 'tables/inventory_logs_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Materials,
  ReadyOils,
  Formulas,
  FormulaItems,
  AgingBatches,
  AgingEvaluations,
  InventoryLogs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(inventoryLogs);
          }
          if (from < 3) {
            await _addColumnIfMissing(
                m, formulas, formulas.pricingOverridesJson);
            await _addColumnIfMissing(
                m, formulas, formulas.snapshotCostPerGram);
            await _addColumnIfMissing(m, formulas, formulas.snapshotSavedAt);
            await _addColumnIfMissing(
                m, readyOils, readyOils.pricingOverridesJson);
            await _addColumnIfMissing(
                m, agingBatches, agingBatches.snapshotTotalCost);
            await _addColumnIfMissing(
                m, agingBatches, agingBatches.snapshotCostPerGram);
            await _addColumnIfMissing(
                m, agingBatches, agingBatches.snapshotCurrencyCode);
            await _addColumnIfMissing(
                m, agingBatches, agingBatches.snapshotUnpricedCount);
          }
        },
      );

  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final cols = await customSelect(
      'PRAGMA table_info("${table.actualTableName}")',
    ).get();
    final exists = cols.any((row) => row.read<String>('name') == column.name);
    if (!exists) {
      await m.addColumn(table, column);
    }
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'perfumery_lab_db',
      native: const DriftNativeOptions(
        shareAcrossIsolates: true,
      ),
    );
  }
}
