# Feature #3: Local Wi-Fi Lab Web Bridge (Full Two-Way Sync) Design

**Date:** 2026-12-08
**Status:** Draft (Pending Builder Check & User Approval)
**Goal:** Enable full two-way, real-time editing of Perfumer Lab data (Materials, Formulas & Ingredients, Ready Oils, Aging Batches & Evaluations, Pricing Defaults, and JSON/ZIP Backups) from any desktop/laptop browser on the same local Wi-Fi network without internet access or cloud accounts.

---

## 1. Intent & Why

Typing long formulas, updating dozens of raw material prices/stock levels, and managing backups on a mobile keyboard is slow. By hosting a PIN-protected local `shelf` + WebSocket server inside the app while on the same Wi-Fi network, the perfumer can work comfortably from a PC browser with instant two-way synchronization back to the phone.

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- **Full-coverage two-way LAN server (`shelf` + `shelf_router` + `shelf_web_socket`):** Bind to `0.0.0.0` on port `8484` (falling back to an ephemeral port if `8484` is in use), displaying the device's LAN IPv4 URL, QR code (`pretty_qr_code`), and a 4-digit session PIN in `LabWebBridgeScreen`.
- **100% Offline Single-Page Web UI:** Serve a self-contained HTML/CSS/JS asset (`assets/web/lab_bridge.html`) with zero external CDN dependencies, supporting both LTR and RTL cleanly.
- **Real-time Two-Way Sync via WebSockets:** Subscribe to Drift tables (`materials`, `formulas`, `formulaItems`, `readyOils`, `agingBatches`, `agingEvaluations`) and `appPreferencesProvider`, broadcasting lightweight JSON `sync` notifications over `shelf_web_socket` whenever data changes on the phone or browser.
- **Complete Lab Entities + Backups:** Support creating/updating/deleting Materials, Formulas (+ line items & `FormulaTextParser` smart paste), Ready Oils, Aging Batches (both active & completed + evaluations), Costing/Pricing Defaults, and downloading/restoring `.json` and `.zip` backups (`LabBackupService`).
- **Screen-Awake Active Session:** Keep the phone screen awake via `wakelock_plus` only while the server is running and release cleanly on stop/dispose.
- **Full Localization:** Localize all Flutter UI labels in `LabUtilitiesScreen` and `LabWebBridgeScreen` across `en`, `ar`, `fr`, and `it`.

### Non-Goals
- Public internet hosting, HTTPS certificates, cloud sync, or multi-user permissions.
- Persistent Android foreground-service background daemon when the user leaves/stops the bridge screen.

### Anti-Goals
- Never bypass repository single-write-path transactions or `PRAGMA foreign_keys = ON`.
- Never expose unauthenticated read/write HTTP or WebSocket endpoints on LAN.
- Never make outbound internet requests or depend on external web CDNs.

## 3. Constraints & Platform Requirements

- **Dependencies (`pubspec.yaml`):** Add `shelf: ^1.4.3`, `shelf_router: ^1.1.5`, and `shelf_web_socket: ^3.0.0`.
- **Android & iOS Manifest/Plist:**
  - Add `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` strictly for binding the local LAN HTTP/WebSocket server in Release builds (the app continues to make zero outbound internet requests).
  - Add `NSLocalNetworkUsageDescription` to `ios/Runner/Info.plist` so iOS 14+ allows local LAN browser connections cleanly.
- **Conflict Resolution:** Mutations run inside Drift `db.transaction(...)` with **server-receipt-order Last-Write-Wins** (setting `updatedAt = DateTime.now()` on tables that carry `updatedAt`, with no v5 schema migration needed), and WebSocket `sync` broadcasts keep phone and browser state aligned in real time. Deleting/updating missing IDs returns `404` cleanly rather than throwing unhandled exceptions or creating orphaned FK rows.

## 4. Security & Authentication Flow

1. Starting the bridge generates a random 4-digit PIN via `Random.secure()` and an in-memory session secret.
2. `GET /` serves the login/app shell (`assets/web/lab_bridge.html`).
3. `POST /api/auth` validates `{ "pin": "1234" }`:
   - On match: returns `{ "token": "<random-session-token>" }`.
   - After 5 consecutive failed attempts: locks `POST /api/auth` for 30 seconds (`429 Too Many Requests`).
4. All `/api/*` endpoints (except `/api/auth`) require `Authorization: Bearer <token>` (or `?token=<token>` for browser file downloads), and `/ws` WebSocket upgrades require `?token=<token>`. Unauthenticated requests return `401 Unauthorized`.

## 5. Architecture & Endpoints

- **`lib/core/services/lab_web_bridge_service.dart`:** Pure server/controller layer accepting `AppDatabase`, `MaterialsRepository`, `FormulasRepository`, `ReadyOilsRepository`, `AgingRepository`, `LabBackupService`, `AppPreferencesNotifier`, and an `htmlLoader` callback (defaults to `rootBundle.loadString('assets/web/lab_bridge.html')` so tests can inject a stub or real asset cleanly).
  - `GET /api/snapshot` — Full JSON snapshot (materials, formulas + items, readyOils, all agingBatches [active + completed] with their agingEvaluations, pricingDefaults, appVersion).
  - `POST /api/materials`, `PUT /api/materials/<id>`, `DELETE /api/materials/<id>`
  - `POST /api/formulas`, `PUT /api/formulas/<id>`, `DELETE /api/formulas/<id>`
  - `POST /api/formulas/<id>/items`, `POST /api/formulas/<id>/smart-paste`, `DELETE /api/formula-items/<itemId>`
  - `POST /api/ready-oils`, `PUT /api/ready-oils/<id>`, `DELETE /api/ready-oils/<id>`
  - `POST /api/aging-batches`, `POST /api/aging-batches/<id>/evaluations`, `POST /api/aging-batches/<id>/complete`, `DELETE /api/aging-batches/<id>`
  - `PUT /api/pricing-defaults`
  - `GET /api/backup/json`, `GET /api/backup/zip`, `POST /api/backup/restore` (accepts `.json` or `.zip` bytes via `LabBackupService.decodeBackupBytes` + `importBackupMap`)
  - `GET /ws` — WebSocket stream emitting `{ "type": "sync", "reason": "<entity>" }` whenever Drift tables or preferences update, plus supporting ping/pong keepalive.
- **`lib/features/utilities/presentation/lab_web_bridge_screen.dart`:** Liquid Glass screen showing server status, LAN URL(s), QR code, 4-digit PIN, connected client count, Start/Stop toggle, and `wakelock_plus` lifecycle management.
- **`lib/features/utilities/presentation/lab_utilities_screen.dart`:** Add a new utility tile linking to `LabWebBridgeScreen`.
- **`assets/web/lab_bridge.html`:** Clean, self-contained tabbed SPA (Materials, Formulas + Smart Paste, Ready Oils, Aging, Pricing & Backups) communicating via `fetch` + `WebSocket`.

## 6. Verification Plan
- Automated server + DB integration tests binding `LabWebBridgeService` on `InternetAddress.loopbackIPv4:0` with `AppDatabase(NativeDatabase.memory())`:
  - PIN auth success, `401` unauthorized rejection, and 5-attempt `429` lockout.
  - Full two-way CRUD for Materials, Formulas/Items/Smart Paste, Ready Oils, Aging Batches/Evaluations, and Pricing Defaults.
  - JSON & ZIP backup download + restore round-trip through HTTP endpoints.
  - Real `WebSocket` client receiving `sync` events when DB rows are inserted/updated on the phone side.
- `flutter analyze --no-fatal-infos` + full `flutter test`.
