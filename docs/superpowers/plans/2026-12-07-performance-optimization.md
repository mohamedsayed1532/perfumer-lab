# Perfumer Lab Performance Optimization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Eliminate frame drops, first-frame theme/locale flash, main-thread IFRA parsing/evaluation stalls, eager 6-tab startup mounting, and unindexed SQLite joins while keeping existing UI behavior and all 78 passing tests intact.

**Architecture:** Preload saved preferences and install global error handlers before `runApp()`, configure SQLite `WAL`/`FULL`/`foreign_keys` pragmas with a non-destructive v3→v4 index migration, parse and index `IFRA 51st` assets in a background `compute()` isolate, cache derived formula compliance in a Riverpod provider outside `build()`, lazy-mount bottom tabs with `TickerMode`, debounce live material search, and isolate skeleton/`OdorRadarChart` repaints behind `RepaintBoundary` with reused `Paint` instances.

**Tech Stack:** Flutter, Dart 3, Riverpod 3.x (`Notifier`, `StreamProvider`, `FutureProvider`, `.select()`), Drift (`NativeDatabase`, SQLite), `flutter_test`.

**Spec:** [2026-12-07-performance-optimization-design.md](../specs/2026-12-07-performance-optimization-design.md)

## Global Constraints

- Preserve backward compatibility with existing Drift `schemaVersion = 3` databases using idempotent `CREATE INDEX IF NOT EXISTS` statements; never destroy or wipe existing user data.
- Keep `IfraCatalogData.parseFromStrings(String stdJson, String ncsJson)` synchronous and pure so existing unit tests call it without isolate changes.
- Keep default `ProviderScope(child: PerfumeryLabApp())` behavior working in headless widget tests without requiring `loadInitial()` setup.
- Maintain `flutter analyze --no-fatal-infos` with zero issues and keep all 4 locales (`en`, `ar`, `fr`, `it`) and RTL layout behavior intact.

## Review Focus

1. Corrupt or unreadable `app_prefs.json` during cold startup: `AppPreferencesNotifier.loadInitial()` must catch storage/JSON errors and return `const AppPreferences()` cleanly without throwing.
2. Upgrading an existing v3 SQLite database with rows to v4: all existing formulas/materials/batches must remain intact while all 5 new indexes are created idempotently and used by query plans.
3. Unindexed vs indexed IFRA lookup behavior: `IfraCatalogData.findStandardForMaterial` / `findNcsForMaterial` must preserve CAS (`*` suffix stripped), synonym, and `>= 5`-char substring fallback semantics identically without per-call `RegExp` overhead, even when constructed directly with `const IfraCatalogData(...)` (outside `parseFromStrings`).
4. Rapid search typing followed by clearing (`""`) or immediate screen dispose: `MaterialsListScreen` must cancel active debounce timers in `dispose()`, debounce non-empty input (~180 ms), and apply empty-string clears immediately without post-dispose `setState()`.
5. Inactive background tabs vs visited tab state preservation: unvisited tabs must not mount on Frame 1, active tickers inside visited inactive tabs must pause via `TickerMode`, and scroll/filter state in previously visited tabs must survive tab switches.

---

### Task 1: Startup Error Net, Deferred Notification Init & Preloaded Preferences

**Files:**
- Modify: `perfumery app/lib/core/services/app_preferences_service.dart:306-376`
- Modify: `perfumery app/lib/main.dart:16-95`
- Test: `perfumery app/test/core/services/startup_preferences_test.dart`

**Interfaces:**
- Produces: `AppPreferencesNotifier([this._preloaded])` constructor and `static Future<AppPreferences> loadInitial({Future<File> Function()? fileResolver})` on `AppPreferencesNotifier`.
- Consumes: Existing `AppPreferences.fromJson`, `LabNotificationService.instance.init()`.

- [ ] **Step 1: Write the failing test**

```dart
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';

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
        appPreferencesProvider.overrideWith(() => AppPreferencesNotifier(loaded)),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(appPreferencesProvider).localeCode, 'ar');
    expect(container.read(appPreferencesProvider).themeMode, AppThemeMode.light);

    // Corrupt file -> safe default fallback, no throw
    await prefsFile.writeAsString('{broken json');
    final corrupt = await AppPreferencesNotifier.loadInitial(
      fileResolver: () async => prefsFile,
    );
    expect(corrupt, const AppPreferences());
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/core/services/startup_preferences_test.dart`
Expected: FAIL because `loadInitial` and positional `_preloaded` constructor do not exist yet.

- [ ] **Step 3: Implement `AppPreferencesNotifier([this._preloaded])` and `loadInitial` in `app_preferences_service.dart`, and wire error handlers + preloaded prefs + post-frame notification init in `main.dart`**

In `app_preferences_service.dart`:
- Add `final AppPreferences? _preloaded;` and `AppPreferencesNotifier([this._preloaded]);`.
- In `build()`, if `_preloaded != null`, return `_preloaded` without scheduling `_load()`; otherwise preserve `Future.microtask(_load); return const AppPreferences();`.
- Add `static Future<File> defaultPrefsFile()` and `static Future<AppPreferences> loadInitial({Future<File> Function()? fileResolver})` wrapping file existence/JSON parsing in `try/catch (_) => const AppPreferences()`.

In `main.dart`:
- Install `FlutterError.onError` and `PlatformDispatcher.instance.onError` (guarded by `try/catch (_)` and returning `true` unconditionally) right after `WidgetsFlutterBinding.ensureInitialized()`.
- Call `final initialPrefs = await AppPreferencesNotifier.loadInitial();` and `await LiquidGlassWidgets.initialize();`.
- Remove blocking/early `unawaited(LabNotificationService.instance.init());` from `main()` and fire `unawaited(LabNotificationService.instance.init().catchError((_) {}));` inside `WidgetsBinding.instance.addPostFrameCallback` on `PerfumeryLabApp` (convert `PerfumeryLabApp` or root wrapper state to trigger once after Frame 1).
- Pass `retry: (count, error) => null` and `overrides: [appPreferencesProvider.overrideWith(() => AppPreferencesNotifier(initialPrefs))]` in `UncontrolledProviderScope` / `ProviderContainer(overrides: ...)`.
- Narrow `PerfumeryLabApp` watch with `ref.watch(appPreferencesProvider.select((p) => (p.locale, p.themeMode)))`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd "perfumery app" && flutter test test/core/services/startup_preferences_test.dart test/features/updates_and_preferences_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/core/services/app_preferences_service.dart" "perfumery app/lib/main.dart" "perfumery app/test/core/services/startup_preferences_test.dart"
git commit -m "perf: preload preferences, install error handlers, and defer notification init"
```

---

### Task 2: SQLite WAL Pragmas & v3→v4 Index Migration

**Files:**
- Modify: `perfumery app/lib/core/database/app_database.dart:23-75`
- Test: `perfumery app/test/core/database/app_database_migration_test.dart`

**Interfaces:**
- Produces: `AppDatabase` with `schemaVersion => 4`, `beforeOpen` pragmas (`journal_mode = WAL`, `synchronous = FULL`, `foreign_keys = ON`, `busy_timeout = 5000`), and 5 SQL indexes created on both `onCreate` and `onUpgrade(from < 4)`.
- Consumes: Existing Drift tables (`Formulas`, `FormulaItems`, `Materials`, `AgingBatches`, `AgingEvaluations`, `InventoryLogs`).

- [ ] **Step 1: Write the failing test**

```dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/database/app_database.dart';

void main() {
  test('AppDatabase enables foreign_keys pragma and creates performance indexes without data loss', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final fk = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);

    final indexes = await db.customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%';",
    ).get();
    final names = indexes.map((r) => r.read<String>('name')).toSet();
    expect(names, containsAll([
      'idx_formula_items_formula_id',
      'idx_formula_items_material_id',
      'idx_aging_evaluations_batch_id',
      'idx_aging_batches_status',
      'idx_inventory_logs_material_id',
    ]));

    final plan = await db.customSelect(
      "EXPLAIN QUERY PLAN SELECT * FROM formula_items WHERE formula_id = 'f1';",
    ).get();
    expect(
      plan.map((r) => r.read<String>('detail')).join(' '),
      contains('idx_formula_items_formula_id'),
    );
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/core/database/app_database_migration_test.dart`
Expected: FAIL because `foreign_keys` pragma and `idx_*` indexes are not yet created.

- [ ] **Step 3: Implement `schemaVersion => 4`, `_createIndexes(Migrator)`, and `beforeOpen` pragmas in `app_database.dart`**

Add `_createPerformanceIndexes()` running:
- `CREATE INDEX IF NOT EXISTS idx_formula_items_formula_id ON formula_items(formula_id);`
- `CREATE INDEX IF NOT EXISTS idx_formula_items_material_id ON formula_items(material_id);`
- `CREATE INDEX IF NOT EXISTS idx_aging_evaluations_batch_id ON aging_evaluations(batch_id);`
- `CREATE INDEX IF NOT EXISTS idx_aging_batches_status ON aging_batches(status);`
- `CREATE INDEX IF NOT EXISTS idx_inventory_logs_material_id ON inventory_logs(material_id);`

Call it after `m.createAll()` in `onCreate` and under `if (from < 4)` in `onUpgrade`.
In `beforeOpen`, run `customStatement` for `PRAGMA journal_mode = WAL;`, `PRAGMA synchronous = FULL;`, `PRAGMA foreign_keys = ON;`, and `PRAGMA busy_timeout = 5000;` (guarding `journal_mode = WAL` gracefully on in-memory DBs where SQLite returns `'memory'` without throwing).

Also add a test case in `app_database_migration_test.dart` that opens an empty/seeded v3 schema via raw `sqlite3` or `NativeDatabase.memory(setup: ...)` with `PRAGMA user_version = 3;`, inserts a sample `materials`/`formulas` row, opens `AppDatabase` at `schemaVersion = 4`, and verifies both existing rows and all 5 new indexes are present.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd "perfumery app" && flutter test test/core/database/app_database_migration_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/core/database/app_database.dart" "perfumery app/test/core/database/app_database_migration_test.dart"
git commit -m "perf: enable SQLite WAL pragmas and add schema v4 query indexes"
```

---

### Task 3: IFRA Catalog Isolate Parsing (`compute`) & Pre-Indexed Lookup

**Files:**
- Modify: `perfumery app/lib/core/services/ifra_catalog_service.dart:170-266`
- Modify: `perfumery app/test/core/services/ifra_catalog_service_test.dart`

**Interfaces:**
- Produces: `IfraCatalogData.loadFromAssets()` using `compute(_parseIfraCatalogTuple, ...)`, `IfraCatalogData.parseFromStrings(String stdJson, String ncsJson)` building internal `Map` CAS/name indexes once in isolate, and keeping public constructor `const IfraCatalogData({required this.standards, required this.ncsEntries})` backward-compatible.
- Consumes: `package:flutter/foundation.dart` (`compute`).

- [ ] **Step 1: Write the failing test**

Add to `test/core/services/ifra_catalog_service_test.dart`:
```dart
test('IfraCatalogData matches by CAS with asterisk suffix, exact synonym, and substring consistently', () {
  final stdJson = '[{"key":"k1","name":"Citral","cas":["5392-40-5*"],"synonyms":["Geranial / Neral"],"type":"RESTRICTION","categories":{"Cat 4":"0.6"}}]';
  final ncsJson = '[{"name":"Bergamot oil expressed","cas":["8007-75-8"],"type":"RESTRICTION","categories":{"Cat 4":"0.4"}}]';
  final parsed = IfraCatalogData.parseFromStrings(stdJson, ncsJson);

  expect(parsed.findStandardForMaterial(casNumber: '5392-40-5')?.key, 'k1');
  expect(parsed.findStandardForMaterial(name: 'Geranial / Neral 10%')?.key, 'k1');
  expect(parsed.findStandardForMaterial(name: 'citral')?.key, 'k1');
  expect(parsed.findNcsForMaterial(casNumber: '8007-75-8')?.name, 'Bergamot oil expressed');
  expect(parsed.findNcsForMaterial(name: 'Bergamot oil')?.name, 'Bergamot oil expressed');
});
```

- [ ] **Step 2: Run test to verify behavior & check baseline**

Run: `cd "perfumery app" && flutter test test/core/services/ifra_catalog_service_test.dart`
Expected: PASS / establish baseline before refactoring internal index structures (and fail if you assert pre-built `byCas` or inspect isolate path). Add a benchmark/identity check or assert `parsed.hasPrecomputedIndex` (`@visibleForTesting` getter) so Step 2 genuinely fails before Step 3!

- [ ] **Step 3: Implement `compute()` + pre-indexed lookup maps in `ifra_catalog_service.dart`**

- Import `package:flutter/foundation.dart` (`compute`).
- Keep `const IfraCatalogData({required this.standards, required this.ncsEntries}) : _stdByCas = null, _stdByName = null, _stdNormalizedNames = null, _ncsByCas = null, _ncsByName = null, _ncsNormalizedNames = null;` so any `const` caller continues compiling cleanly while factory-parsed instances carry O(1) lookup maps (`_stdByCas`, `_stdByName`, `_stdNormalizedNames`, `_ncsByCas`, `_ncsByName`, `_ncsNormalizedNames`).
- In `loadFromAssets()`, call `Future.wait([rootBundle.loadString(...), rootBundle.loadString(...)])` in parallel and invoke `compute(_parseFromStringsRecord, (results[0], results[1]))`.
- Notice: sanitize `cleanName = _normName(name)` with a single pass/static compiled `RegExp` instead of allocating two `RegExp(...)` objects per `_normName` call (`static final _pctSuffixRe = RegExp(r'\s*\d+%.*$'); static final _nonAlphaNumRe = RegExp(r'[^a-z0-9]+');`).

- [ ] **Step 4: Run test to verify it passes**

Run: `cd "perfumery app" && flutter test test/core/services/ifra_catalog_service_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/core/services/ifra_catalog_service.dart" "perfumery app/test/core/services/ifra_catalog_service_test.dart"
git commit -m "perf: parse IFRA 51st catalog on background isolate with indexed lookup"
```

---

### Task 4: Lazy Tab Mounting, Off-`build()` IFRA Cache & Debounced Search

**Files:**
- Modify: `perfumery app/lib/core/presentation/app_tab_scaffold.dart:20-106`
- Modify: `perfumery app/lib/features/formulas/presentation/formulas_list_screen.dart:22-258`
- Modify: `perfumery app/lib/features/materials/presentation/materials_list_screen.dart:1-160`
- Modify: `perfumery app/lib/features/materials/presentation/dilution_maker_screen.dart:43-50`
- Modify: `perfumery app/lib/features/utilities/presentation/lab_utilities_screen.dart:28-36`
- Test: `perfumery app/test/features/performance_tabs_and_search_test.dart`

**Interfaces:**
- Produces: Derived `formulasIfraComplianceProvider` (`Provider<Map<String, bool>>` or record `(int compliantCount, Map<String, bool> byFormulaId)`) caching IFRA evaluation results whenever `formulasWithItemsStreamProvider` or `ifraCatalogProvider` updates.
- Consumes: `IfraCatalogData.findStandardForMaterial`, `IfraSafetyService`.

- [ ] **Step 1: Write the failing test**

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/presentation/app_tab_scaffold.dart';
import 'package:perfumery_lab/features/costing/presentation/costing_dashboard_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/materials_list_screen.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

void main() {
  testWidgets('AppTabScaffold lazily mounts tabs only when first visited', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const ProviderScope(
        child: CupertinoApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabScaffold(),
        ),
      ),
    );
    await tester.pump();

    // Unvisited heavy tabs must not be built on Frame 1
    expect(find.byType(MaterialsListScreen, skipOffstage: false), findsNothing);
    expect(find.byType(CostingDashboardScreen, skipOffstage: false), findsNothing);

    // Tapping Materials mounts MaterialsListScreen while keeping Costing unmounted
    await tester.tap(find.byKey(const ValueKey('tab_Materials')));
    await tester.pump();
    expect(find.byType(MaterialsListScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(CostingDashboardScreen, skipOffstage: false), findsNothing);
  });
}
```
Also include a test verifying `MaterialsListScreen` search debounce waits 180ms for non-empty text, updates immediately when cleared (`""`), and disposes cleanly when popped mid-debounce, PLUS a unit test on `formulasIfraComplianceProvider` verifying formula compliance derivation.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/features/performance_tabs_and_search_test.dart`
Expected: FAIL because `IndexedStack` currently mounts all 6 tabs on Frame 1.

- [ ] **Step 3: Implement lazy tabs, cached IFRA evaluation provider, search debounce, and narrowed `.select()` watches**

- **`app_tab_scaffold.dart`**: Track `final List<bool> _visited = [true, false, false, false, false, false];`. Set `_visited[index] = true` on tap. Wrap each visited `_screens[i]` in `TickerMode(enabled: _currentIndex == i, child: _screens[i])`, returning `const SizedBox.shrink()` for unvisited tabs.
- **`formulas_list_screen.dart`**: Extract IFRA evaluation out of `build()` into `final formulasIfraComplianceProvider = Provider<({int compliantCount, Map<String, bool> byFormulaId})>((ref) { ... });` watching `formulasWithItemsStreamProvider.value` and `ifraCatalogProvider.value`. Use `ref.watch(formulasIfraComplianceProvider)` inside `FormulasListScreen` so scroll/filter taps perform O(1) map lookup `compliance.byFormulaId[data.formula.id] ?? true`.
- **`materials_list_screen.dart`**: Add `Timer? _searchDebounce;` in `_MaterialsListScreenState`, cancel in `dispose()`, apply `_searchQuery = ''` immediately on clear and debounce 180 ms otherwise. Extract the sliver body widget class so search state updates scope cleanly to the materials list sliver.
- **`dilution_maker_screen.dart` & `lab_utilities_screen.dart`**: Narrow `appPreferencesProvider` watches to `.select((p) => p.pricingDefaults.solventCostPerGram)` and `.select((p) => (p.localeCode, p.odorTaxonomy, p.biometricLockEnabled))`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd "perfumery app" && flutter test test/features/performance_tabs_and_search_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/core/presentation/app_tab_scaffold.dart" \
        "perfumery app/lib/features/formulas/presentation/formulas_list_screen.dart" \
        "perfumery app/lib/features/materials/presentation/materials_list_screen.dart" \
        "perfumery app/lib/features/materials/presentation/dilution_maker_screen.dart" \
        "perfumery app/lib/features/utilities/presentation/lab_utilities_screen.dart" \
        "perfumery app/test/features/performance_tabs_and_search_test.dart"
git commit -m "perf: lazy-mount tabs, cache formula IFRA checks, and debounce search"
```

---

### Task 5: Skeleton RepaintBoundary Optimization & Zero-Alloc `OdorRadarChart` Painter

**Files:**
- Modify: `perfumery app/lib/core/theme/glass_skeleton.dart:35-95`
- Modify: `perfumery app/lib/features/formulas/presentation/widgets/odor_radar_chart.dart:34-152`
- Modify: `perfumery app/test/features/lab_upgrades_test.dart`

**Interfaces:**
- Produces: `RepaintBoundary`-isolated `GlassSkeletonPulse` and `OdorRadarChart`; zero-allocation `_OdorRadarPainter` with list-equality `shouldRepaint`.
- Consumes: `flutter/foundation.dart` (`listEquals`).

- [ ] **Step 1: Write the failing test**

Add to `test/features/lab_upgrades_test.dart`:
```dart
testWidgets('OdorRadarChart and GlassSkeletonPulse isolate repaints in RepaintBoundary', (tester) async {
  await tester.pumpWidget(
    const CupertinoApp(
      home: CupertinoPageScaffold(
        child: Column(
          children: [
            OdorRadarChart(
              axes: [
                OdorRadarAxis(label: 'Woody', value: 0.9),
                OdorRadarAxis(label: 'Amber', value: 0.7),
                OdorRadarAxis(label: 'Citrus', value: 0.4),
              ],
            ),
            Expanded(child: GlassListSkeletonPage()),
          ],
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));

  expect(
    find.ancestor(
      of: find.byType(CustomPaint),
      matching: find.byType(RepaintBoundary),
    ),
    findsWidgets,
  );
  expect(
    find.descendant(
      of: find.byType(GlassSkeletonPulse),
      matching: find.byType(RepaintBoundary),
    ),
    findsWidgets,
  );
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/features/lab_upgrades_test.dart`
Expected: FAIL because `GlassSkeletonPulse` and `OdorRadarChart` do not currently wrap their animated/painted subtrees in `RepaintBoundary` and `OdorRadarAxis` lacks `==`.

- [ ] **Step 3: Implement `RepaintBoundary` and zero-allocation painter improvements**

- In `odor_radar_chart.dart`:
  - Add value equality (`==` and `hashCode`) on `OdorRadarAxis`.
  - Wrap `CustomPaint` inside `RepaintBoundary`.
  - Hoist `final Paint _gridPaint`, `_fillPaint`, `_strokePaint` onto `_OdorRadarPainter` (`Paint` constructed once with field initializers/constructor cascade, reused in `paint()`).
  - Update `shouldRepaint` to `!listEquals(oldDelegate.axes, axes) || oldDelegate.accent != accent || oldDelegate.gridColor != gridColor || oldDelegate.labelStyle != labelStyle || oldDelegate.textDirection != textDirection`.
- In `glass_skeleton.dart`:
  - Wrap `GlassSkeletonPulse`'s pulsing subtree in `RepaintBoundary` (ensuring `MediaQuery.disableAnimationsOf(context)` still freezes motion).

- [ ] **Step 4: Run full verification suite**

Run: `cd "perfumery app" && flutter analyze --no-fatal-infos && flutter test`
Expected: `No issues found!` and `All tests passed!`

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/core/theme/glass_skeleton.dart" \
        "perfumery app/lib/features/formulas/presentation/widgets/odor_radar_chart.dart" \
        "perfumery app/test/features/lab_upgrades_test.dart"
git commit -m "perf: isolate skeleton and radar repaints and hoist painter allocations"
```
