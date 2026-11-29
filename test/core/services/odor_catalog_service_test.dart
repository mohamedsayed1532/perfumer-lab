import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/features/materials/presentation/widgets/odor_categories_manager_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/widgets/odor_profile_picker_sheet.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _TestActiveOdorNotifier extends ActiveOdorFamiliesNotifier {
  final List<OdorFamily> initial;
  _TestActiveOdorNotifier(this.initial);

  @override
  List<OdorFamily> build() => initial;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All 6 EN/AR preset odor taxonomies load cleanly from assets', () async {
    for (final src in OdorTaxonomySource.values) {
      final enContainer = ProviderContainer();
      addTearDown(enContainer.dispose);
      final enFamilies = await enContainer.read(
        odorTaxonomyFamiliesProvider((source: src, localeCode: 'en')).future,
      );
      expect(enFamilies, isNotEmpty);

      final arContainer = ProviderContainer();
      addTearDown(arContainer.dispose);
      final arFamilies = await arContainer.read(
        odorTaxonomyFamiliesProvider((source: src, localeCode: 'ar')).future,
      );
      expect(arFamilies.length, enFamilies.length);
    }
  });

  test('ActiveOdorFamiliesNotifier starts empty and supports custom JSON + CRUD',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Starts empty — no preset forced on the user
    expect(container.read(activeOdorFamiliesProvider), isEmpty);

    // User uploads their own JSON list
    const userJson = '''
    [
      {
        "name": "Solvent",
        "description": "Custom solvent group",
        "orderValue": 1,
        "color": "#E1DFDF",
        "odorProfiles": [
          {"name": "Etheric Solvent", "description": "Volatile"}
        ]
      }
    ]
    ''';
    final stats = await container
        .read(activeOdorFamiliesProvider.notifier)
        .replaceFromJsonString(userJson);
    expect(stats.categories, 1);
    expect(stats.profiles, 1);

    // User adds a secondary sub-profile under Solvent and a new primary family
    await container
        .read(activeOdorFamiliesProvider.notifier)
        .addSecondaryProfile(
          parentFamilyName: 'Solvent',
          parentColorHex: '#E1DFDF',
          name: 'Odorless Carrier',
          colorHex: '#3B82F6',
        );
    await container
        .read(activeOdorFamiliesProvider.notifier)
        .addPrimaryFamily(name: 'My Oud', colorHex: '#92400E');

    final list = container.read(activeOdorFamiliesProvider);
    expect(list.length, 2);
    expect(list[0].odorProfiles.map((e) => e.name),
        ['Etheric Solvent', 'Odorless Carrier']);
    expect(list[1].name, 'My Oud');

    // User edits & deletes
    await container
        .read(activeOdorFamiliesProvider.notifier)
        .updatePrimaryFamily(
          originalName: 'My Oud',
          newName: 'Smoky Oud',
          colorHex: '#AB6A18',
        );
    expect(container.read(activeOdorFamiliesProvider)[1].name, 'Smoky Oud');

    await container
        .read(activeOdorFamiliesProvider.notifier)
        .deletePrimaryFamily('Solvent');
    expect(container.read(activeOdorFamiliesProvider).length, 1);
  });

  test('MaterialOdorSelection round-trips and computeFormulaOdorBreakdown normalizes weights',
      () {
    final encoded1 = MaterialOdorSelection.encodeList(const [
      MaterialOdorSelection(
        family: 'Citrus',
        colorHex: '#E3BF23',
        profiles: ['Bergamot'],
      ),
    ]);
    final encoded2 = MaterialOdorSelection.encodeList(const [
      MaterialOdorSelection(
        family: 'Ambery',
        colorHex: '#AB6A18',
        profiles: ['Ambergris'],
      ),
    ]);

    final breakdown = computeFormulaOdorBreakdown([
      (partsPerThousand: 250.0, odorProfilesJson: encoded1),
      (partsPerThousand: 750.0, odorProfilesJson: encoded2),
      (partsPerThousand: 100.0, odorProfilesJson: '[]'),
    ]);
    expect(breakdown.length, 2);
    expect(breakdown[0].family, 'Ambery');
    expect(breakdown[0].weightPercent, closeTo(75.0, 0.01));
    expect(breakdown[1].family, 'Citrus');
    expect(breakdown[1].weightPercent, closeTo(25.0, 0.01));
  });

  testWidgets(
      'OdorProfilePickerSheet shows empty state first, and opens Add Custom & Import sheets',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOdorFamiliesProvider
              .overrideWith(() => _TestActiveOdorNotifier(const [])),
        ],
        child: const CupertinoApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            DefaultCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: OdorProfilePickerSheet(initialSelections: []),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    // Empty workspace, not forced into Givaudan/PerfumersWorld/Scentree
    expect(find.text('No Odor Categories Yet'), findsOneWidget);
    expect(find.text('Upload JSON / Presets'), findsOneWidget);

    await tester.tap(find.text('Upload JSON / Presets'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Upload Odor Classification Data'), findsOneWidget);
    expect(find.text('Givaudan'), findsOneWidget);
    expect(find.text('Perfumers World'), findsOneWidget);
    expect(find.text('Scentree'), findsOneWidget);
    expect(find.text('Disclaimer'), findsOneWidget);
  });

  testWidgets(
      'OdorCategoriesManagerSheet renders 4 summary stat cards and family actions',
      (WidgetTester tester) async {
    const sampleFamilies = [
      OdorFamily(
        name: 'Solvent',
        description: 'Solvents used in perfumery',
        orderValue: 1,
        colorHex: '#E1DFDF',
        odorProfiles: [OdorFacet(name: 'Etheric Solvent')],
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeOdorFamiliesProvider
              .overrideWith(() => _TestActiveOdorNotifier(sampleFamilies)),
        ],
        child: const CupertinoApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            DefaultCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: OdorCategoriesManagerSheet(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Total Categories'), findsOneWidget);
    expect(find.text('Total Odor Profiles'), findsOneWidget);
    expect(find.text('Linked Materials'), findsOneWidget);
    expect(find.text('Latest Category'), findsOneWidget);
    expect(find.text('Solvent'), findsWidgets);
  });
}
