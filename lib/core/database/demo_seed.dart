import 'package:drift/drift.dart';
import 'package:perfumery_lab/core/database/app_database.dart';

/// Seeds fictional sample data ONLY when `--dart-define=DEMO_SEED=true` is set
/// and the database is empty (for clean demo / screenshot builds).
Future<void> seedDemoDataIfEmpty(AppDatabase db) async {
  final existing = await db.select(db.formulas).get();
  if (existing.isNotEmpty) return;

  final materials = [
    MaterialsCompanion.insert(
      id: 'demo_m1',
      name: 'Bergamot Reggio FCF',
      casNumber: const Value('8007-75-8'),
      pyramidNote: const Value('top'),
      categoriesJson: const Value('["Natural"]'),
      odorProfilesJson:
          const Value('[{"family":"CITRUS","profile":"Bergamot"}]'),
      density: const Value(0.88),
      dilutionPercent: const Value(100.0),
      stockGrams: const Value(120.0),
      costPerGram: const Value(0.45),
      idealMaxPercent: const Value(0.4),
    ),
    MaterialsCompanion.insert(
      id: 'demo_m2',
      name: 'Hedione HC',
      casNumber: const Value('24851-98-7'),
      pyramidNote: const Value('heart'),
      categoriesJson: const Value('["Synthetic"]'),
      odorProfilesJson:
          const Value('[{"family":"FLORAL","profile":"Jasmine"}]'),
      density: const Value(0.96),
      dilutionPercent: const Value(100.0),
      stockGrams: const Value(250.0),
      costPerGram: const Value(0.18),
    ),
    MaterialsCompanion.insert(
      id: 'demo_m3',
      name: 'Iso E Super',
      casNumber: const Value('54464-57-2'),
      pyramidNote: const Value('base'),
      categoriesJson: const Value('["Synthetic"]'),
      odorProfilesJson:
          const Value('[{"family":"WOOD","profile":"Cedarwood"}]'),
      density: const Value(0.964),
      dilutionPercent: const Value(100.0),
      stockGrams: const Value(400.0),
      costPerGram: const Value(0.14),
    ),
    MaterialsCompanion.insert(
      id: 'demo_m4',
      name: 'Ambroxan',
      casNumber: const Value('6790-58-5'),
      pyramidNote: const Value('base'),
      categoriesJson: const Value('["Synthetic"]'),
      odorProfilesJson:
          const Value('[{"family":"AMBER","profile":"Ambergris"}]'),
      density: const Value(0.98),
      dilutionPercent: const Value(100.0),
      stockGrams: const Value(35.0),
      costPerGram: const Value(1.85),
    ),
    MaterialsCompanion.insert(
      id: 'demo_m5',
      name: 'Sandalwood Mysore',
      casNumber: const Value('8006-87-9'),
      pyramidNote: const Value('base'),
      categoriesJson: const Value('["Natural"]'),
      odorProfilesJson:
          const Value('[{"family":"WOOD","profile":"Sandalwood"}]'),
      density: const Value(0.97),
      dilutionPercent: const Value(100.0),
      stockGrams: const Value(8.5),
      costPerGram: const Value(3.20),
    ),
  ];

  for (final m in materials) {
    await db.into(db.materials).insert(m);
  }

  await db.into(db.formulas).insert(
        FormulasCompanion.insert(
          id: 'demo_f1',
          name: 'Nocturne Bergamot',
          version: const Value('v1.2'),
          targetConcentrationPercent: const Value(18.0),
        ),
      );
  await db.into(db.formulas).insert(
        FormulasCompanion.insert(
          id: 'demo_f2',
          name: 'Velvet Santal',
          version: const Value('v2.1'),
          targetConcentrationPercent: const Value(100.0),
        ),
      );
  await db.into(db.formulas).insert(
        FormulasCompanion.insert(
          id: 'demo_f3',
          name: 'Linen & Neroli',
          version: const Value('v1.0'),
          targetConcentrationPercent: const Value(12.0),
        ),
      );

  for (final i in [
    ('df1_1', 'demo_f1', 'demo_m1', 180.0),
    ('df1_2', 'demo_f1', 'demo_m2', 260.0),
    ('df1_3', 'demo_f1', 'demo_m3', 380.0),
    ('df1_4', 'demo_f1', 'demo_m4', 100.0),
    ('df1_5', 'demo_f1', 'demo_m5', 80.0),
    ('df2_1', 'demo_f2', 'demo_m5', 650.0),
    ('df2_2', 'demo_f2', 'demo_m4', 335.0),
  ]) {
    await db.into(db.formulaItems).insert(
          FormulaItemsCompanion.insert(
            id: i.$1,
            formulaId: i.$2,
            materialId: i.$3,
            partsPerThousand: i.$4,
          ),
        );
  }

  await db.into(db.readyOils).insert(
        ReadyOilsCompanion.insert(
          id: 'demo_ro1',
          name: 'Amber Nocturne FO',
          supplier: const Value('Atelier Demo Supply'),
          stockGrams: const Value(150.0),
          costPerGram: const Value(0.32),
        ),
      );
  await db.into(db.readyOils).insert(
        ReadyOilsCompanion.insert(
          id: 'demo_ro2',
          name: 'White Tea & Fig FO',
          supplier: const Value('Botanical Demo Lab'),
          stockGrams: const Value(85.0),
          costPerGram: const Value(0.28),
        ),
      );

  await db.into(db.agingBatches).insert(
        AgingBatchesCompanion.insert(
          id: 'demo_ab1',
          batchNumber: 'MAC-2026-104',
          name: 'Nocturne Bergamot · 18% EdP',
          sourceType: 'formula',
          sourceId: 'demo_f1',
          stage: 'maceration',
          totalWeightGrams: 50.0,
          concentrationPercent: 18.0,
          startDate: DateTime.now().subtract(const Duration(days: 12)),
          targetAgingDays: const Value(30),
        ),
      );
  await db.into(db.agingBatches).insert(
        AgingBatchesCompanion.insert(
          id: 'demo_ab2',
          batchNumber: 'MAT-2026-209',
          name: 'Velvet Santal · Concentrate',
          sourceType: 'formula',
          sourceId: 'demo_f2',
          stage: 'maturation',
          totalWeightGrams: 30.0,
          concentrationPercent: 100.0,
          startDate: DateTime.now().subtract(const Duration(days: 6)),
          targetAgingDays: const Value(14),
        ),
      );
}
