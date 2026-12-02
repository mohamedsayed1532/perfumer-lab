# Smooth 60fps Scrolling & Liquid Glass Controls Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Eliminate scroll jank across all list screens while preserving the exact card look, and unify search bars, segmented controls, and action buttons under the Liquid Glass aesthetic.

**Architecture:** Switch scrolling `LiquidGlass` cards from per-card `BackdropFilter` (`GlassContainer(useOwnLayer: true)`) to a zero-shader frosted-glass gradient + specular border (`useShader: false` default) while keeping live Liquid Glass on fixed bars (`GlassTabBar.bottom`, navigation bars), isolate `LiquidGlassBackground` with `RepaintBoundary`, and introduce three reusable Liquid Glass control primitives (`LiquidGlassSearchField`, `LiquidGlassSegmentedControl`, `LiquidGlassButton`) applied across all tabs and modals.

**Tech Stack:** Flutter, `cupertino_ui`, `liquid_glass_widgets`, Riverpod, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-03-scroll-perf-and-liquid-glass-controls-design.md`

## Global Constraints
- Preserve existing card geometry, spacing, typography, color palette, and RTL/LTR layout.
- Keep `GlassTabBar.bottom` (`app_tab_scaffold.dart`) and fixed top navigation bars using live Liquid Glass.
- Do not introduce per-card `BackdropFilter` or `GlassContainer(useOwnLayer: true)` inside scrolling lists.
- Maintain `flutter analyze` with 0 issues and all existing tests (`test/`) passing.

## Review Focus
- **44px minimum touch target** on `LiquidGlassButton` and `LiquidGlassSegmentedControl` items in RTL & LTR.
- **Light & Dark theme contrast** on translucent search, segmented, and button surfaces (text & icons must remain clearly legible).
- **Focus & keyboard behavior** inside `LiquidGlassSearchField` (focus ring updates cleanly without rebuilding the whole list).
- **Empty / long-label truncation** inside `LiquidGlassSegmentedControl` (`maxLines: 1`, `overflow: TextOverflow.ellipsis`).
- **Destructive button legibility** (`حذف المادة`) in both Light and Dark mode.

---

### Task 1: Optimize `LiquidGlass` & `LiquidGlassBackground` + Add Liquid Glass Control Primitives

**Files:**
- Modify: `lib/core/theme/liquid_glass.dart`
- Test: `test/core/theme/liquid_glass_controls_test.dart`

**Interfaces:**
- Produces in `lib/core/theme/liquid_glass.dart`:
  - `LiquidGlass({..., bool useShader = false})` (lightweight frosted gradient + specular border + soft shadow when `useShader == false`, keeping `GlassContainer` when `useShader == true`)
  - `LiquidGlassBackground({required Widget child})` (with `RepaintBoundary` around ambient background stack)
  - `enum LiquidGlassButtonStyle { primary, secondary, destructive }`
  - `class LiquidGlassButton extends StatelessWidget` (`onPressed`, `child`, `style`, `padding`, `borderRadius`, `minHeight = 44.0`)
  - `class LiquidGlassSearchField extends StatelessWidget` (`controller`, `focusNode`, `placeholder`, `onChanged`, `onSubmitted`)
  - `class LiquidGlassSegmentedControl<T extends Object> extends StatelessWidget` (`groupValue`, `children`, `onValueChanged`, `padding`)

- [ ] **Step 1: Write the failing widget test for Liquid Glass controls and zero-shader scrolling cards**

Create `test/core/theme/liquid_glass_controls_test.dart` testing:
1. `LiquidGlass` default renders without `BackdropFilter` (0 `BackdropFilter` descendants).
2. `LiquidGlassSearchField` renders placeholder, accepts text input via `tester.enterText`, and invokes `onChanged`.
3. `LiquidGlassSegmentedControl<String>` renders options and invokes `onValueChanged` on tap.
4. `LiquidGlassButton` renders `primary`, `secondary`, and `destructive` styles with `>= 44.0` height and fires `onPressed`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/theme/liquid_glass_controls_test.dart`
Expected: FAIL (new classes not defined yet, `LiquidGlass` still uses `BackdropFilter` by default).

- [ ] **Step 3: Implement updates in `lib/core/theme/liquid_glass.dart`**

1. Set `this.useShader = false` as default on `LiquidGlass`, and enhance the `!useShader` branch with a subtle frosted translucent `LinearGradient` (`0xCCFFFFFF` -> `0x99FFFFFF` Light, `0x7A182436` -> `0x58121B2B` Dark), `0.75px` specular border (`0xCCFFFFFF` Light / `0x33FFFFFF` Dark), and soft shadow.
2. Wrap the `IgnorePointer` ambient orb stack in `LiquidGlassBackground` with `RepaintBoundary`.
3. Implement `LiquidGlassButton`, `LiquidGlassSearchField`, and `LiquidGlassSegmentedControl<T>` using `AppColors.accent`, `AppColors.label`, `AppColors.tertiaryLabel`, and `CupertinoColors.systemRed`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/core/theme/liquid_glass_controls_test.dart`
Expected: PASS (all 4 test cases pass).

---

### Task 2: Convert Eager Long Lists to Lazy Builders

**Files:**
- Modify: `lib/features/materials/presentation/widgets/odor_categories_manager_sheet.dart:160-235`
- Test: `test/core/services/odor_catalog_service_test.dart`

**Interfaces:**
- Consumes: `LiquidGlass`, `LiquidGlassBackground` from Task 1.

- [ ] **Step 1: Inspect `OdorCategoriesManagerSheet` list body (`lines 160-235`)**

Confirm how header stat cards, empty state, and `...families.map(...)` are structured inside `ListView`.

- [ ] **Step 2: Convert `OdorCategoriesManagerSheet` to `CustomScrollView` + `SliverList.builder`**

Keep the 2x2 stat cards in a `SliverToBoxAdapter` and render `families` lazily via `SliverList(delegate: SliverChildBuilderDelegate(...))` with bottom padding `SliverToBoxAdapter(child: SizedBox(height: 36))`.

- [ ] **Step 3: Run odor catalog tests to verify no regression**

Run: `flutter test test/core/services/odor_catalog_service_test.dart`
Expected: PASS.

---

### Task 3: Upgrade Search Bars & Segmented Controls Across Screens & Modals

**Files:**
- Modify (Search Bars):
  - `lib/features/materials/presentation/materials_list_screen.dart`
  - `lib/features/costing/presentation/costing_dashboard_screen.dart`
  - `lib/features/utilities/presentation/ifra_reference_sheet.dart`
  - `lib/features/materials/presentation/widgets/odor_profile_picker_sheet.dart`
- Modify (Segmented Controls):
  - `lib/features/formulas/presentation/formulas_list_screen.dart`
  - `lib/features/formulas/presentation/formula_detail_screen.dart`
  - `lib/features/formulas/presentation/create_formula_sheet.dart`
  - `lib/features/formulas/presentation/add_or_edit_ingredient_sheet.dart`
  - `lib/features/materials/presentation/materials_list_screen.dart`
  - `lib/features/materials/presentation/widgets/odor_categories_manager_sheet.dart`
  - `lib/features/costing/presentation/costing_dashboard_screen.dart`
  - `lib/features/costing/presentation/bottle_pricing_detail_sheet.dart`
  - `lib/features/costing/presentation/pricing_settings_sheet.dart`
  - `lib/features/aging/presentation/aging_dashboard_screen.dart`
  - `lib/features/aging/presentation/edit_aging_batch_sheet.dart`
  - `lib/features/aging/presentation/add_evaluation_sheet.dart`
  - `lib/features/utilities/presentation/lab_utilities_screen.dart`
  - `lib/features/utilities/presentation/solvent_density_sheet.dart`
  - `lib/features/utilities/presentation/ifra_reference_sheet.dart`

**Interfaces:**
- Consumes: `LiquidGlassSearchField`, `LiquidGlassSegmentedControl` from Task 1.

- [ ] **Step 1: Replace the 4 `CupertinoSearchTextField` usages with `LiquidGlassSearchField`**

Preserve existing `focusNode`, `controller`, `placeholder`, and `onChanged` callbacks in all 4 files.

- [ ] **Step 2: Replace `CupertinoSlidingSegmentedControl` tracks with `LiquidGlassSegmentedControl`**

Update the main 6 tab screens and modal sheets so every segmented track uses the frosted glass track and glossy active pill while keeping existing segment keys/labels.

- [ ] **Step 3: Run `flutter analyze` and widget tests**

Run: `flutter analyze && flutter test test/integration/app_smoke_test.dart test/features/costing_screen_test.dart test/features/create_material_sheet_test.dart`
Expected: `No issues found!` and all tests PASS.

---

### Task 4: Upgrade Card & Detail Action Buttons + Full Verification & Device Check

**Files:**
- Modify:
  - `lib/features/formulas/presentation/formulas_list_screen.dart` (`Compound`, `Inspector`)
  - `lib/features/formulas/presentation/formula_detail_screen.dart` (`+ Ingredient`, `Scale & Compound`)
  - `lib/features/ready_oils/presentation/ready_oils_screen.dart` (`Dilute & Bottle`, `Edit`)
  - `lib/features/materials/presentation/material_detail_sheet.dart` (`Edit Material`, `Delete Material`)
  - `lib/features/aging/presentation/aging_batch_detail_sheet.dart` (`Edit Batch`)

**Interfaces:**
- Consumes: `LiquidGlassButton`, `LiquidGlassButtonStyle` from Task 1.

- [ ] **Step 1: Replace flat card/detail action buttons with `LiquidGlassButton`**

Apply `LiquidGlassButtonStyle.primary`, `.secondary`, and `.destructive` across the 5 files above, preserving icons, labels, `onPressed`, and `>= 44px` tap targets.

- [ ] **Step 2: Run full `flutter analyze && flutter test`**

Run: `flutter analyze && flutter test`
Expected: `No issues found!`, `All tests passed!`.

- [ ] **Step 3: Build debug APK, install on connected phone (`bd4d5144`), and capture verification screenshots**

Run `flutter build apk --debug && adb -s bd4d5144 install -r build/app/outputs/flutter-apk/app-debug.apk`, launch app, and inspect screenshots of Formulas, Materials, Ready Oils, Costing, and Material Detail in Light Mode to confirm visual fidelity and zero regressions.
