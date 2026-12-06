<p align="center">
  <img src="docs/images/app_icon.png" width="140" alt="Perfumer Lab Icon" />
</p>

<h1 align="center">Perfumer Lab</h1>

<p align="center">
  An offline-first mobile workspace for artisanal perfumers and fragrance formulators built with Flutter, Drift (SQLite), Riverpod, and a native <strong>Liquid Glass UI</strong>.
</p>

<p align="center">
  <a href="../../releases/latest"><strong>Download Android V1.0.3 (APK)</strong></a> •
  <a href="../../issues/new?template=bug_report.md">Report a Bug</a> •
  <a href="../../issues/new?template=feedback.md">Share Feedback</a>
</p>

<p align="center">
  <sub>Liquid Glass UI • 60fps Smooth Scrolling • Light &amp; Dark Modes • English, العربية (RTL), Français, Italiano</sub>
</p>

---

## What's New in V1.0.3

- **2-Stage Guided Bench Compounding**: Set your target batch quantity first, inspect required ingredients and low-stock warnings in the Prep Checklist, then weigh one material at a time with pre-filled targets, `g` ↔ `ml` toggle, automatic screen **Wakelock**, and live **BLE Scale** support (`universal_ble`).
- **Offline PDF Formula Sheets & Bottle QR Labels**: Generate and share A4 Formula & IFRA 51st Compliance PDFs (with bundled offline NotoSans + NotoSansArabic fonts), generate/print Bottle QR Labels (`pretty_qr_code`), and scan material QR/barcodes (`mobile_scanner`).
- **Perfumer Workbench Tools**:
  - **Dilution Maker**: Prepare `10%` / `1%` / custom dilutions in DPG/Ethanol/TEC/IPM and atomically deduct neat stock.
  - **Accords & Explode Accord**: Save formulas as reusable Accords, insert them, or explode them into constituent raw materials for accurate IFRA/costing.
  - **Smart Paste & Normalize 1,000 ppt**: Paste text ingredient lists matched via typo-tolerant **Fuzzy Search** (`fuzzy`) and normalize any formula to `1,000.00 ppt`.
  - **Compare Formulas, Odor Radar & Stability Advisor**: Side-by-side PPT/pyramid diffing, interactive Odor Profile Radar Chart, and automated discoloration/oxidation/cloudiness advisories.
  - **Maceration Helper (w/w% in grams) & Blotter Timer**: Exact scale weights for alcohol & distilled water finishing, plus a stopwatch with `30m` / `4h` evaporation stage reminders.
- **Inventory Exports, Backups, Security & Notifications**: Export `.xlsx` (`excel_plus`) & `.csv`, export compressed `.zip` backups (`archive`), Low-Stock Shopping List share, local aging/low-stock notifications (`flutter_local_notifications`), compressed blotter photos (`image_picker` + `flutter_image_compress_lite`), **Biometric App Lock** (`local_auth`), standalone Language page, **iOS 26 Liquid Glass Floating Popover Menus**, and Liquid Glass **Skeleton Load Pages**.

---

## What's New in V1.0.2

- **Liquid Glass UI Overhaul**: Frosted translucent surfaces, specular borders, unified Liquid Glass search capsules, segmented controls, action pills, and floating `GlassTabBar` across all 6 tabs and modal sheets.
- **Smooth 60fps Scrolling**: Eliminated per-card live shader overhead in scrollable lists, isolated ambient background layers, and converted long taxonomy lists to lazy builders.
- **Full Localization & RTL Polish**: Complete Arabic (RTL), English, French, and Italian translations, proper bidirectional CAS/IUPAC/formula-title handling, and clean GHS safety badges.
- **Costing & Pricing Engine**: Live inventory valuation charts, per-formula/ready-oil COGS & bottle pricing overrides, and multiplier/margin modes.

---

## Features & Screenshots

### 1. Formulas Studio & Bench Compounding
Formulate in parts-per-thousand (PPT), inspect live Top / Heart / Base olfactory pyramid distribution, validate IFRA 51st compliance per product category (`Cat 1`–`Cat 12`), and execute guided **Bench Compounding** batches with atomic stock deduction.

<p align="center">
  <img src="docs/images/formulas_list.png" width="240" alt="Formulas List" />
  <img src="docs/images/formula_detail.png" width="240" alt="Formula Detail & Pyramid" />
  <img src="docs/images/bench_compounding.png" width="240" alt="Bench Compounding" />
</p>

---

### 2. Raw Materials Organ & Hidden 7,406-CAS Auto-Lookup
Track dilutions, solvents, density, stock mass, cost per gram, and custom odor profiles. When adding a material, typing a **CAS number** automatically queries an offline **7,406-CAS** reference database (+1,303 alternate CAS numbers) to suggest `Ideal Max %` and **GHS Safety Classifications** (`Flammable`, `Irritant`, `Health Hazard`, `Environmental`, `Corrosive`, `Acute Toxic`) — without cluttering your personal inventory list.

<p align="center">
  <img src="docs/images/materials_list.png" width="260" alt="Raw Materials Organ" />
  <img src="docs/images/create_material.png" width="260" alt="Create Material & CAS Auto-Lookup" />
</p>

---

### 3. Official IFRA 51st Amendment Library
Search all **263 IFRA Standards** across all **18 categories** (`Cat 1`–`Cat 12`) and **302 Natural Complex Substances (NCS)** with constituent mappings completely offline inside Lab Utilities.

<p align="center">
  <img src="docs/images/ifra_library.png" width="260" alt="IFRA 51st Library" />
</p>

---

### 4. Ready Oils & Bottling
Calculate final dilution ratios, concentrate weights, alcohol/carrier volumes, and bottling batches.

<p align="center">
  <img src="docs/images/ready_oils.png" width="260" alt="Ready Oils & Bottling" />
</p>

---

### 5. Costing & Bottle Pricing
Track total lab inventory value (Raw Materials vs. Ready Oils), configure default solvent costs and currencies (`USD`, `EUR`, `GBP`, `EGP`, etc.), and calculate per-bottle retail pricing with multiplier or margin targets.

<p align="center">
  <img src="docs/images/costing_dashboard.png" width="260" alt="Costing &amp; Bottle Pricing" />
</p>

---

### 6. Aging & Maceration Tracker
Log compounding batches and record olfactive evaluations over time as your blends mature.

<p align="center">
  <img src="docs/images/aging_dashboard.png" width="260" alt="Aging & Maceration Tracker" />
</p>

---

### 7. Lab Utilities, Odor Taxonomy & Backups
Alcohol gauging & proof calculator, solvent mass/density converter, IFRA 51st browser, customizable Odor Categories manager (with bundled Givaudan / PerfumersWorld / ScenTree presets), and JSON/CSV database backup export.

<p align="center">
  <img src="docs/images/lab_utilities.png" width="260" alt="Lab Utilities" />
</p>

---

## Try the Beta (Android)

1. Download the latest `app-release.apk` (`V1.0.3`) from the **[Releases](../../releases/latest)** page.
2. Open the APK on your Android device (if **Google Play Protect** asks to scan the app because it is installed outside the Play Store, tap **Scan app** to complete installation).
3. Please share your experience or report bugs via **[GitHub Issues](../../issues/new/choose)**!

## Build from Source

Requires Flutter SDK (Dart `^3.14.0`).

```bash
flutter pub get
flutter test
flutter build apk --release
```
