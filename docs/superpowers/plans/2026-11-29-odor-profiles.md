# Odor Profiles & Sub-Profiles Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

- [ ] **Task 1: Bundle odor taxonomies in `assets/data/` & `pubspec.yaml`**
  - Add Givaudan, PerfumersWorld, and Scentree JSON datasets under `assets/data/`.
- [ ] **Task 2: Build `OdorCatalogService`, `CustomOdorStore`, & `AppPreferences.odorTaxonomy`**
  - Parse all 3 taxonomies cleanly, persist user-created primary families & secondary facets (pointing to any existing primary family with custom color) in `custom_odor_profiles.json`, expose `MaterialOdorSelection` serializer/deserializer for `Materials.odorProfilesJson`, and pure `computeFormulaOdorBreakdown(...)` for formula profiling.
- [ ] **Task 3: Build `OdorProfilePickerSheet` + manual creation modal**
  - Switch between Givaudan / PerfumersWorld / Scentree, search primary/secondary odors, multi-select facets per family, and manually create either a new primary family OR a secondary sub-profile attached to an existing primary family with custom color selection.
- [ ] **Task 4: Integrate into `CreateMaterialSheet`, `MaterialDetailSheet`, `MaterialsListScreen`, `LabUtilitiesScreen`, & `FormulaDetailScreen`**
  - Read/write `odorProfilesJson`, search materials by odor family/facet, render colored odor chips on Material Detail, switch default taxonomy in Lab Utilities, and render Formula Odor Profile bar/breakdown on `FormulaDetailScreen`.
- [ ] **Task 5: Localize UI strings (EN/AR/FR/IT), write unit/widget tests, & run `flutter analyze && flutter test`**
