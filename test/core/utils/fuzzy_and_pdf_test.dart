import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/utils/fuzzy_search.dart';
import 'package:perfumery_lab/features/formulas/data/formula_pdf_exporter.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';

void main() {
  test('fuzzyFilter prioritizes exact matches and catches typos', () {
    final items = ['Ethyl Maltol', 'Iso E Super', 'Ambroxan', 'Bergamot Oil'];

    final exact = fuzzyFilter<String>(
      items: items,
      query: 'maltol',
      getters: [(s) => s],
    );
    expect(exact, ['Ethyl Maltol']);

    final typo = fuzzyFilter<String>(
      items: items,
      query: 'Ambroxn',
      getters: [(s) => s],
    );
    expect(typo, contains('Ambroxan'));
  });

  test('FormulaPdfExporter generates valid PDF bytes for Latin and Arabic', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final now = DateTime(2026, 12, 4);
    final formula = Formula(
      id: 'f1',
      name: 'عود ملكي — Royal Oud',
      version: '1.0',
      description: 'Warm amber',
      targetConcentrationPercent: 18.0,
      createdAt: now,
      updatedAt: now,
    );
    final material = Material(
      id: 'm1',
      name: 'مسك أبيض (Ethyl Maltol)',
      casNumber: '4940-11-8',
      pyramidNote: 'top',
      categoriesJson: '["Synthetic"]',
      dilutionPercent: 100.0,
      stockGrams: 50.0,
      costPerGram: 2.0,
      intensity: 3,
      idealMaxPercent: 5.0,
      odorProfilesJson: '[]',
      hazardPictogramsJson: '[]',
      createdAt: now,
      updatedAt: now,
    );
    final item = FormulaItem(
      id: 'i1',
      formulaId: 'f1',
      materialId: 'm1',
      partsPerThousand: 15.0,
      specifiedDilutionPercent: 100.0,
    );

    final bytes = await FormulaPdfExporter.buildFormulaPdfBytes(
      FormulaWithMaterials(
        formula: formula,
        items: [FormulaItemWithMaterial(item: item, material: material)],
      ),
    );

    expect(bytes.length, greaterThan(500));
    // PDF files start with "%PDF-"
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
