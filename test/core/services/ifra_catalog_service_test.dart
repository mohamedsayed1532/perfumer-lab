import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/ifra_safety_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('IfraCatalogData loads all 263 official IFRA standards and 302 NCS extracts', () async {
    final catalog = await IfraCatalogData.loadFromAssets();

    expect(catalog.standards.length, 263);
    expect(catalog.ncsEntries.length, 302);

    // Verify Isoeugenol (CAS 97-54-1) Cat 4 limit (0.11%)
    final isoeugenol = catalog.findStandardForMaterial(
      casNumber: '97-54-1',
      name: 'Isoeugenol',
    );
    expect(isoeugenol, isNotNull);
    expect(isoeugenol!.numericLimitFor('Cat 4'), 0.11);
    expect(isoeugenol.categories.length, 18);

    // Verify Geraniol (CAS 106-24-1) Cat 4 limit (4.7%)
    final geraniol = catalog.findStandardForMaterial(
      casNumber: '106-24-1',
      name: 'Geraniol',
    );
    expect(geraniol, isNotNull);
    expect(geraniol!.numericLimitFor('Cat 4'), 4.7);

    // Verify Alantroot oil (CAS 97676-35-2) is pure PROHIBITION
    final alantroot = catalog.findStandardForMaterial(casNumber: '97676-35-2');
    expect(alantroot, isNotNull);
    expect(alantroot!.type, 'PROHIBITION');
    expect(alantroot.numericLimitFor('Cat 4'), 0.0);

    // Verify prohibited ingredient flags violation in IfraSafetyService
    const safety = IfraSafetyService();
    final eval = safety.evaluateFormulaSafety(
      targetConcentrationPercent: 20.0,
      items: [
        const FormulaItemSafetyInput(
          id: '1',
          name: 'Lyral',
          partsPerThousand: 5.0,
          idealMaxPercent: 0.0,
          isProhibited: true,
        ),
      ],
    );
    expect(eval.isCompliant, isFalse);
    expect(eval.violations.first.isProhibited, isTrue);

    // Verify Natural Complex Substance lookup (Balm oil / Bergamot)
    final balm = catalog.findNcsForMaterial(casNumber: '8014-71-9');
    expect(balm, isNotNull);
    expect(balm!.constituents, isNotEmpty);
    expect(catalog.hasPrecomputedIndex, isTrue);
  });

  test('IfraCatalogData matches by CAS with asterisk suffix, exact synonym, and substring consistently', () {
    const stdJson =
        '[{"key":"k1","name":"Citral","cas":["5392-40-5*"],"synonyms":["Geranial / Neral"],"type":"RESTRICTION","categories":{"Cat 4":"0.6"}}]';
    const ncsJson =
        '[{"name":"Bergamot oil expressed","cas":["8007-75-8*"],"type":"RESTRICTION","categories":{"Cat 4":"0.4"}}]';
    final parsed = IfraCatalogData.parseFromStrings(stdJson, ncsJson);

    expect(parsed.hasPrecomputedIndex, isTrue);
    expect(parsed.findStandardForMaterial(casNumber: '5392-40-5')?.key, 'k1');
    expect(parsed.findStandardForMaterial(casNumber: '5392-40-5*')?.key, 'k1');
    expect(
      parsed.findStandardForMaterial(name: 'Geranial / Neral 10%')?.key,
      'k1',
    );
    expect(parsed.findStandardForMaterial(name: 'citral')?.key, 'k1');
    expect(parsed.findStandardForMaterial(name: 'Citral extra')?.key, 'k1');
    expect(parsed.findStandardForMaterial(name: 'Citr'), isNull);
    expect(
      parsed.findNcsForMaterial(casNumber: '8007-75-8')?.name,
      'Bergamot oil expressed',
    );
    expect(
      parsed.findNcsForMaterial(name: 'Bergamot oil')?.name,
      'Bergamot oil expressed',
    );
    expect(parsed.findNcsForMaterial(name: 'Berg'), isNull);
  });

  test('const IfraCatalogData maintains lookup parity with pre-indexed parseFromStrings', () {
    const std1 = IfraStandard(
      key: 'k1',
      amendment: '51',
      lastPub: '2023',
      deadlineExisting: '',
      deadlineNew: '',
      name: 'Citral',
      cas: ['5392-40-5*'],
      casComment: '',
      synonyms: ['Geranial / Neral'],
      type: 'RESTRICTION',
      endpoint: '',
      contributions: '',
      notes: '',
      categories: {'Cat 4': 0.6},
    );
    const std2 = IfraStandard(
      key: 'k2',
      amendment: '51',
      lastPub: '2023',
      deadlineExisting: '',
      deadlineNew: '',
      name: 'Citral extra',
      cas: ['5392-40-5', '123-45-6'],
      casComment: '',
      synonyms: ['Geranial / Neral'],
      type: 'RESTRICTION',
      endpoint: '',
      contributions: '',
      notes: '',
      categories: {'Cat 4': 0.8},
    );
    const ncs1 = IfraNcsEntry(
      name: 'Bergamot oil expressed',
      botanical: 'Citrus bergamia',
      isoCategory: '',
      cas: ['8007-75-8*'],
      amendment: '51',
      constituents: [],
    );
    const ncs2 = IfraNcsEntry(
      name: 'Bergamot oil',
      botanical: 'Citrus bergamia',
      isoCategory: '',
      cas: ['8007-75-8'],
      amendment: '51',
      constituents: [],
    );

    const unindexed = IfraCatalogData(
      standards: [std1, std2],
      ncsEntries: [ncs1, ncs2],
    );
    expect(unindexed.hasPrecomputedIndex, isFalse);

    const stdJson = '''[
      {"key":"k1","name":"Citral","cas":["5392-40-5*"],"synonyms":["Geranial / Neral"],"type":"RESTRICTION","categories":{"Cat 4":0.6}},
      {"key":"k2","name":"Citral extra","cas":["5392-40-5","123-45-6"],"synonyms":["Geranial / Neral"],"type":"RESTRICTION","categories":{"Cat 4":0.8}}
    ]''';
    const ncsJson = '''[
      {"name":"Bergamot oil expressed","botanical":"Citrus bergamia","cas":["8007-75-8*"],"amendment":"51","constituents":[]},
      {"name":"Bergamot oil","botanical":"Citrus bergamia","cas":["8007-75-8"],"amendment":"51","constituents":[]}
    ]''';
    final indexed = IfraCatalogData.parseFromStrings(stdJson, ncsJson);
    expect(indexed.hasPrecomputedIndex, isTrue);

    final stdQueries = <(String?, String?)>[
      ('5392-40-5', null),
      ('5392-40-5*', null),
      ('123-45-6', null),
      ('999-99-9', 'Geranial / Neral 10%'),
      (null, 'citral'),
      (null, 'Citral extra'),
      (null, 'Citral purified 5%'),
      (null, 'Citr'),
      (null, '   '),
      (null, null),
    ];
    for (final (cas, name) in stdQueries) {
      expect(
        indexed.findStandardForMaterial(casNumber: cas, name: name)?.key,
        unindexed.findStandardForMaterial(casNumber: cas, name: name)?.key,
        reason: 'Standard mismatch for cas=$cas name=$name',
      );
    }

    final ncsQueries = <(String?, String?)>[
      ('8007-75-8', null),
      ('8007-75-8*', null),
      ('999-99-9', 'Bergamot oil'),
      (null, 'Bergamot oil 10%'),
      (null, 'Bergamot oil expressed'),
      (null, 'Bergamot'),
      (null, 'Berg'),
      (null, null),
    ];
    for (final (cas, name) in ncsQueries) {
      expect(
        indexed.findNcsForMaterial(casNumber: cas, name: name)?.name,
        unindexed.findNcsForMaterial(casNumber: cas, name: name)?.name,
        reason: 'NCS mismatch for cas=$cas name=$name',
      );
    }
    // Exact NCS match takes precedence over substring match on earlier entry.
    expect(
      indexed.findNcsForMaterial(name: 'Bergamot oil')?.name,
      'Bergamot oil',
    );
  });
}
