# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Solo artisan and bench perfumers managing their own raw aroma materials, formulas, ready fragrance oils, aging batches, pricing defaults, and backups across both mobile (at the bench) and desktop browser (over local Wi-Fi).

## Product Purpose

Perfumer's Lab provides a private, local-first perfumery workbench for formulating fragrances, tracking material stock and costs, monitoring maceration and maturation batches, and editing formulas on a desktop browser via the Local Wi-Fi Lab Web Bridge.

## Positioning

100% local-first perfumery formulation and inventory suite with zero cloud dependency, pairing a native mobile workbench with a self-hosted, PIN-authenticated two-way Wi-Fi desktop companion.

## Operating Context

- **At the lab bench (mobile):** Weighing ingredients, logging dilutions, scanning bottle/vial labels and handwritten/printed formula sheets via 100% offline on-device OCR, tracking maceration/maturation check-ins, and starting the Local Wi-Fi Lab Web Bridge via QR code and 4-digit PIN.
- **At the desk (browser):** Managing large material catalogs, bulk formula entry (including Smart Paste), reviewing olfactory pyramid balance, editing ready oils, and exporting/restoring JSON or ZIP backups over the local LAN.

## Capabilities and Constraints

- **Offline & Local-Only:** Zero external network or CDN dependencies in the mobile app (including on-device ML Kit OCR) and the embedded `assets/web/lab_bridge.html` companion.
- **Multilingual & Bidirectional:** Full English, Arabic, French, and Italian support with mixed RTL/LTR material and formula names (`dir="auto"`).
- **Two-Way Live Sync:** Real-time WebSocket synchronization (`ws`) and REST CRUD backed by local SQLite/Drift storage.
- **Security:** 4-digit pairing PIN with rate-limited lockout (`429` after 5 failed attempts / 30s) and bearer/token authorization on all API and WebSocket endpoints.

## Brand Commitments

- **Platform Craft:** Apple HIG Liquid Glass (`liquid_glass_easy` on mobile; translucent frosted functional chrome over calm analytical lab surfaces on web) as explicitly committed by the product owner.
- **Accessibility:** Readable contrast across dark and light modes, `prefers-reduced-transparency` and `prefers-contrast` support, and full RTL/LTR layout parity.

## Evidence on Hand

- Mobile app source: `lib/` (`lib/features/materials/`, `lib/features/formulas/`, `lib/features/ready_oils/`, `lib/features/aging/`, `lib/features/costing/`, `lib/features/utilities/`)
- Offline OCR service & label parser: `lib/core/services/lab_ocr_service.dart`, `lib/core/utils/ocr_picker_helper.dart`
- Local Wi-Fi Web Bridge server & SPA: `lib/core/services/lab_web_bridge_service.dart`, `assets/web/lab_bridge.html`, `lib/features/utilities/presentation/lab_web_bridge_screen.dart`
- Localized copy: `lib/l10n/app_en.arb`, `app_ar.arb`, `app_fr.arb`, `app_it.arb`

## Product Principles

1. **Bench-First Privacy:** Perfumer formulas and costs never leave the user's device or local Wi-Fi network.
2. **Same Depth Everywhere:** Desktop companion views expose full formulation, material, ready oil, and aging detail rather than stripped-down summaries.
3. **Calm Precision:** Dense lab telemetry stays scannable and distraction-free under real lighting and mixed-language inputs.
4. **Resilient Sync:** Edits on phone or browser stay consistent without data loss.
