# Formulas Lab Home & Purposeful Motion Design Spec

**Date:** 2026-12-16  
**Branch:** `feat/v1.0.5-liquid-glass-ui`  
**Chosen Approach:** Approach (A) — Interactive Studio Telemetry Row + Tactile Cards & Purposeful Motion  

---

## 1. Intent & Why

Users open the app on `Formulas Lab` primarily to **browse all their formulas and check material stock readiness and IFRA compliance at a glance**.  
Today:
- The `2×2` KPI block consumes ~35% of the viewport with passive read-only numbers (`Ready` only checks `>= 950 ppt`, ignoring actual `stockGrams` shortages).
- Tapping KPIs performs no filter or drill-down action.
- Card line 2 truncates the pyramid breakdown (`5T/12H/...`) next to `1000.0 ppt`.
- Controls and transitions have zero tactile motion feedback, making filter switches and page opens feel static.

## 2. Goals, Non-Goals & Anti-Goals

- **Goals:**
  1. Condense the top telemetry into a **single interactive 3-tile row** surfacing **IFRA compliance**, **Live Stock health (`<= 0.5g` shortages)**, and **Formulas / Avg EdP summary** at a glance — freeing vertical room for formula cards.
  2. Make telemetry actionable: tapping **IFRA** toggles an inline `IFRA Violations` filter; tapping **Low Stock** opens `LowStockShortageScreen`; tapping **Formulas** resets filters.
  3. Surface a concise per-formula low-stock cue (`low` indicator) on cards whose ingredients are below `0.5g`, and eliminate `5T/12H/...` ellipsis truncation.
  4. Introduce **5 declared, interruptible micro-motion moments** grounded in Apple HIG `Motion` and `motion-and-haptics` principles, using a single `LabMotion` token/fallback helper.

- **Non-Goals:**
  - Changing the floating bottom dock, its contextual `+` button (kept amber), or `More` glass popover.
  - Database schema changes or new external dependencies (`pubspec.yaml` stays unchanged).
  - Swipe-to-compound gestures on formula cards (rejected with Approach B to preserve simplicity and RTL/LTR clarity).

- **Anti-Goals:**
  - Ambient infinite loops (`repeat()`), elastic/bouncy overshoot curves (`Curves.bounceOut`/`elasticOut`), input-blocking celebration overlays, or text/contrast changes only legible mid-animation.

## 3. Architecture & UI Changes

### A. Interactive 3-Tile Studio Strip (`formulas_list_screen.dart`)
Replace the `2×2` KPI grid with one balanced horizontal `Row` of 3 `LiquidGlass` tiles (`~82px` height):
1. **IFRA 51st (`<compliant>/<total>`):** Shows green when all compliant, muted amber/red accent when violations exist. **Tap:** toggles inline `_onlyIfraAlerts` filter with subtle highlighted border + `LabHaptics.selection()`.
2. **Stock (`<lowCount> low` / `All ok`):** Watches `materialsStreamProvider` (`m.stockGrams <= 0.5`, matching `MaterialsListScreen`). **Tap:** pushes `LowStockShortageScreen` via `CupertinoPageRoute`.
3. **Catalog (`<total>` / `<avgConc>% EdP`):** Shows total trials and average diluted EdP %. **Tap:** resets `_filter = 'all'` and `_onlyIfraAlerts = false`.

### B. Compact Formula Cards (`formulas_list_screen.dart`)
- Shorten row-2 tier label (`EdP`, `EdT`, `Conc`, `Extrait` instead of full `Eau de Parfum`) so `<tier> • <conc>% • <n> mats • <T/H/B>` displays without cutting off beside `<totalPpt> ppt`.
- Add a subtle amber low-stock dot/icon beside the IFRA icon on cards where `data.items.any((r) => r.material.stockGrams <= 0.5)`.

### C. Motion Primitives (`lib/core/theme/lab_motion.dart`)
Centralize motion tokens and `MediaQuery.disableAnimationsOf(context)` handling in one helper (`LabMotion`) so feature widgets never hardcode ad-hoc durations or ignore reduced motion:
- Durations: `press = 110ms`, `state = 200ms`, `dial = 320ms`, `tab = 160ms`.
- Curve: `LabMotion.curve = Curves.easeOutCubic`.
- `LabMotion.duration(BuildContext, Duration)` returns `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is `true`.
- `GlassPressScale` widget: wraps clickable glass cards/tiles/pills with immediate `Listener` pointer-down press transform (`Scale 0.975`, `LabMotion.press`), reverting on pointer-up/cancel, bypassed cleanly under reduced motion.

## 4. Motion Moment Catalog

| Moment | Trigger | Visual Change | Duration & Curve | Haptic Slot | Reduced-Motion Fallback |
|---|---|---|---|---|---|
| Press | Pointer down on card / KPI / pill | Scale `1.0 → 0.975` | `110ms`, `easeOutCubic` | None on down (`LabHaptics.selection()` once on tap commit) | `Duration.zero` (instant tap, no scale) |
| Filter Sort | Segment / IFRA filter / search change | Cross-fade + subtle vertical slide (`AnimatedSwitcher` + `AnimatedSize`) | `200ms`, `easeOutCubic` | `LabHaptics.selection()` once on segment/KPI tap | Instant swap (`Duration.zero`) |
| Telemetry Load | KPI values resolve from stream | Smooth numeric fade/settle | `200ms`, `easeOutCubic` | None | Final value rendered immediately |
| Dial Sweep | `ConcentrationDialRing` first build or % change | Arc sweeps smoothly `0 → target` (`TweenAnimationBuilder`) | `320ms`, `easeOutCubic` | `LabHaptics.selection()` on dial slider change | Instant final arc angle (`Duration.zero`) |
| Tab Cross-Fade | Switching dock tabs in `AppTabScaffold` | Subtle `AnimatedOpacity` (`0.0 → 1.0`) per active `IndexedStack` layer | `160ms`, `easeOutCubic` | `LabHaptics.selection()` on dock tap | Instant tab switch (`Duration.zero`) |

## 5. Constraints & Verification Plan

- Preserves existing `IndexedStack` + `TickerMode` lazy-mounting guarantees (`performance_tabs_and_search_test.dart` must continue passing).
- All text sizes, touch targets (`>= 44px`), and WCAG contrast stay compliant in Dark & Light themes and RTL Arabic.
- Verification:
  - Unit/widget tests for `LabMotion` reduced-motion `Duration.zero` behavior, `GlassPressScale` rendering, KPI IFRA filtering, Low Stock KPI navigation, and `ConcentrationDialRing` animation settling.
  - Full `flutter analyze --no-fatal-infos` (0 issues) and `flutter test` (`100%` passing).
