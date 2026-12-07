import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/core/services/lab_export_service.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/features/aging/presentation/maceration_helper_screen.dart';
import 'package:perfumery_lab/features/formulas/presentation/widgets/odor_radar_chart.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

void main() {
  test('LabExportService builds valid CSV and XLSX bytes for materials', () {
    final now = DateTime(2026, 12, 4);
    final materials = [
      Material(
        id: 'm1',
        name: 'Ambroxan',
        casNumber: '6790-58-5',
        pyramidNote: 'base',
        categoriesJson: '["Synthetic"]',
        dilutionPercent: 100.0,
        stockGrams: 25.0,
        costPerGram: 3.5,
        intensity: 4,
        density: 0.98,
        idealMaxPercent: 10.0,
        odorProfilesJson: '[]',
        hazardPictogramsJson: '[]',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final csvOut = LabExportService.buildMaterialsCsv(materials);
    expect(csvOut, contains('Ambroxan'));
    expect(csvOut, contains('6790-58-5'));

    final xlsxBytes = LabExportService.buildMaterialsExcelBytes(materials);
    expect(xlsxBytes.length, greaterThan(500));
    // XLSX is a ZIP container starting with "PK"
    expect(String.fromCharCodes(xlsxBytes.take(2)), 'PK');
  });

  test('AppPreferences preserves biometricLockEnabled across JSON round-trip',
      () {
    const prefs = AppPreferences(biometricLockEnabled: true);
    final decoded = AppPreferences.fromJson(prefs.toJson());
    expect(decoded.biometricLockEnabled, isTrue);
  });

  testWidgets('OdorRadarChart renders cleanly when given 3+ axes',
      (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: OdorRadarChart(
              axes: [
                OdorRadarAxis(label: 'Woody', value: 0.9),
                OdorRadarAxis(label: 'Amber', value: 0.7),
                OdorRadarAxis(label: 'Citrus', value: 0.4),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(OdorRadarChart), findsOneWidget);
  });

  testWidgets('Skeleton load pages render cleanly for formulas and materials',
      (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: CustomScrollView(slivers: [FormulasSkeletonSliver()]),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(FormulasSkeletonSliver), findsOneWidget);

    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: CustomScrollView(slivers: [MaterialsSkeletonSliver()]),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(MaterialsSkeletonSliver), findsOneWidget);

    await tester.pumpWidget(
      const CupertinoApp(
        home: GlassListSkeletonPage(withNavigationBar: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(GlassListSkeletonPage), findsOneWidget);
  });

  test('LabBackupService.decodeBackupBytes decodes JSON and ZIP backups', () {
    final sample = {
      'version': 1,
      'materials': [
        {'id': 'm1', 'name': 'Bergamot'}
      ],
    };
    final jsonBytes = utf8.encode(jsonEncode(sample));

    // Raw JSON payload
    expect(LabBackupService.decodeBackupBytes(jsonBytes)['version'], 1);

    // ZIP containing backup.json
    final archive = Archive()
      ..addFile(ArchiveFile('backup.json', jsonBytes.length, jsonBytes));
    final zipBytes = ZipEncoder().encode(archive);
    final fromZip = LabBackupService.decodeBackupBytes(zipBytes);
    expect(fromZip['materials'], hasLength(1));

    // Empty ZIP without JSON throws FormatException
    final emptyZip = ZipEncoder().encode(Archive());
    expect(
      () => LabBackupService.decodeBackupBytes(emptyZip),
      throwsFormatException,
    );
  });

  testWidgets('Arabic RTL renders V1.0.3 screens and OdorRadarChart cleanly',
      (tester) async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    expect(ar.dilutionMakerTitle, 'صانع التخفيفات');
    expect(ar.savedAccordsTitle, 'الأكوردات المحفوظة');

    await tester.pumpWidget(
      const CupertinoApp(
        locale: Locale('ar'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          _TestCupertinoUiLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MacerationHelperScreen(),
      ),
    );
    expect(find.text('تخفيف التعتيق (بالجرام)'), findsOneWidget);

    await tester.pumpWidget(
      const CupertinoApp(
        locale: Locale('ar'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          _TestCupertinoUiLocalizationsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: CupertinoPageScaffold(
          child: Center(
            child: OdorRadarChart(
              axes: [
                OdorRadarAxis(label: 'خشبي', value: 0.9),
                OdorRadarAxis(label: 'عنبر', value: 0.7),
                OdorRadarAxis(label: 'حمضيات', value: 0.4),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(OdorRadarChart), findsOneWidget);
  });

  testWidgets('OdorRadarChart wraps CustomPaint in RepaintBoundary',
      (tester) async {
    await tester.pumpWidget(
      const CupertinoApp(
        home: CupertinoPageScaffold(
          child: Center(
            child: OdorRadarChart(
              axes: [
                OdorRadarAxis(label: 'Woody', value: 0.9),
                OdorRadarAxis(label: 'Amber', value: 0.7),
                OdorRadarAxis(label: 'Citrus', value: 0.4),
              ],
            ),
          ),
        ),
      ),
    );

    final radarRepaintBoundary = find.descendant(
      of: find.byType(OdorRadarChart),
      matching: find.byType(RepaintBoundary),
    );
    expect(radarRepaintBoundary, findsOneWidget);
    expect(
      find.descendant(
        of: radarRepaintBoundary,
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('GlassSkeletonPulse isolates its pulsing subtree in RepaintBoundary',
      (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: GlassSkeletonPulse(
            builder: (_, color) => SizedBox(
              width: 24,
              height: 24,
              child: ColoredBox(color: color),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    final skeletonRepaintBoundary = find.descendant(
      of: find.byType(GlassSkeletonPulse),
      matching: find.byType(RepaintBoundary),
    );
    expect(skeletonRepaintBoundary, findsOneWidget);
    expect(
      find.descendant(
        of: skeletonRepaintBoundary,
        matching: find.byType(AnimatedBuilder),
      ),
      findsOneWidget,
    );
  });

  testWidgets('GlassSkeletonPulse freezes motion when disableAnimations is true',
      (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: GlassSkeletonPulse(
              builder: (_, color) => SizedBox(
                width: 24,
                height: 24,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
    );

    // Controller must not remain ticking endlessly when animations are disabled.
    await tester.pumpAndSettle();

    final firstBox = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(GlassSkeletonPulse),
        matching: find.byType(ColoredBox),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final secondBox = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(GlassSkeletonPulse),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(secondBox.color, equals(firstBox.color));
    expect(firstBox.color, equals(CupertinoColors.black.withValues(alpha: 0.12)));

    // Re-enabling animations resumes pulsing.
    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: false),
            child: GlassSkeletonPulse(
              builder: (_, color) => SizedBox(
                width: 24,
                height: 24,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
    );
    final beforeTick = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(GlassSkeletonPulse),
        matching: find.byType(ColoredBox),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final afterTick = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(GlassSkeletonPulse),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(afterTick.color, isNot(equals(beforeTick.color)));
  });

  test('OdorRadarAxis implements value equality and hashCode', () {
    const a1 = OdorRadarAxis(label: 'Woody', value: 0.9);
    final a2 = OdorRadarAxis(
      label: String.fromCharCodes('Woody'.codeUnits),
      value: 0.9,
    );
    const diffLabel = OdorRadarAxis(label: 'Amber', value: 0.9);
    const diffValue = OdorRadarAxis(label: 'Woody', value: 0.4);

    expect(a1, equals(a2));
    expect(a1.hashCode, equals(a2.hashCode));
    expect(a1, isNot(equals(diffLabel)));
    expect(a1, isNot(equals(diffValue)));
  });

  test(
      'OdorRadarPainter shouldRepaint checks list equality and all painter properties',
      () {
    const accent = Color(0xFF0284C7);
    const gridColor = Color(0x40475569);
    const labelStyle = TextStyle(fontSize: 12, color: Color(0xFF0F141A));

    final baseline = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );

    final sameValuesNewList = OdorRadarChart.createPainter(
      axes: [
        OdorRadarAxis(
          label: String.fromCharCodes('Woody'.codeUnits),
          value: 0.9,
        ),
        OdorRadarAxis(
          label: String.fromCharCodes('Amber'.codeUnits),
          value: 0.7,
        ),
        OdorRadarAxis(
          label: String.fromCharCodes('Citrus'.codeUnits),
          value: 0.4,
        ),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );
    expect(sameValuesNewList.shouldRepaint(baseline), isFalse);

    final changedAxes = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.5),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );
    expect(changedAxes.shouldRepaint(baseline), isTrue);

    final changedAxesLength = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
        OdorRadarAxis(label: 'Floral', value: 0.3),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );
    expect(changedAxesLength.shouldRepaint(baseline), isTrue);

    final changedAccent = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: const Color(0xFF38BDF8),
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );
    expect(changedAccent.shouldRepaint(baseline), isTrue);

    final changedGridColor = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: accent,
      gridColor: const Color(0x40BDC8D1),
      labelStyle: labelStyle,
      textDirection: TextDirection.ltr,
    );
    expect(changedGridColor.shouldRepaint(baseline), isTrue);

    final changedLabelStyle = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF0F141A)),
      textDirection: TextDirection.ltr,
    );
    expect(changedLabelStyle.shouldRepaint(baseline), isTrue);

    final changedTextDirection = OdorRadarChart.createPainter(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      accent: accent,
      gridColor: gridColor,
      labelStyle: labelStyle,
      textDirection: TextDirection.rtl,
    );
    expect(changedTextDirection.shouldRepaint(baseline), isTrue);
  });

  testWidgets(
      'OdorRadarChart widget painter shouldRepaint handles equal lists and direction changes',
      (tester) async {
    Future<CustomPainter> pumpRadar({
      required List<OdorRadarAxis> axes,
      TextDirection textDirection = TextDirection.ltr,
      Brightness brightness = Brightness.light,
    }) async {
      await tester.pumpWidget(
        CupertinoApp(
          theme: CupertinoThemeData(brightness: brightness),
          home: Directionality(
            textDirection: textDirection,
            child: CupertinoPageScaffold(
              child: Center(child: OdorRadarChart(axes: axes)),
            ),
          ),
        ),
      );
      return tester
          .widget<CustomPaint>(
            find.descendant(
              of: find.byType(OdorRadarChart),
              matching: find.byType(CustomPaint),
            ),
          )
          .painter!;
    }

    final p1 = await pumpRadar(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
    );
    final pEqual = await pumpRadar(
      axes: [
        OdorRadarAxis(
          label: String.fromCharCodes('Woody'.codeUnits),
          value: 0.9,
        ),
        OdorRadarAxis(
          label: String.fromCharCodes('Amber'.codeUnits),
          value: 0.7,
        ),
        OdorRadarAxis(
          label: String.fromCharCodes('Citrus'.codeUnits),
          value: 0.4,
        ),
      ],
    );
    expect(pEqual.shouldRepaint(p1), isFalse);

    final pChangedAxes = await pumpRadar(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.5),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
    );
    expect(pChangedAxes.shouldRepaint(p1), isTrue);

    final pRtl = await pumpRadar(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      textDirection: TextDirection.rtl,
    );
    expect(pRtl.shouldRepaint(p1), isTrue);

    final pDark = await pumpRadar(
      axes: const [
        OdorRadarAxis(label: 'Woody', value: 0.9),
        OdorRadarAxis(label: 'Amber', value: 0.7),
        OdorRadarAxis(label: 'Citrus', value: 0.4),
      ],
      brightness: Brightness.dark,
    );
    expect(pDark.shouldRepaint(p1), isTrue);
  });
}

class _TestCupertinoUiLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TestCupertinoUiLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_TestCupertinoUiLocalizationsDelegate old) => false;
}
