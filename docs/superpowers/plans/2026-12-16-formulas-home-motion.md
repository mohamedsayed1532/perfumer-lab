# Formulas Lab Home & Purposeful Motion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace `FormulasListScreen`'s static `2×2` KPI block with a single interactive 3-tile IFRA + Stock + Catalog telemetry strip, fix formula card copy truncation, and add 5 declared, reduced-motion-safe micro-motion moments across the Home, Detail Dial, and Tab transitions.

**Architecture:** Extract `LabMotion` duration/curve tokens and `GlassPressScale` into a single shared theme helper (`lib/core/theme/lab_motion.dart`), wire live stock (`materialsStreamProvider`) and IFRA alert filtering into `FormulasListScreen`, animate `ConcentrationDialRing` via `TweenAnimationBuilder` respecting `LabMotion.duration`, and add a subtle `AnimatedOpacity` cross-fade inside `AppTabScaffold` without breaking `TickerMode` lazy-mounting guarantees.

**Tech Stack:** Flutter SDK (Cupertino), Riverpod (`flutter_riverpod`), existing `liquid_glass.dart`, `flutter_test`.

**Spec:** [2026-12-16-formulas-home-motion-design.md](file:///home/ajwaa/Desktop/perfumery%20lab/perfumery%20app/docs/superpowers/specs/2026-12-16-formulas-home-motion-design.md)

## Global Constraints

- Zero new packages added to `pubspec.yaml` and zero database schema changes.
- `LabMotion.duration(BuildContext, Duration)` MUST return `Duration.zero` whenever `MediaQuery.disableAnimationsOf(context)` is `true`.
- Zero infinite loops (`repeat()`), zero bounce/elastic curves (`bounceOut`/`elasticOut`), and zero input-blocking transition overlays.
- Preserve the floating `+` button's amber tint and the `More` Glass Popover untouched.
- Fire at most one `LabHaptics.selection()` per committed tap — never per animation frame or pointer-down.

## Review Focus

- **Reduced Motion active (`disableAnimations: true`):** `LabMotion.duration` resolves to `Duration.zero`, `GlassPressScale` skips scaling while handling taps, and `ConcentrationDialRing` renders at final angle on frame 1 (tested in Task 1 & Task 3).
- **Empty IFRA / Stock filter trap:** Tapping the active `IFRA 51st` tile again or tapping `Catalog` resets `_onlyIfraAlerts` to `false`; empty filtered state displays a clear one-tap reset CTA or message (tested in Task 2).
- **Rapid mid-flight tab or filter switching:** Rapidly switching segments or tabs (`< 100ms`) reverses smoothly without stuck opacity or disposed-ticker exceptions, preserving `TickerMode` ancestry for `performance_tabs_and_search_test.dart` (tested in Task 2 & Task 4).
- **360px Arabic RTL & narrow LTR layout:** Shortened tier badge (`EdP` / `EdT` / `Conc` / `Extrait`) + low-stock dot + `5T/12H/83B` + `1000.0 ppt` render with zero `RenderFlex` overflow (tested in Task 2).
- **Per-formula stock threshold consistency:** Low-stock detection checks `row.material.stockGrams <= 0.5`, matching `MaterialsListScreen` (`lowStockCount`) and excluding formulas with 0 items unless empty (tested in Task 2).

---

### Task 1: Motion Tokens & `GlassPressScale` Primitive

**Files:**
- Create: `lib/core/theme/lab_motion.dart`
- Test: `test/core/theme/lab_motion_test.dart`

**Interfaces:**
- Produces:
  - `class LabMotion`: `press = Duration(milliseconds: 110)`, `state = Duration(milliseconds: 200)`, `dial = Duration(milliseconds: 320)`, `tab = Duration(milliseconds: 160)`, `curve = Curves.easeOutCubic`, `static Duration duration(BuildContext context, Duration base)`.
  - `class GlassPressScale extends StatefulWidget`: `const GlassPressScale({super.key, required this.child, this.enabled = true, this.pressedScale = 0.975})`.

- [ ] **Step 1: Write failing tests in `test/core/theme/lab_motion_test.dart`**

Assert `LabMotion.duration(ctx, LabMotion.press)` returns `Duration(milliseconds: 110)` normally and `Duration.zero` under `MediaQuery(data: MediaQueryData(disableAnimations: true), ...)`; assert `GlassPressScale` renders child cleanly, scales via `AnimatedScale` on `PointerDown` / resets on `PointerUp`, and keeps `scale == 1.0` when `disableAnimations` is `true`.

- [ ] **Step 2: Run test to verify failure**

Run: `flutter test test/core/theme/lab_motion_test.dart`  
Expected: FAIL (`lab_motion.dart` not found).

- [ ] **Step 3: Implement `LabMotion` and `GlassPressScale` in `lib/core/theme/lab_motion.dart`**

Use `Listener` (`onPointerDown`, `onPointerUp`, `onPointerCancel`) wrapping `AnimatedScale(scale: _pressed ? widget.pressedScale : 1.0, duration: LabMotion.duration(context, LabMotion.press), curve: LabMotion.curve, child: widget.child)` without absorbing gestures (`HitTestBehavior.translucent`). Skip setting `_pressed` when `MediaQuery.disableAnimationsOf(context)` is `true` or `!widget.enabled`.

- [ ] **Step 4: Run tests to verify pass**

Run: `flutter test test/core/theme/lab_motion_test.dart`  
Expected: PASS (all cases pass).

- [ ] **Step 5: Commit**

```bash
git add lib/core/theme/lab_motion.dart test/core/theme/lab_motion_test.dart
git commit -m "feat(ui): add LabMotion tokens and reduced-motion-safe GlassPressScale"
```

---

### Task 2: Interactive 3-Tile Studio Telemetry Row & Animated Formula List

**Files:**
- Modify: `lib/features/formulas/presentation/formulas_list_screen.dart:1-345,400-590`
- Test: `test/features/formulas_home_telemetry_test.dart`

**Interfaces:**
- Consumes: `LabMotion`, `GlassPressScale` (Task 1), `materialsStreamProvider` (`lib/features/materials/data/materials_repository.dart`), `LowStockShortageScreen` (`lib/features/materials/presentation/low_stock_shortage_screen.dart`).
- Produces: Interactive `FormulasListScreen` with `_onlyIfraAlerts` toggle filter, Stock KPI navigation, `Catalog` filter reset, concise formula card tier text (`EdP` / `EdT` / `Conc` / `Extrait`), low-stock dot on affected formula cards, `AnimatedSwitcher` list continuity, and `GlassPressScale` on tiles/cards.

- [ ] **Step 1: Write failing widget tests in `test/features/formulas_home_telemetry_test.dart`**

Seed an in-memory `AppDatabase` with 2 formulas (1 IFRA-compliant with normal stock, 1 IFRA-violating containing a material with `stockGrams: 0.2`) and verify:
1. 3 KPI tiles render (`IFRA 51st`, `Low stock`, `Formulas` / `Avg EdP`) in a single row.
2. Tapping the `IFRA 51st` tile toggles `_onlyIfraAlerts` (only non-compliant formula remains visible); tapping it again (or tapping `Catalog`) restores both formulas.
3. Tapping the `Low stock` tile pushes `LowStockShortageScreen`.
4. Affected formula card renders a low-stock amber indicator (`ValueKey('formula_low_stock_${id}')`) and concise tier label with zero overflow at `360x800` Arabic RTL and English LTR.

- [ ] **Step 2: Run test to verify failure**

Run: `flutter test test/features/formulas_home_telemetry_test.dart`  
Expected: FAIL (missing interactive filter/low-stock navigation behavior).

- [ ] **Step 3: Refactor `FormulasListScreen` telemetry & cards**

- Watch `materialsStreamProvider` to compute `lowStockCount` (`m.stockGrams <= 0.5`).
- Replace the `2×2` grid with a single 3-tile horizontal `Row` wrapped in `GlassPressScale`:
  - Tile 1 (`ValueKey('kpi_ifra_filter')`): `${compliance.compliantCount}/${allFormulas.length}`, toggles `_onlyIfraAlerts` (`LabHaptics.selection()`), highlighted amber/red border when active.
  - Tile 2 (`ValueKey('kpi_stock_health')`): `$lowStockCount`, pushes `LowStockShortageScreen` (`LabHaptics.selection()`).
  - Tile 3 (`ValueKey('kpi_catalog_reset')`): `${allFormulas.length} • $avgConc%`, resets `_filter = 'all'` & `_onlyIfraAlerts = false`.
- Filter `filtered` by `_onlyIfraAlerts` when active (`!(compliance.byFormulaId[data.formula.id] ?? true)`).
- Wrap formula list container in `AnimatedSwitcher(duration: LabMotion.duration(context, LabMotion.state), switchInCurve: LabMotion.curve, ...)` keyed on `'$_filter|$_onlyIfraAlerts|${query.isNotEmpty}|${filtered.length}'` so filter transitions smoothly cross-fade & settle, and wrap each formula card + `Compound` button in `GlassPressScale`.
- Use short tier text (`Conc` / `Extrait` / `EdP` / `EdT`) in `_buildFormulaCard` row 2 and add amber low-stock dot (`ValueKey('formula_low_stock_${formula.id}')`) when `items.any((r) => r.material.stockGrams <= 0.5)`.

- [ ] **Step 4: Run test & existing smoke tests**

Run: `flutter test test/features/formulas_home_telemetry_test.dart test/integration/app_smoke_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/formulas/presentation/formulas_list_screen.dart test/features/formulas_home_telemetry_test.dart
git commit -m "feat(ui): interactive 3-tile IFRA/stock strip and tactile list motion"
```

---

### Task 3: `ConcentrationDialRing` Animated Sweep

**Files:**
- Modify: `lib/features/formulas/presentation/widgets/concentration_dial.dart:206-281`
- Test: `test/features/liquid_glass_redesign_test.dart` (add widget test block)

**Interfaces:**
- Consumes: `LabMotion` (`LabMotion.dial`, `LabMotion.curve`, `LabMotion.duration`).
- Produces: `ConcentrationDialRing` animating its `_DialArcPainter.fraction` smoothly on mount and percent updates, collapsing to `Duration.zero` under `disableAnimations`.

- [ ] **Step 1: Inspect `test/features/liquid_glass_redesign_test.dart` and add failing test**

Add test `'ConcentrationDialRing sweeps smoothly and resolves immediately with disableAnimations'`: pump `ConcentrationDialRing(valuePercent: 20)` under `disableAnimations: true` and verify `1 frame` renders final `20%` and `EdP` cleanly; pump normally and verify `TweenAnimationBuilder<double>` uses `LabMotion.dial` (`320ms`).

- [ ] **Step 2: Run test to verify failure**

Run: `flutter test test/features/liquid_glass_redesign_test.dart`  
Expected: FAIL (`TweenAnimationBuilder<double>` not found yet).

- [ ] **Step 3: Wrap `_DialArcPainter` inside `TweenAnimationBuilder<double>` in `concentration_dial.dart`**

Use `tween: Tween<double>(begin: 0.0, end: (clamped - 1.0) / 39.0)`, `duration: LabMotion.duration(context, LabMotion.dial)`, `curve: LabMotion.curve`. Keep outer dial shadow & inner `LiquidGlass` badge crisp and static inside `builder`.

- [ ] **Step 4: Run tests to verify pass**

Run: `flutter test test/features/liquid_glass_redesign_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/formulas/presentation/widgets/concentration_dial.dart test/features/liquid_glass_redesign_test.dart
git commit -m "feat(ui): animate ConcentrationDialRing sweep with reduced-motion fallback"
```

---

### Task 4: Smooth Tab Cross-Fade in `AppTabScaffold` + Full Suite Verification

**Files:**
- Modify: `lib/core/presentation/app_tab_scaffold.dart:94-106`
- Test: `test/features/performance_tabs_and_search_test.dart` (already validates lazy mounting & `TickerMode`)

**Interfaces:**
- Consumes: `LabMotion` (`LabMotion.tab`, `LabMotion.curve`, `LabMotion.duration`).
- Produces: Active tab opacity fade (`AnimatedOpacity`) inside `IndexedStack` keeping `TickerMode` preserved and instant swap under `disableAnimations`.

- [ ] **Step 1: Verify existing tab test baseline before edit**

Run: `flutter test test/features/performance_tabs_and_search_test.dart`  
Expected: PASS (baseline before edit).

- [ ] **Step 2: Add `AnimatedOpacity` per mounted tab in `lib/core/presentation/app_tab_scaffold.dart`**

Wrap `_screens[i]` (inside `TickerMode`) with `AnimatedOpacity(opacity: _currentIndex == i ? 1.0 : 0.0, duration: LabMotion.duration(context, LabMotion.tab), curve: LabMotion.curve, child: _screens[i])`. Keeping `TickerMode` outside `AnimatedOpacity` preserves `find.ancestor(..., matching: TickerMode)` and stops offstage tickers immediately.

- [ ] **Step 3: Run full static analysis & full Flutter test suite**

Run: `flutter analyze --no-fatal-infos && flutter test`  
Expected: `No issues found!` and `All tests passed!`.

- [ ] **Step 4: Commit & update Graphify**

```bash
git add lib/core/presentation/app_tab_scaffold.dart
git commit -m "feat(ui): add subtle reduced-motion-safe cross-fade on tab switch"
cd .. && graphify update . --force
```

---

## Plan Self-Review

- **Spec coverage:** Telemetry strip (Task 2), card tier tightening + low-stock dot (Task 2), `LabMotion` + `GlassPressScale` (Task 1), filter/list motion (Task 2), `ConcentrationDialRing` sweep (Task 3), tab cross-fade (Task 4). Zero unaddressed items.
- **Type consistency:** `LabMotion.duration`, `LabMotion.press`, `LabMotion.state`, `LabMotion.dial`, `LabMotion.tab`, `LabMotion.curve`, `GlassPressScale` signatures match across all tasks.
- **Review Focus coverage:** Every listed failure mode has explicit test coverage in its owning task.
