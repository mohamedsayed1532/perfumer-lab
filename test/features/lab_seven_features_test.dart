import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/formula_text_parser.dart';
import 'package:perfumery_lab/core/services/maceration_calculator.dart';
import 'package:perfumery_lab/core/services/stability_advisor_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

void main() {
  test('MacerationCalculator calculates exact gram-by-gram weights (w/w%)',
      () {
    final res = MacerationCalculator.calculate(
      oilGrams: 18.4,
      targetConcentrationPercent: 20.0,
      waterPercent: 5.0,
    );
    expect(res.totalBatchGrams, closeTo(92.0, 0.001));
    expect(res.waterGrams, closeTo(4.6, 0.001));
    expect(res.alcoholGrams, closeTo(69.0, 0.001));
  });

  test('FormulaTextParser extracts dilutions and fuzzy matches catalog', () {
    final now = DateTime(2026, 12, 4);
    final catalog = [
      Material(
        id: 'm1',
        name: 'Bergamot Oil',
        casNumber: '8007-75-8',
        pyramidNote: 'top',
        categoriesJson: '["Natural"]',
        dilutionPercent: 100,
        stockGrams: 50,
        costPerGram: 1,
        intensity: 3,
        odorProfilesJson: '[]',
        hazardPictogramsJson: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      Material(
        id: 'm2',
        name: 'Ambroxan',
        casNumber: '6790-58-5',
        pyramidNote: 'base',
        categoriesJson: '["Synthetic"]',
        dilutionPercent: 100,
        stockGrams: 20,
        costPerGram: 3,
        intensity: 4,
        odorProfilesJson: '[]',
        hazardPictogramsJson: '[]',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final parsed = FormulaTextParser.parseLines(
      'Bergamot 120\nAmbroxan 10%: 45.5 g',
      catalog,
    );
    expect(parsed, hasLength(2));
    expect(parsed[0].matchedMaterial?.id, 'm1');
    expect(parsed[0].amount, 120.0);
    expect(parsed[1].matchedMaterial?.id, 'm2');
    expect(parsed[1].dilutionPercent, 10.0);
    expect(parsed[1].amount, 45.5);
  });

  test('StabilityAdvisorService detects Schiff base discoloration risk', () {
    final now = DateTime(2026, 12, 4);
    Material mat(String id, String name) => Material(
          id: id,
          name: name,
          pyramidNote: 'heart',
          categoriesJson: '[]',
          dilutionPercent: 100,
          stockGrams: 10,
          costPerGram: 1,
          intensity: 3,
          odorProfilesJson: '[]',
          hazardPictogramsJson: '[]',
          createdAt: now,
          updatedAt: now,
        );

    final warnings = StabilityAdvisorService.evaluate(
      [
        FormulaItemWithMaterial(
          item: const FormulaItem(
            id: 'i1',
            formulaId: 'f1',
            materialId: 'm1',
            partsPerThousand: 50,
            specifiedDilutionPercent: 100,
          ),
          material: mat('m1', 'Vanillin'),
        ),
        FormulaItemWithMaterial(
          item: const FormulaItem(
            id: 'i2',
            formulaId: 'f1',
            materialId: 'm2',
            partsPerThousand: 20,
            specifiedDilutionPercent: 100,
          ),
          material: mat('m2', 'Methyl Anthranilate'),
        ),
      ],
      targetConcentrationPercent: 20,
    );
    expect(warnings.any((w) => w.isHighRisk), isTrue);
  });

  test('Dilution Maker, Normalize 1000 ppt, and Explode Accord work atomically',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final matRepo = MaterialsRepository(db);
    final formRepo = FormulasRepository(db);

    await matRepo.createOrUpdateMaterial(
      MaterialsCompanion.insert(
        id: 'neat1',
        name: 'Ambroxan',
        stockGrams: const Value(20.0),
        dilutionPercent: const Value(100.0),
        costPerGram: const Value(4.0),
      ),
    );
    final neat = (await matRepo.getMaterialById('neat1'))!;

    final dil = await matRepo.createDilutionFromMaterial(
      source: neat,
      targetConcentrationPercent: 10.0,
      batchGrams: 10.0,
      solvent: 'DPG',
      solventCostPerGram: 0.1,
    );
    expect(dil.sourceUsedGrams, closeTo(1.0, 0.001));
    expect(dil.solventGrams, closeTo(9.0, 0.001));
    expect((await matRepo.getMaterialById('neat1'))!.stockGrams,
        closeTo(19.0, 0.001));
    final dilutedMat = (await matRepo.getMaterialById(dil.dilutedId))!;
    expect(dilutedMat.stockGrams, closeTo(10.0, 0.001));
    expect(dilutedMat.dilutionPercent, closeTo(10.0, 0.001));

    await formRepo.createFormula(
      FormulasCompanion.insert(id: 'f1', name: 'Test Formula'),
    );
    await formRepo.addFormulaItemsBatch('f1', [
      (materialId: 'neat1', ppt: 200, dilutionPercent: 100, notes: null),
      (materialId: dil.dilutedId, ppt: 300, dilutionPercent: 10, notes: null),
    ]);
    await formRepo.normalizeFormulaTo1000('f1');
    final norm = await formRepo.watchFormulaWithItems('f1').first;
    expect(norm!.totalPpt, closeTo(1000.0, 0.05));

    // Explode the second item into two raw parts
    final accordRow =
        norm.items.firstWhere((e) => e.material.id == dil.dilutedId);
    await formRepo.explodeAccordInFormula(
      formulaId: 'f1',
      accordItemId: accordRow.item.id,
      parts: [
        (materialId: 'neat1', ppt: 100, dilutionPercent: 100),
        (materialId: 'neat1', ppt: 500, dilutionPercent: 100),
      ],
    );
    final exploded = await formRepo.watchFormulaWithItems('f1').first;
    expect(exploded!.items.length, 3);
  });
}
