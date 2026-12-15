# Local Wi-Fi Lab Web Bridge Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a PIN-authenticated, two-way real-time local Wi-Fi web server (`shelf` + `shelf_router` + `shelf_web_socket`) and an offline SPA (`assets/web/lab_bridge.html`) so users can edit Materials, Formulas (+ Smart Paste), Ready Oils, Aging Batches/Evaluations, Pricing Defaults, and JSON/ZIP Backups live from a desktop browser.

**Architecture:** `LabWebBridgeService` binds `0.0.0.0:8484` (ephemeral fallback if busy), issues bearer session tokens via `POST /api/auth` protected by a 4-digit PIN with 5-attempt / 30s lockout, routes all mutations through existing repositories (`MaterialsRepository`, `FormulasRepository`, `ReadyOilsRepository`, `AgingRepository`, `LabBackupService`, `AppPreferencesNotifier`) using server-receipt-order Last-Write-Wins, and broadcasts WebSocket `sync` frames on `/ws` whenever Drift tables or preferences update. `LabWebBridgeScreen` manages server lifecycle, `WakelockPlus`, QR display (`pretty_qr_code`), and LAN IPv4 discovery.

**Tech Stack:** Flutter, Dart 3, Riverpod 3.x, Drift (`NativeDatabase`, SQLite `foreign_keys = ON`), `shelf: ^1.4.3`, `shelf_router: ^1.1.5`, `shelf_web_socket: ^3.0.0`, `wakelock_plus`, `pretty_qr_code`, `flutter_test`.

**Spec:** [2026-12-08-local-wifi-lab-bridge-design.md](../specs/2026-12-08-local-wifi-lab-bridge-design.md)

## Global Constraints

- Add `shelf: ^1.4.3`, `shelf_router: ^1.1.5`, and `shelf_web_socket: ^3.0.0` in `pubspec.yaml`; make zero outbound internet requests and keep `assets/web/lab_bridge.html` 100% free of external CDN `<script>`/`<link>` tags.
- Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` and `NSLocalNetworkUsageDescription` to `ios/Runner/Info.plist`.
- Route all writes through repository transactions preserving `PRAGMA foreign_keys = ON` without changing Drift `schemaVersion` (`4`); return `404` on missing IDs and `400` on invalid payloads.
- Require PIN authentication (`POST /api/auth`) before issuing bearer tokens; reject unauthenticated `/api/*` and `/ws` requests with `401`, and lock out after 5 consecutive failed PIN attempts for 30 seconds (`429`).
- Maintain `flutter analyze --no-fatal-infos` clean and support all 4 locales (`en`, `ar`, `fr`, `it`) with RTL safety.

## Review Focus

1. Brute-force PIN lockout & recovery: 5 consecutive bad PIN attempts on `POST /api/auth` return `429 Too Many Requests` for 30s; once the lockout window expires (clock-injected for tests), valid PIN auth succeeds and resets failure count.
2. Busy port fallback: if preferred port `8484` is already bound, `LabWebBridgeService.start()` binds cleanly to port `0` (ephemeral) instead of throwing `SocketException`.
3. Missing/stale entity IDs & malformed payloads: `PUT`/`DELETE` on non-existent material/formula/readyOil/agingBatch IDs return HTTP `404`; invalid JSON or corrupt `.zip`/`.json` backup uploads return `400` cleanly without crashing the server or corrupting the DB.
4. `WakelockPlus` & server cleanup on route pop: exiting `LabWebBridgeScreen` (`dispose()`) or tapping Stop must disable wakelock and stop the server/WebSocket subscriptions without post-dispose `setState()` or leaked sockets.
5. Offline web UI integrity: `assets/web/lab_bridge.html` must work offline with zero external CDN URLs and support both LTR and RTL text cleanly.

---

### Task 1: Dependencies, Platform Permissions, Backup Byte Builders & Auth/WS Server Core

**Files:**
- Modify: `perfumery app/pubspec.yaml`
- Modify: `perfumery app/android/app/src/main/AndroidManifest.xml:1-10`
- Modify: `perfumery app/ios/Runner/Info.plist`
- Modify: `perfumery app/lib/core/services/lab_backup_service.dart:20-92`
- Create: `perfumery app/lib/core/services/lab_web_bridge_service.dart`
- Create: `perfumery app/assets/web/lab_bridge.html` (minimal valid shell placeholder replaced in Task 3)
- Test: `perfumery app/test/core/services/lab_web_bridge_test.dart`

**Interfaces:**
- Produces:
  - `LabBackupService.buildBackupJsonString()` & `LabBackupService.buildBackupZipBytes()`
  - `LabWebBridgeState` (`isRunning`, `port`, `urls`, `pin`, `connectedClients`, `error`)
  - `LabWebBridgeService` with `start({InternetAddress? bindAddress, int preferredPort = 8484, Future<String> Function()? htmlLoader, DateTime Function()? clock})`, `stop()`, `GET /`, `POST /api/auth`, `GET /api/snapshot`, `GET /ws`
- Consumes: `AppDatabase`, `MaterialsRepository`, `FormulasRepository`, `ReadyOilsRepository`, `AgingRepository`, `LabBackupService`, `AppPreferencesNotifier`.

- [ ] **Step 1: Add packages & platform permissions (`pubspec.yaml`, `AndroidManifest.xml`, `Info.plist`) and run `flutter pub get`**

- Add `shelf: ^1.4.3`, `shelf_router: ^1.1.5`, `shelf_web_socket: ^3.0.0`, and asset entry `- assets/web/lab_bridge.html` to `pubspec.yaml`.
- Add `<uses-permission android:name="android.permission.INTERNET"/>` in `AndroidManifest.xml`.
- Add `NSLocalNetworkUsageDescription` key/string in `ios/Runner/Info.plist`.
- Create minimal `assets/web/lab_bridge.html` placeholder (`<!doctype html><html><body>Perfumer Lab Bridge</body></html>`) so `flutter pub get` and asset bundling succeed immediately.

- [ ] **Step 2: Write the failing auth, snapshot, port-fallback & WebSocket test**

In `test/core/services/lab_web_bridge_test.dart`:
- Test `POST /api/auth` with wrong PIN 5 times -> 6th returns `429`, advance injected clock +31s -> valid PIN returns `200` with `token`.
- Test unauthenticated `GET /api/snapshot` and `/ws` -> `401`.
- Test authenticated `GET /api/snapshot` returns `{materials, formulas, readyOils, agingBatches, agingEvaluations, pricingDefaults}`.
- Test real `WebSocket.connect` to `/ws?token=...` receives `{ "type": "sync" }` when a material is inserted into `AppDatabase(NativeDatabase.memory())`.
- Test busy preferred port binds cleanly via ephemeral fallback (`port != busyPort && port > 0`).

- [ ] **Step 3: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: FAIL because `LabWebBridgeService` does not exist yet.

- [ ] **Step 4: Extract `LabBackupService.buildBackupJsonString()` / `buildBackupZipBytes()` and implement `LabWebBridgeService` core**

- In `lab_backup_service.dart`, extract `_buildBackupPayloadMap()`, `buildBackupJsonString()`, and `buildBackupZipBytes()` so `exportDatabaseBackup()` / `exportZipBackup()` and `LabWebBridgeService` share one code path.
- In `lab_web_bridge_service.dart`, implement `LabWebBridgeService` with `Random.secure()` 4-digit PIN, session bearer token map, brute-force lockout (`5` failures -> `30s`), CORS/no-cache headers for LAN browser, `GET /`, `POST /api/auth`, `GET /api/snapshot`, `GET /ws` watching Drift tables (`materials`, `formulas`, `formulaItems`, `readyOils`, `agingBatches`, `agingEvaluations`) + `ref.listen(appPreferencesProvider, ...)` broadcasting debounced (`50ms`) `sync` JSON frames.

- [ ] **Step 5: Run tests to verify pass and commit**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: PASS

```bash
git add "perfumery app/pubspec.yaml" "perfumery app/pubspec.lock" \
  "perfumery app/android/app/src/main/AndroidManifest.xml" "perfumery app/ios/Runner/Info.plist" \
  "perfumery app/assets/web/lab_bridge.html" "perfumery app/lib/core/services/lab_backup_service.dart" \
  "perfumery app/lib/core/services/lab_web_bridge_service.dart" \
  "perfumery app/test/core/services/lab_web_bridge_test.dart"
git commit -m "feat(bridge): add LAN shelf/ws server core, auth lockout, and platform permissions"
```

---

### Task 2: Full Two-Way REST Endpoints (Materials, Formulas, Ready Oils, Aging, Pricing, Backups)

**Files:**
- Modify: `perfumery app/lib/core/services/lab_web_bridge_service.dart`
- Modify: `perfumery app/test/core/services/lab_web_bridge_test.dart`

**Interfaces:**
- Produces: All REST endpoints from Spec §5 (`materials`, `formulas`, `items`, `smart-paste`, `ready-oils`, `aging-batches`, `evaluations`, `complete`, `pricing-defaults`, `backup/json`, `backup/zip`, `backup/restore`).
- Consumes: `FormulaTextParser.parseLines`, `MaterialsRepository`, `FormulasRepository`, `ReadyOilsRepository`, `AgingRepository`, `LabBackupService`, `AppPreferencesNotifier`.

- [ ] **Step 1: Write failing REST CRUD & backup round-trip tests**

Append tests to `test/core/services/lab_web_bridge_test.dart` covering:
- Materials: `POST /api/materials`, `PUT /api/materials/<id>`, `DELETE /api/materials/<id>`, plus `404` on unknown ID and `400` on missing `name`.
- Formulas: `POST /api/formulas`, `PUT /api/formulas/<id>`, `POST /api/formulas/<id>/items`, `POST /api/formulas/<id>/smart-paste` (using `FormulaTextParser`), `DELETE /api/formula-items/<itemId>`, `DELETE /api/formulas/<id>`, `404` on unknown formula/item ID.
- Ready Oils: `POST` / `PUT` / `DELETE /api/ready-oils`.
- Aging: `POST /api/aging-batches`, `POST /api/aging-batches/<id>/evaluations`, `POST /api/aging-batches/<id>/complete`, `DELETE /api/aging-batches/<id>`.
- Pricing: `PUT /api/pricing-defaults` persists via `AppPreferencesNotifier.setPricingDefaults`.
- Backups: `GET /api/backup/json`, `GET /api/backup/zip`, `POST /api/backup/restore` (valid ZIP restores rows; corrupt bytes return `400`).

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: FAIL with `404` on unimplemented endpoints.

- [ ] **Step 3: Implement all REST endpoints in `lab_web_bridge_service.dart`**

Implement clean JSON validation helpers (`_readJsonBody`, `400` on invalid JSON/missing required fields, `404` when target entity ID is not found) and delegate writes to repositories inside transactions where needed (`MaterialsRepository.createOrUpdateMaterial`, `deleteMaterial`, `FormulasRepository.createFormula`, `updateFormula`, `addFormulaItemsBatch`, `removeFormulaItem`, `deleteFormula`, `ReadyOilsRepository.createOrUpdateReadyOil`, `deleteReadyOil`, `AgingRepository.updateAgingBatch`, `logEvaluation`, `completeAgingBatch`, `deleteAgingBatch`, `AppPreferencesNotifier.setPricingDefaults`, `LabBackupService.buildBackupJsonString`, `buildBackupZipBytes`, `decodeBackupBytes`, `importBackupMap`).

- [ ] **Step 4: Run tests to verify pass and commit**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: PASS

```bash
git add "perfumery app/lib/core/services/lab_web_bridge_service.dart" \
  "perfumery app/test/core/services/lab_web_bridge_test.dart"
git commit -m "feat(bridge): implement full two-way REST API for lab entities and backups"
```

---

### Task 3: Offline Two-Way Single-Page Web Companion (`assets/web/lab_bridge.html`)

**Files:**
- Modify: `perfumery app/assets/web/lab_bridge.html`
- Modify: `perfumery app/test/core/services/lab_web_bridge_test.dart`

**Interfaces:**
- Produces: Complete offline HTML/CSS/JS SPA communicating with Task 1 & 2's `/api/auth`, `/api/snapshot`, `/ws`, and REST mutation endpoints.

- [ ] **Step 1: Write failing offline-SPA verification test**

Add test in `test/core/services/lab_web_bridge_test.dart` reading real `assets/web/lab_bridge.html` and verifying:
- `GET /` serves the HTML (`200`, `text/html`).
- Zero external CDN references (`http://` or `https://` inside `<script` or `<link`).
- Contains PIN auth form, WebSocket `/ws` connection, and UI sections for Materials, Formulas (including Smart Paste), Ready Oils, Aging, Pricing Defaults, and JSON/ZIP Backups.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: FAIL because `assets/web/lab_bridge.html` is still the minimal placeholder.

- [ ] **Step 3: Build `assets/web/lab_bridge.html`**

Build a crisp, responsive, offline-only single-page web app with:
- Clean Liquid-Glass-inspired dark UI, `dir="auto"` inputs for mixed Arabic/English material & formula names.
- PIN login screen -> saves session token in `sessionStorage` -> connects `WebSocket` (`ws://.../ws?token=...`) with auto-reconnect indicator and live `sync` refresh.
- 5 tabs: Materials (search, inline stock/cost edit, create/delete), Formulas (select formula, edit meta, add/remove items, Smart Paste textarea), Ready Oils (create/edit/delete), Aging (active & completed batches, log evaluation, mark complete, delete), Pricing & Backups (edit pricing defaults, download `.json`/`.zip`, upload `.json`/`.zip` restore).

- [ ] **Step 4: Run test to verify pass and commit**

Run: `cd "perfumery app" && flutter test test/core/services/lab_web_bridge_test.dart`
Expected: PASS

```bash
git add "perfumery app/assets/web/lab_bridge.html" "perfumery app/test/core/services/lab_web_bridge_test.dart"
git commit -m "feat(bridge): build offline two-way Lab Web Companion SPA"
```

---

### Task 4: Localization (EN/AR/FR/IT), `LabWebBridgeScreen` & `LabUtilitiesScreen` Integration

**Files:**
- Modify: `perfumery app/lib/l10n/app_en.arb`, `app_ar.arb`, `app_fr.arb`, `app_it.arb` (+ generated `app_localizations*.dart` via `flutter gen-l10n`)
- Create: `perfumery app/lib/features/utilities/presentation/lab_web_bridge_screen.dart`
- Modify: `perfumery app/lib/features/utilities/presentation/lab_utilities_screen.dart`
- Test: `perfumery app/test/features/lab_web_bridge_screen_test.dart`

**Interfaces:**
- Produces: `LabWebBridgeScreen`, `labWebBridgeProvider` (`NotifierProvider<LabWebBridgeService, LabWebBridgeState>`), localized bridge labels across all 4 languages, and utility tile in `LabUtilitiesScreen`.
- Consumes: `LabWebBridgeService`, `PrettyQrView.data`, `WakelockPlus`.

- [ ] **Step 1: Write failing widget test (`test/features/lab_web_bridge_screen_test.dart`)**

Test `LabWebBridgeScreen` in both English and Arabic RTL (`Locale('ar')`):
- Stopped state shows localized Start button (`Start Wi-Fi Bridge` / `تشغيل جسر Wi-Fi`).
- Running state (overriding provider or starting real loopback bridge) shows LAN URL, 4-digit PIN, `PrettyQrView`, connected clients count, and Stop button.
- Disposing/leaving screen invokes stop/wakelock cleanup cleanly without exceptions.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd "perfumery app" && flutter test test/features/lab_web_bridge_screen_test.dart`
Expected: FAIL because `LabWebBridgeScreen` and ARB keys do not exist yet.

- [ ] **Step 3: Add EN/AR/FR/IT l10n keys, run `flutter gen-l10n`, implement `LabWebBridgeScreen`, and wire into `LabUtilitiesScreen`**

- Add l10n keys across all 4 ARBs and run `flutter gen-l10n`.
- Implement `LabWebBridgeScreen` with `LiquidGlass` cards, Start/Stop button, QR card (`PrettyQrView.data`), copyable LAN URL, large mono 4-digit PIN, connected client count badge, and `WakelockPlus.enable()`/`disable()` safely guarded with `try/catch` (in case headless tests run without platform channel) and `dispose()` cleanup.
- Add `LabUtilitiesScreen` tile opening `LabWebBridgeScreen`.

- [ ] **Step 4: Run focused tests, analyzer, and full suite**

Run:
`cd "perfumery app" && flutter analyze --no-fatal-infos && flutter test`
Expected: `No issues found!` and all tests passing.

- [ ] **Step 5: Commit**

```bash
git add "perfumery app/lib/l10n/" "perfumery app/lib/features/utilities/presentation/lab_web_bridge_screen.dart" \
  "perfumery app/lib/features/utilities/presentation/lab_utilities_screen.dart" \
  "perfumery app/test/features/lab_web_bridge_screen_test.dart"
git commit -m "feat(bridge): add LabWebBridgeScreen, 4-language l10n, and Utilities navigation"
```
