# Design Spec: Smooth 60fps Scrolling & Liquid Glass Controls

**Date:** 2026-12-03
**Status:** Pending Approval

## 1. Intent & Why
Eliminate severe scroll lag/jank across all list screens and modals while preserving the current visual appearance of the app, and upgrade search bars, segmented controls, and action buttons so every interactive control feels cohesive with the **Liquid Glass UI** aesthetic (in both Light and Dark modes, and RTL/LTR).

## 2. Goals, Non-Goals & Constraints
- **Goals:**
  - Smooth, jank-free scrolling (60/120fps) on `FormulasListScreen`, `MaterialsListScreen`, `ReadyOilsListScreen`, `CostingDashboardScreen`, `AgingDashboardScreen`, `LabUtilitiesScreen`, `OdorCategoriesManagerSheet`, `IfraReferenceSheet`, and all modals.
  - Preserve the existing card geometry, spacing, typography, colors, and RTL layout ("الاحتفاظ بالشكل كما هو").
  - Upgrade search bars, segmented controls/tabs, and action buttons to translucent Liquid Glass surfaces with specular borders.
- **Non-Goals:**
  - Changing app navigation, business logic, database schemas, or localization strings.
  - Re-introducing per-card `BackdropFilter` / `GlassContainer` inside scrolling lists.
- **Constraints:**
  - Keep `GlassTabBar.bottom` (`app_tab_scaffold.dart`) and fixed top navigation bars using live Liquid Glass blur.
  - Keep all existing widget tests and smoke tests passing (`flutter analyze` clean, `flutter test` passing).

## 3. Chosen Approach (Option 1)
We considered three approaches:
1. **Option 1 (Selected): Live Liquid Glass on fixed bars + Lightweight Frosted Glass on scrolling cards & controls.**
   - *Trade-off:* Removes per-card live `BackdropFilter` GPU passes during scroll while visually matching the frosted translucent card look (translucent gradient/fill + specular border + soft shadow).
2. *Option 2 (Rejected): Shared `LiquidGlassLayer` + reduced blur.* Still incurs heavy offscreen shader compositing on mid-range Android GPUs with many visible cards.
3. *Option 3 (Rejected): Structural tweaks only (`RepaintBoundary` + lazy lists).* Leaves per-card `useOwnLayer: true` shaders active, so scroll lag persists.

## 4. Architecture & Component Design

### A. Scrolling Performance
1. **`LiquidGlass` (`lib/core/theme/liquid_glass.dart`)**:
   - Default scrolling cards (`useShader: false` by default, or `LiquidGlass.static` / lightweight mode) render a high-craft **lightweight frosted glass** surface:
     - Subtle vertical/diagonal translucent gradient (`0xB8FFFFFF` -> `0x8AFFFFFF` in Light, `0x7A182436` -> `0x58121B2B` in Dark)
     - Crisp specular border (`0xCCFFFFFF` in Light, `0x33FFFFFF` in Dark, `0.75px`)
     - Soft single-pass shadow (only when needed, tuned to avoid heavy offscreen blur cost)
   - Keep `useShader: true` opt-in for **non-scrolling / fixed** focal surfaces (e.g., `GlassTabBar.bottom`, floating bottom action bars).
2. **`LiquidGlassBackground` (`lib/core/theme/liquid_glass.dart`)**:
   - Wrap the static gradient + `_AmbientGlowOrb` stack in `RepaintBoundary` so scrolling foregrounds never force the ambient background to repaint.
3. **Lazy List Construction**:
   - Ensure long lists in `OdorCategoriesManagerSheet`, `FormulaDetailScreen`, and `CostingDashboardScreen` use lazy `SliverList` / `ListView.builder` where appropriate rather than eager `...items.map(...)` columns inside `ListView`.

### B. Liquid Glass Controls (Search, Selection, Buttons)
Create/standardize reusable Liquid Glass control styles in `lib/core/theme/liquid_glass.dart` (or `core/widgets/`) so every screen matches seamlessly:
1. **Search Bars (`LiquidGlassSearchField` / unified `CupertinoSearchTextField` decoration)**:
   - Capsule shape (`borderRadius: 16` or pill), translucent frosted fill (`0x99FFFFFF` Light / `0x4D1E293B` Dark), subtle specular border (`0xCCFFFFFF` Light / `0x2EFFFFFF` Dark), and accent border highlight on focus — replacing flat opaque `secondarySystemGroupedBackground` boxes.
2. **Segmented Controls / Selection Pills (`LiquidGlassSegmentedControl` / styled `CupertinoSlidingSegmentedControl`)**:
   - Translucent frosted glass outer track (`0x66FFFFFF` Light / `0x38141F30` Dark) with a hairline specular border, and a glossy tinted-glass active pill (subtle gradient + inner top highlight + soft accent shadow) instead of a flat opaque white track.
3. **Action Buttons (`LiquidGlassButton` / unified button styling)**:
   - **Primary action** (e.g., `تحضير`, `تخفيف وتعبئة (EdP)`, `الوزن والتحضير`): Pill/rounded capsule (`borderRadius: 14`) with rich translucent accent gradient (`accent` -> slightly deeper accent), crisp specular top/outer rim, and subtle glow shadow.
   - **Secondary action** (e.g., `فحص`, `تعديل`, `تعديل بيانات المادة`, `+ مادة`): Frosted translucent glass surface with specular border and accent text/icon.
   - **Destructive action** (e.g., `حذف المادة`): Soft tinted red translucent glass (`systemRed` at low alpha) with subtle red specular rim.

## 5. Verification Plan
- `flutter analyze` (0 issues)
- `flutter test` (all 61+ tests passing)
- Build debug APK, install on connected Android phone, and verify smooth scrolling + visual Light/Dark Liquid Glass consistency across Formulas, Materials, Ready Oils, Costing, Aging, Utilities, and Material Detail.
