import 'dart:convert';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum AppThemeMode { system, light, dark }

enum PricingMode { multiplier, marginPercent }

const List<String> kSupportedCurrencies = [
  'USD',
  'EGP',
  'SAR',
  'AED',
  'EUR',
];

const List<int> kStandardBottleSizesMl = [10, 30, 50, 100];

const Map<int, double> kDefaultBottlePackagingCosts = {
  10: 0.0,
  30: 0.0,
  50: 0.0,
  100: 0.0,
};

const List<(String code, String nativeLabel)> kSupportedAppLanguages = [
  ('en', 'English'),
  ('ar', 'العربية'),
  ('fr', 'Français'),
  ('it', 'Italiano'),
];

const List<String> kSupportedOdorTaxonomies = [
  'givudan',
  'perfumersworld',
  'scentree',
];

class PricingDefaults {
  final String currencyCode;
  final double alcoholCostPerLiter;
  final double defaultAlcoholDensity;
  final double defaultOilDensityFallback;
  final double solventCostPerGram;
  final Map<int, double> bottlePackagingCosts;
  final PricingMode defaultPricingMode;
  final double defaultMultiplier;
  final double defaultMarginPercent;

  const PricingDefaults({
    this.currencyCode = 'USD',
    this.alcoholCostPerLiter = 0.0,
    this.defaultAlcoholDensity = 0.81,
    this.defaultOilDensityFallback = 0.95,
    this.solventCostPerGram = 0.0,
    this.bottlePackagingCosts = kDefaultBottlePackagingCosts,
    this.defaultPricingMode = PricingMode.multiplier,
    this.defaultMultiplier = 2.5,
    this.defaultMarginPercent = 60.0,
  });

  double get alcoholCostPerGram =>
      (alcoholCostPerLiter.isFinite &&
              alcoholCostPerLiter > 0 &&
              defaultAlcoholDensity.isFinite &&
              defaultAlcoholDensity > 0)
          ? alcoholCostPerLiter / (1000.0 * defaultAlcoholDensity)
          : 0.0;

  PricingDefaults sanitized() {
    final validCurrency =
        kSupportedCurrencies.contains(currencyCode) ? currencyCode : 'USD';
    final safeAlcoholCost =
        (alcoholCostPerLiter.isFinite && alcoholCostPerLiter >= 0)
            ? alcoholCostPerLiter
            : 0.0;
    final safeAlcoholDensity =
        (defaultAlcoholDensity.isFinite && defaultAlcoholDensity > 0)
            ? defaultAlcoholDensity
            : 0.81;
    final safeOilDensity =
        (defaultOilDensityFallback.isFinite && defaultOilDensityFallback > 0)
            ? defaultOilDensityFallback
            : 0.95;
    final safeSolventCost =
        (solventCostPerGram.isFinite && solventCostPerGram >= 0)
            ? solventCostPerGram
            : 0.0;
    final safeMultiplier = defaultMultiplier.isFinite
        ? (defaultMultiplier < 1.0 ? 1.0 : defaultMultiplier)
        : 2.5;
    final safeMargin = defaultMarginPercent.isFinite
        ? defaultMarginPercent.clamp(0.0, 95.0).toDouble()
        : 60.0;

    final cleanedPackaging = <int, double>{
      for (final size in kStandardBottleSizesMl) size: 0.0,
    };
    for (final entry in bottlePackagingCosts.entries) {
      if (entry.key > 0) {
        cleanedPackaging[entry.key] =
            (entry.value.isFinite && entry.value >= 0) ? entry.value : 0.0;
      }
    }

    return PricingDefaults(
      currencyCode: validCurrency,
      alcoholCostPerLiter: safeAlcoholCost,
      defaultAlcoholDensity: safeAlcoholDensity,
      defaultOilDensityFallback: safeOilDensity,
      solventCostPerGram: safeSolventCost,
      bottlePackagingCosts: Map<int, double>.unmodifiable(cleanedPackaging),
      defaultPricingMode: defaultPricingMode,
      defaultMultiplier: safeMultiplier,
      defaultMarginPercent: safeMargin,
    );
  }

  PricingDefaults copyWith({
    String? currencyCode,
    double? alcoholCostPerLiter,
    double? defaultAlcoholDensity,
    double? defaultOilDensityFallback,
    double? solventCostPerGram,
    Map<int, double>? bottlePackagingCosts,
    PricingMode? defaultPricingMode,
    double? defaultMultiplier,
    double? defaultMarginPercent,
  }) {
    return PricingDefaults(
      currencyCode: currencyCode ?? this.currencyCode,
      alcoholCostPerLiter: alcoholCostPerLiter ?? this.alcoholCostPerLiter,
      defaultAlcoholDensity:
          defaultAlcoholDensity ?? this.defaultAlcoholDensity,
      defaultOilDensityFallback:
          defaultOilDensityFallback ?? this.defaultOilDensityFallback,
      solventCostPerGram: solventCostPerGram ?? this.solventCostPerGram,
      bottlePackagingCosts: bottlePackagingCosts ?? this.bottlePackagingCosts,
      defaultPricingMode: defaultPricingMode ?? this.defaultPricingMode,
      defaultMultiplier: defaultMultiplier ?? this.defaultMultiplier,
      defaultMarginPercent: defaultMarginPercent ?? this.defaultMarginPercent,
    );
  }

  Map<String, dynamic> toJson() => {
        'currencyCode': currencyCode,
        'alcoholCostPerLiter': alcoholCostPerLiter,
        'defaultAlcoholDensity': defaultAlcoholDensity,
        'defaultOilDensityFallback': defaultOilDensityFallback,
        'solventCostPerGram': solventCostPerGram,
        'bottlePackagingCosts': {
          for (final entry in bottlePackagingCosts.entries)
            entry.key.toString(): entry.value,
        },
        'defaultPricingMode': defaultPricingMode.name,
        'defaultMultiplier': defaultMultiplier,
        'defaultMarginPercent': defaultMarginPercent,
      };

  factory PricingDefaults.fromJson(Map<String, dynamic> json) {
    final rawCurrency = json['currencyCode'] as String?;
    final rawMode = json['defaultPricingMode'] as String?;
    final mode = PricingMode.values.firstWhere(
      (e) => e.name == rawMode,
      orElse: () => PricingMode.multiplier,
    );

    final packaging = <int, double>{
      for (final size in kStandardBottleSizesMl) size: 0.0,
    };
    final rawPkg = json['bottlePackagingCosts'];
    if (rawPkg is Map) {
      for (final entry in rawPkg.entries) {
        final size = int.tryParse(entry.key.toString());
        final val = entry.value;
        if (size != null && size > 0 && val is num) {
          packaging[size] = val.toDouble();
        }
      }
    }

    double readDouble(String key, double fallback) {
      final raw = json[key];
      return raw is num ? raw.toDouble() : fallback;
    }

    return PricingDefaults(
      currencyCode: rawCurrency ?? 'USD',
      alcoholCostPerLiter: readDouble('alcoholCostPerLiter', 0.0),
      defaultAlcoholDensity: readDouble('defaultAlcoholDensity', 0.81),
      defaultOilDensityFallback: readDouble('defaultOilDensityFallback', 0.95),
      solventCostPerGram: readDouble('solventCostPerGram', 0.0),
      bottlePackagingCosts: packaging,
      defaultPricingMode: mode,
      defaultMultiplier: readDouble('defaultMultiplier', 2.5),
      defaultMarginPercent: readDouble('defaultMarginPercent', 60.0),
    ).sanitized();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PricingDefaults &&
        other.currencyCode == currencyCode &&
        other.alcoholCostPerLiter == alcoholCostPerLiter &&
        other.defaultAlcoholDensity == defaultAlcoholDensity &&
        other.defaultOilDensityFallback == defaultOilDensityFallback &&
        other.solventCostPerGram == solventCostPerGram &&
        mapEquals(other.bottlePackagingCosts, bottlePackagingCosts) &&
        other.defaultPricingMode == defaultPricingMode &&
        other.defaultMultiplier == defaultMultiplier &&
        other.defaultMarginPercent == defaultMarginPercent;
  }

  @override
  int get hashCode => Object.hash(
        currencyCode,
        alcoholCostPerLiter,
        defaultAlcoholDensity,
        defaultOilDensityFallback,
        solventCostPerGram,
        Object.hashAllUnordered(
          bottlePackagingCosts.entries.map((e) => Object.hash(e.key, e.value)),
        ),
        defaultPricingMode,
        defaultMultiplier,
        defaultMarginPercent,
      );
}

class AppPreferences {
  final AppThemeMode themeMode;
  final String localeCode;
  final String odorTaxonomy;
  final PricingDefaults pricingDefaults;
  final bool biometricLockEnabled;

  const AppPreferences({
    this.themeMode = AppThemeMode.dark,
    this.localeCode = 'en',
    this.odorTaxonomy = 'givudan',
    this.pricingDefaults = const PricingDefaults(),
    this.biometricLockEnabled = false,
  });

  Locale get locale => Locale(localeCode);

  AppPreferences copyWith({
    AppThemeMode? themeMode,
    String? localeCode,
    String? odorTaxonomy,
    PricingDefaults? pricingDefaults,
    bool? biometricLockEnabled,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      odorTaxonomy: odorTaxonomy ?? this.odorTaxonomy,
      pricingDefaults: pricingDefaults ?? this.pricingDefaults,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'localeCode': localeCode,
        'odorTaxonomy': odorTaxonomy,
        'pricingDefaults': pricingDefaults.toJson(),
        'biometricLockEnabled': biometricLockEnabled,
      };

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = AppThemeMode.values.firstWhere(
      (e) => e.name == modeName,
      orElse: () => AppThemeMode.dark,
    );
    final code = json['localeCode'] as String? ?? 'en';
    final validCode =
        kSupportedAppLanguages.any((l) => l.$1 == code) ? code : 'en';
    final tax = json['odorTaxonomy'] as String? ?? 'givudan';
    final validTax =
        kSupportedOdorTaxonomies.contains(tax) ? tax : 'givudan';

    final rawPricing = json['pricingDefaults'];
    final pricing = rawPricing is Map<String, dynamic>
        ? PricingDefaults.fromJson(rawPricing)
        : (rawPricing is Map
            ? PricingDefaults.fromJson(Map<String, dynamic>.from(rawPricing))
            : const PricingDefaults());

    return AppPreferences(
      themeMode: mode,
      localeCode: validCode,
      odorTaxonomy: validTax,
      pricingDefaults: pricing,
      biometricLockEnabled: json['biometricLockEnabled'] == true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppPreferences &&
        other.themeMode == themeMode &&
        other.localeCode == localeCode &&
        other.odorTaxonomy == odorTaxonomy &&
        other.pricingDefaults == pricingDefaults &&
        other.biometricLockEnabled == biometricLockEnabled;
  }

  @override
  int get hashCode => Object.hash(
    themeMode,
    localeCode,
    odorTaxonomy,
    pricingDefaults,
    biometricLockEnabled,
  );
}

class AppPreferencesNotifier extends Notifier<AppPreferences> {
  final AppPreferences? _preloaded;

  AppPreferencesNotifier([this._preloaded]);

  @override
  AppPreferences build() {
    final preloaded = _preloaded;
    if (preloaded != null) return preloaded;
    Future.microtask(_load);
    return const AppPreferences();
  }

  static Future<File> defaultPrefsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'app_prefs.json'));
  }

  static Future<AppPreferences?> _tryReadPrefs({
    Future<File> Function()? fileResolver,
  }) async {
    try {
      final file = await (fileResolver ?? defaultPrefsFile)();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, dynamic>) {
        return AppPreferences.fromJson(decoded);
      }
      if (decoded is Map) {
        return AppPreferences.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Ignore corrupt or unavailable storage in headless/test contexts.
    }
    return null;
  }

  static Future<AppPreferences> loadInitial({
    Future<File> Function()? fileResolver,
  }) async =>
      await _tryReadPrefs(fileResolver: fileResolver) ?? const AppPreferences();

  Future<void> _load() async {
    final loaded = await _tryReadPrefs();
    if (loaded != null && ref.mounted) {
      state = loaded;
    }
  }

  Future<void> _persist(AppPreferences next) async {
    try {
      final file = await defaultPrefsFile();
      await file.writeAsString(jsonEncode(next.toJson()));
    } catch (_) {}
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    state = next;
    await _persist(next);
  }

  Future<void> setLocaleCode(String code) async {
    final valid = kSupportedAppLanguages.any((l) => l.$1 == code) ? code : 'en';
    final next = state.copyWith(localeCode: valid);
    state = next;
    await _persist(next);
  }

  Future<void> setOdorTaxonomy(String taxonomy) async {
    final valid =
        kSupportedOdorTaxonomies.contains(taxonomy) ? taxonomy : 'givudan';
    final next = state.copyWith(odorTaxonomy: valid);
    state = next;
    await _persist(next);
  }

  Future<void> setPricingDefaults(PricingDefaults next) async {
    final sanitized = next.sanitized();
    final updated = state.copyWith(pricingDefaults: sanitized);
    state = updated;
    await _persist(updated);
  }

  Future<void> setBiometricLockEnabled(bool enabled) async {
    final updated = state.copyWith(biometricLockEnabled: enabled);
    state = updated;
    await _persist(updated);
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
