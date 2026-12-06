# Perfumer Lab Performance Optimization Design

**Date:** 2026-12-07
**Status:** Draft (Pending Builder Check & User Approval)
**Goal:** Eliminate occasional UI slowness, first-frame theme/locale flashes, main-thread parsing stalls, eager 6-tab mounting, unindexed SQLite joins, and redundant repaints/rebuilds while keeping the existing feature behavior, visual design, and 78-test suite intact.

---

## 1. Intent & Why

Users experience occasional lag and stutter when launching the app, switching tabs, scrolling lists, or searching materials/formulas on mobile devices. A codebase audit against Flutter performance, startup/bootstrap, Riverpod state management, Drift/SQLite persistence, widget composition, and custom canvas guidelines identified concrete bottlenecks across startup, background parsing, database indexing, rebuild scope, and GPU painting.

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- **Fast, flash-free cold launch:** Read user preferences (theme mode, locale, pricing defaults) before `runApp()` so Frame 1 renders with the correct theme and directionality; install global error handlers before initialization.
- **Zero UI-thread stalls for IFRA data:** Parse `ifra_51_standards.json` and `ifra_51_ncs_annex.json` in a background isolate (`compute()`), pre-index CAS/name lookup maps, and move formula IFRA evaluation out of `build()`.
- **Lazy tab initialization:** Mount each of the 6 bottom tabs only on first visit instead of building all 6 screens and subscribing to all streams on Frame 1.
- **Indexed SQLite queries & WAL:** Enable `journal_mode = WAL`, `synchronous = FULL`, `foreign_keys = ON`, and `busy_timeout`, plus add SQLite indexes on high-frequency foreign-key/filter columns via a safe `schemaVersion` 4 migration.
- **Minimal rebuild & repaint scope:** Debounce live search in `MaterialsListScreen`, narrow Riverpod watches with `.select()`, isolate pulsing skeletons and `OdorRadarChart` in `RepaintBoundary`, and eliminate per-frame `Paint()` allocations in `OdorRadarChart`.

### Non-Goals
- Full MVVM rewrite of every feature screen into separate `StreamNotifier` ViewModels.
- Redesigning Liquid Glass visuals or changing user-facing workflows.

### Anti-Goals
- Never drop or corrupt existing Drift v3 user data during migration to v4.
- Never block `main()` with non-critical plugin initialization (e.g., notifications).
- Never swallow uncaught framework/async errors silently.

## 3. Constraints

- Must preserve backward compatibility with existing Drift `schemaVersion = 3` databases (idempotent `CREATE INDEX IF NOT EXISTS`).
- Must use Riverpod 3.x idioms (`Notifier`, `StreamProvider`, `FutureProvider`, `.select()`).
- Must keep `IfraCatalogData.parseFromStrings` synchronous and pure so existing unit tests continue to pass without change.
- Must maintain `flutter analyze --no-fatal-infos` clean and all tests passing.

## 4. Approaches Considered

| Approach | Summary | Trade-offs |
|---|---|---|
| **1. Full-Path Hardening + Selective Hot-Path Split (Chosen)** | Fix startup/prefs preloading, IFRA `compute()` + `Map` index + off-`build()` caching, lazy tabs, SQLite WAL + indexes, search debounce, `RepaintBoundary`, and selective widget extraction on hot scrolling/search paths. | Touches ~10–12 files across core & feature layers, requires a safe Drift `schemaVersion` 3→4 index migration, and eliminates root causes across CPU, GPU, DB, and startup with minimal regression risk. |
| **2. UI & Main-Thread Only** | Only `compute()` for IFRA, search debounce, lazy tabs, and `RepaintBoundary`. Skip `main.dart` preload and SQLite indexes/WAL. | Smaller diff, but leaves unindexed joins and Frame 1 theme/locale flash intact. |
| **3. Full MVVM & Widget Rewrite** | Rewrite all 6 main feature screens into granular `const` widget classes and dedicated `StreamNotifier`s. | Cleaner long-term code structure, but large blast radius across stable UIs with little extra runtime gain over Option 1. |

**Decision:** Proceed with **Approach 1** — it delivers durable infrastructure improvements (indexes, WAL, pre-indexed IFRA, startup preload) while keeping UI changes surgical and safe.

## 5. Architecture & Technical Design

### A. Startup, Error Net & Preloaded Preferences (`lib/main.dart`, `lib/core/services/app_preferences_service.dart`)
1. Call `WidgetsFlutterBinding.ensureInitialized()`.
2. Install `FlutterError.onError` and `PlatformDispatcher.instance.onError` (returning `true`, guarded by `try/catch (_)`) before opening the DB or loading preferences.
3. Add a static/factory loader `AppPreferencesNotifier.loadInitial()` that reads `preferences.json` once before `runApp()` (falling back safely to `const AppPreferences()`). Override `appPreferencesProvider` or pass initial prefs cleanly in `ProviderContainer`/`ProviderScope(retry: (_, _) => null)` so Frame 1 paints the right theme and RTL/LTR locale with zero flash.
4. Keep `LiquidGlassWidgets.initialize()` before `runApp()` (required by glass widgets), and defer `LabNotificationService.instance.init()` to `WidgetsBinding.instance.addPostFrameCallback` after the first frame.

### B. IFRA Background Parsing & O(1) Lookup (`lib/core/services/ifra_catalog_service.dart`, `lib/features/formulas/presentation/formulas_list_screen.dart`)
1. Update `IfraCatalogData.loadFromAssets()` to pass the two raw JSON strings into `compute(_parseIfraCatalogIsolate, (stdJson, ncsJson))` so JSON decoding + normalization runs off the UI isolate.
2. Inside `IfraCatalogData.parseFromStrings()`, precompute:
   - `Map<String, IfraStandard> _byCas` and `Map<String, IfraStandard> _byNormName` (covering primary names and synonyms)
   - `Map<String, IfraNcsEntry> _ncsByCas` and `Map<String, IfraNcsEntry> _ncsByNormName`
   - Pre-normalized `String _normNameCached` per entry so even fallback substring matching avoids running `RegExp` inside `findStandardForMaterial()` / `findNcsForMaterial()`.
3. In `FormulasListScreen`, extract IFRA safety evaluation of formulas out of `build()` into a cached/memoized provider or derived calculation keyed by `(formulas list, ifraCatalog)` so filter taps or parent rebuilds never re-run IFRA math inside `build()`.

### C. Lazy Tab Mounting (`lib/core/presentation/app_tab_scaffold.dart`)
1. Track `final List<bool> _visitedTabs = [true, false, false, false, false, false];` in `_AppTabScaffoldState`.
2. On tab tap, mark `_visitedTabs[index] = true`.
3. Render `IndexedStack` children as `_visitedTabs[i] ? _screens[i] : const SizedBox.shrink()`, wrapping inactive tabs in `TickerMode(enabled: _currentIndex == i, child: ...)` so offscreen tabs do not run tickers/animations while preserving scroll & filter state once visited.

### D. Drift / SQLite Pragmas & Indexes (`lib/core/database/app_database.dart`)
1. Configure `MigrationStrategy.beforeOpen`:
   - Execute `PRAGMA journal_mode = WAL;`
   - Execute `PRAGMA synchronous = FULL;`
   - Execute `PRAGMA foreign_keys = ON;`
   - Execute `PRAGMA busy_timeout = 5000;`
2. Bump `schemaVersion` from `3` to `4`.
3. In both `onCreate` (after `m.createAll()`) and `onUpgrade` (`if (from < 4)`), execute idempotent index creation:
   - `CREATE INDEX IF NOT EXISTS idx_formula_items_formula_id ON formula_items(formula_id);`
   - `CREATE INDEX IF NOT EXISTS idx_formula_items_material_id ON formula_items(material_id);`
   - `CREATE INDEX IF NOT EXISTS idx_aging_evaluations_batch_id ON aging_evaluations(batch_id);`
   - `CREATE INDEX IF NOT EXISTS idx_aging_batches_status ON aging_batches(status);`
   - `CREATE INDEX IF NOT EXISTS idx_inventory_logs_material_id ON inventory_logs(material_id);`

### E. Hot-Path UI Rebuild & Paint Isolation
1. **`materials_list_screen.dart`:**
   - Add a `Timer? _searchDebounce` (180 ms) in `_MaterialsListScreenState` (cancelled in `dispose()`); instant update only when cleared (`val.isEmpty`) or submitted.
   - Extract the filtered sliver list + stats header into focused child widgets so search updates rebuild only the list/stats rather than the navigation bar and background.
2. **`glass_skeleton.dart`:**
   - Wrap pulsing skeletons in `RepaintBoundary` and optimize `GlassSkeletonPulse` (e.g. `FadeTransition` / `AnimatedBuilder` avoiding full subtree rebuilds where possible).
3. **`odor_radar_chart.dart`:**
   - Hoist `Paint` fields (`_gridPaint`, `_fillPaint`, `_strokePaint`) onto `_OdorRadarPainter` instead of allocating `Paint()` inside `paint()`.
   - Update `shouldRepaint` to check element-wise axis equality + `textDirection` + `accent` + `gridColor` + `labelStyle`.
   - Wrap `CustomPaint` in `RepaintBoundary`.
4. **Scoped Riverpod `.select()`:**
   - Audit `appPreferencesProvider` and repository watches in `main.dart`, `dilution_maker_screen.dart`, and `lab_utilities_screen.dart` to use `.select(...)` where only a single field is needed.

## 6. Verification Plan
- Unit tests:
  - `IfraCatalogData` indexed CAS/name lookup parity and isolate parsing (`parseFromStrings`).
  - `AppDatabase` v3 → v4 migration & `EXPLAIN QUERY PLAN` check confirming index usage on `formula_items(formula_id)` and `aging_evaluations(batch_id)`.
  - `AppPreferencesNotifier` initial disk preload test.
  - `MaterialsListScreen` debounced search widget test + `AppTabScaffold` lazy tab mount test (`Offstage` / unvisited tabs not mounted until tapped).
- Run `flutter analyze --no-fatal-infos` and `flutter test` across the full suite.

## 7. Left to the Builder
- Exact private widget/provider naming and helper placement within existing feature folders.
- Choice of `Provider` vs in-state memoization for formula IFRA evaluation caching in `FormulasListScreen`.
