import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/lab_ocr_service.dart';
import 'package:perfumery_lab/features/formulas/presentation/smart_paste_screen.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/materials/presentation/create_material_sheet.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

class _CupertinoUiTestDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoUiTestDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_CupertinoUiTestDelegate old) => false;
}

Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  testWidgets('SmartPasteScreen scans formula photo and parses lines',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeOcr = LabOcrService(
      picker: (_) async => '/tmp/formula.jpg',
      extractor: (_) async => 'Bergamot Oil 120\nAmbroxan 45',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          labOcrServiceProvider.overrideWithValue(fakeOcr),
          materialsStreamProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SmartPasteScreen(formulaId: 'f1'),
        ),
      ),
    );
    await _pumpFrames(tester);

    await tester.tap(find.text('Scan Formula Photo'));
    await _pumpFrames(tester);

    expect(find.text('Scan Offline (On-Device)'), findsOneWidget);
    await tester.tap(find.text('Choose from Library'));
    await _pumpFrames(tester);

    final textField = tester.widget<CupertinoTextField>(
      find.byType(CupertinoTextField),
    );
    expect(textField.controller?.text, 'Bergamot Oil 120\nAmbroxan 45');
    expect(find.textContaining('Bergamot Oil'), findsWidgets);
    expect(find.textContaining('Ambroxan'), findsWidgets);
  });

  testWidgets('CreateMaterialSheet scans label and pre-fills name, CAS, dilution',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeOcr = LabOcrService(
      picker: (_) async => '/tmp/label.jpg',
      extractor: (_) async => 'Ambroxan 10%\nCAS: 6790-58-5',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          labOcrServiceProvider.overrideWithValue(fakeOcr),
        ],
        child: const CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreateMaterialSheet(),
        ),
      ),
    );
    await _pumpFrames(tester);

    await tester.tap(find.text('Scan Label'));
    await _pumpFrames(tester);

    await tester.tap(find.text('Take Photo'));
    await _pumpFrames(tester);

    expect(find.text('Ambroxan'), findsOneWidget);
    expect(find.text('6790-58-5'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('CreateMaterialSheet AR RTL shows empty OCR alert cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final emptyOcr = LabOcrService(
      picker: (_) async => '/tmp/blank.jpg',
      extractor: (_) async => '   ',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          labOcrServiceProvider.overrideWithValue(emptyOcr),
        ],
        child: const CupertinoApp(
          locale: Locale('ar'),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            _CupertinoUiTestDelegate(),
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: CreateMaterialSheet(),
        ),
      ),
    );
    await _pumpFrames(tester);

    await tester.tap(find.text('مسح ملصق المادة'));
    await _pumpFrames(tester);

    expect(find.text('مسح ضوئي محلي (بدون إنترنت)'), findsOneWidget);
    await tester.tap(find.text('التقاط صورة'));
    await _pumpFrames(tester);

    expect(find.text('لم يتم العثور على نص مقروء في الصورة.'), findsOneWidget);
  });
}
