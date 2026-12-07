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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createPerformanceIndexes();
        },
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
          if (from < 4) {
            await _createPerformanceIndexes();
          }
        },
        beforeOpen: (details) async {
          // Set busy_timeout first so concurrent opens wait before WAL mode switch.
          await customStatement('PRAGMA busy_timeout = 5000;');
          await customStatement('PRAGMA journal_mode = WAL;');
          await customStatement('PRAGMA synchronous = FULL;');
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createPerformanceIndexes() async {
    const indexes = <({String name, String table, String column})>[
      (
        name: 'idx_formula_items_formula_id',
        table: 'formula_items',
        column: 'formula_id',
      ),
      (
        name: 'idx_formula_items_material_id',
        table: 'formula_items',
        column: 'material_id',
      ),
      (
        name: 'idx_aging_evaluations_batch_id',
        table: 'aging_evaluations',
        column: 'batch_id',
      ),
      (
        name: 'idx_aging_batches_status',
        table: 'aging_batches',
        column: 'status',
      ),
      (
        name: 'idx_inventory_logs_material_id',
        table: 'inventory_logs',
        column: 'material_id',
      ),
    ];

    for (final idx in indexes) {
      final row = await customSelect(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
        variables: [Variable.withString(idx.table)],
      ).getSingleOrNull();
      if (row != null) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS ${idx.name} ON ${idx.table}(${idx.column});',
        );
      }
    }
  }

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
