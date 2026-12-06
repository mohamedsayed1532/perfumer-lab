import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/main.dart';

void main() {
  test('AppPreferencesNotifier.loadInitial restores valid JSON and falls back cleanly on corrupt file', () async {
    final tmpDir = await Directory.systemTemp.createTemp('prefs_test_');
    addTearDown(() => tmpDir.delete(recursive: true));
    final prefsFile = File('${tmpDir.path}/app_prefs.json');

    // Missing file -> defaults
    final missing = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(missing.themeMode, AppThemeMode.dark);
    expect(missing.localeCode, 'en');

    // Valid persisted file -> restores immediately via constructor seed
    await prefsFile.writeAsString('{"themeMode":"light","localeCode":"ar"}');
    final loaded = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(loaded.themeMode, AppThemeMode.light);
    expect(loaded.localeCode, 'ar');

    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWith(
          () => AppPreferencesNotifier(loaded),
        ),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(appPreferencesProvider).localeCode, 'ar');
    expect(
      container.read(appPreferencesProvider).themeMode,
      AppThemeMode.light,
    );

    // Corrupt file -> safe default fallback, no throw
    await prefsFile.writeAsString('{broken json');
    final corrupt = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(corrupt, const AppPreferences());
  });

  test('AppPreferencesNotifier.loadInitial handles throwing resolver, non-map JSON, and empty object', () async {
    final fromThrow = await AppPreferencesNotifier.loadInitial(
      fileResolver: () =>
          Future<File>.error(const FileSystemException('denied')),
    );
    expect(fromThrow, const AppPreferences());

    final tmpDir = await Directory.systemTemp.createTemp('prefs_edge_');
    addTearDown(() => tmpDir.delete(recursive: true));
    final prefsFile = File('${tmpDir.path}/app_prefs.json');

    await prefsFile.writeAsString('[1, 2, 3]');
    final nonMap = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(nonMap, const AppPreferences());

    await prefsFile.writeAsString('{}');
    final emptyObj = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(emptyObj, const AppPreferences());
  });

  test('AppPreferencesNotifier(preloaded) preserves seeded state across microtasks', () async {
    const preloaded = AppPreferences(
      themeMode: AppThemeMode.light,
      localeCode: 'fr',
      odorTaxonomy: 'scentree',
      biometricLockEnabled: true,
    );
    final container = ProviderContainer(
      overrides: [
        appPreferencesProvider.overrideWith(
          () => AppPreferencesNotifier(preloaded),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(appPreferencesProvider), preloaded);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(appPreferencesProvider), preloaded);
  });

  test('installStartupErrorHandlers configures guarded handlers, unwraps ProviderException, and returns true', () {
    final prevFlutterError = FlutterError.onError;
    final prevPlatformError = PlatformDispatcher.instance.onError;
    final prevDebugPrint = debugPrint;
    final logged = <String>[];
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logged.add(message);
    };
    addTearDown(() {
      FlutterError.onError = prevFlutterError;
      PlatformDispatcher.instance.onError = prevPlatformError;
      debugPrint = prevDebugPrint;
    });

    installStartupErrorHandlers();

    expect(FlutterError.onError, isNotNull);
    expect(PlatformDispatcher.instance.onError, isNotNull);

    final failingProvider = Provider<int>(
      (_) => throw ArgumentError('inner cause'),
    );
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);

    late Object capturedProviderError;
    try {
      container.read(failingProvider);
    } catch (error) {
      capturedProviderError = error;
    }
    expect(capturedProviderError, isA<ProviderException>());

    final handledPlain = PlatformDispatcher.instance.onError!(
      StateError('test async error'),
      StackTrace.empty,
    );
    final handledWrapped = PlatformDispatcher.instance.onError!(
      capturedProviderError,
      StackTrace.empty,
    );
    expect(handledPlain, isTrue);
    expect(handledWrapped, isTrue);
    expect(logged.last, contains('Invalid argument(s): inner cause'));
    expect(logged.last, isNot(contains('ProviderException')));
  });

  testWidgets('PerfumeryLabApp renders preloaded Light/Arabic RTL on Frame 1', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory());

    const preloaded = AppPreferences(
      themeMode: AppThemeMode.light,
      localeCode: 'ar',
    );

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          databaseProvider.overrideWithValue(db),
          appPreferencesProvider.overrideWith(
            () => AppPreferencesNotifier(preloaded),
          ),
        ],
        child: const PerfumeryLabApp(),
      ),
    );

    // Frame 1 (no extra pump/delay) already shows Arabic RTL & Light brightness.
    expect(find.text('مختبر التركيبات'), findsWidgets);
    final el = tester.element(find.text('مختبر التركيبات').first);
    expect(Directionality.of(el), TextDirection.rtl);
    expect(CupertinoTheme.brightnessOf(el), Brightness.light);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  });
}
