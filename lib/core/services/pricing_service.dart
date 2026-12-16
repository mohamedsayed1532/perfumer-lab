import 'dart:convert';
import 'dart:math' as math;

import 'app_preferences_service.dart';

/// Per-formula or per-ready-oil pricing & density overrides persisted as JSON.
class PricingOverrides {
  final PricingMode? pricingMode;
  final double? multiplier;
  final double? marginPercent;
  final Map<int, double>? bottlePackagingCosts;
  final double? customConcentrationPercent;
  final double? customWaterPercent;
  final double? customAlcoholCostPerLiter;
  final double? customAlcoholDensity;
  final double? customOilDensity;

  const PricingOverrides({
    this.pricingMode,
    this.multiplier,
    this.marginPercent,
    this.bottlePackagingCosts,
    this.customConcentrationPercent,
    this.customWaterPercent,
    this.customAlcoholCostPerLiter,
    this.customAlcoholDensity,
    this.customOilDensity,
  });

  bool get isEmpty =>
      pricingMode == null &&
      multiplier == null &&
      marginPercent == null &&
      (bottlePackagingCosts == null || bottlePackagingCosts!.isEmpty) &&
      customConcentrationPercent == null &&
      customWaterPercent == null &&
      customAlcoholCostPerLiter == null &&
      customAlcoholDensity == null &&
      customOilDensity == null;

  bool get hasOverrides => !isEmpty;

  PricingOverrides copyWith({
    PricingMode? pricingMode,
    bool clearPricingMode = false,
    double? multiplier,
    bool clearMultiplier = false,
    double? marginPercent,
    bool clearMarginPercent = false,
    Map<int, double>? bottlePackagingCosts,
    bool clearBottlePackagingCosts = false,
    double? customConcentrationPercent,
    bool clearCustomConcentrationPercent = false,
    double? customWaterPercent,
    bool clearCustomWaterPercent = false,
    double? customAlcoholCostPerLiter,
    bool clearCustomAlcoholCostPerLiter = false,
    double? customAlcoholDensity,
    bool clearCustomAlcoholDensity = false,
    double? customOilDensity,
    bool clearCustomOilDensity = false,
  }) {
    return PricingOverrides(
      pricingMode: clearPricingMode ? null : (pricingMode ?? this.pricingMode),
      multiplier: clearMultiplier ? null : (multiplier ?? this.multiplier),
      marginPercent:
          clearMarginPercent ? null : (marginPercent ?? this.marginPercent),
      bottlePackagingCosts: clearBottlePackagingCosts
          ? null
          : (bottlePackagingCosts ?? this.bottlePackagingCosts),
      customConcentrationPercent: clearCustomConcentrationPercent
          ? null
          : (customConcentrationPercent ?? this.customConcentrationPercent),
      customWaterPercent: clearCustomWaterPercent
          ? null
          : (customWaterPercent ?? this.customWaterPercent),
      customAlcoholCostPerLiter: clearCustomAlcoholCostPerLiter
          ? null
          : (customAlcoholCostPerLiter ?? this.customAlcoholCostPerLiter),
      customAlcoholDensity: clearCustomAlcoholDensity
          ? null
          : (customAlcoholDensity ?? this.customAlcoholDensity),
      customOilDensity: clearCustomOilDensity
          ? null
          : (customOilDensity ?? this.customOilDensity),
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (pricingMode != null) map['pricingMode'] = pricingMode!.name;
    if (multiplier != null) map['multiplier'] = multiplier;
    if (marginPercent != null) map['marginPercent'] = marginPercent;
    if (bottlePackagingCosts != null && bottlePackagingCosts!.isNotEmpty) {
      map['bottlePackagingCosts'] = {
        for (final entry in bottlePackagingCosts!.entries)
          entry.key.toString(): entry.value,
      };
    }
    if (customConcentrationPercent != null) {
      map['customConcentrationPercent'] = customConcentrationPercent;
    }
    if (customWaterPercent != null) {
      map['customWaterPercent'] = customWaterPercent;
    }
    if (customAlcoholCostPerLiter != null) {
      map['customAlcoholCostPerLiter'] = customAlcoholCostPerLiter;
    }
    if (customAlcoholDensity != null) {
      map['customAlcoholDensity'] = customAlcoholDensity;
    }
    if (customOilDensity != null) {
      map['customOilDensity'] = customOilDensity;
    }
    return map;
  }

  String toJsonString() => jsonEncode(toJson());

  factory PricingOverrides.fromJson(Map<String, dynamic> json) {
    final rawMode = json['pricingMode'] as String?;
    PricingMode? mode;
    if (rawMode != null) {
      for (final candidate in PricingMode.values) {
        if (candidate.name == rawMode) {
          mode = candidate;
          break;
        }
      }
    }

    double? readFinite(String key, {double? min, double? max, bool positiveOnly = false}) {
      final raw = json[key];
      if (raw is! num) return null;
      final value = raw.toDouble();
      if (!value.isFinite) return null;
      if (positiveOnly && value <= 0) return null;
      var clamped = value;
      if (min != null && clamped < min) clamped = min;
      if (max != null && clamped > max) clamped = max;
      return clamped;
    }

    Map<int, double>? packaging;
    final rawPkg = json['bottlePackagingCosts'];
    if (rawPkg is Map) {
      final parsed = <int, double>{};
      for (final entry in rawPkg.entries) {
        final size = int.tryParse(entry.key.toString());
        final val = entry.value;
        if (size != null && size > 0 && val is num) {
          final d = val.toDouble();
          if (d.isFinite && d >= 0) {
            parsed[size] = d;
          }
        }
      }
      if (parsed.isNotEmpty) {
        packaging = Map<int, double>.unmodifiable(parsed);
      }
    }

    return PricingOverrides(
      pricingMode: mode,
      multiplier: readFinite('multiplier', min: 1.0),
      marginPercent: readFinite('marginPercent', min: 0.0, max: 95.0),
      bottlePackagingCosts: packaging,
      customConcentrationPercent:
          readFinite('customConcentrationPercent', min: 0.0, max: 100.0),
      customWaterPercent:
          readFinite('customWaterPercent', min: 0.0, max: 100.0),
      customAlcoholCostPerLiter:
          readFinite('customAlcoholCostPerLiter', min: 0.0),
      customAlcoholDensity:
          readFinite('customAlcoholDensity', positiveOnly: true),
      customOilDensity: readFinite('customOilDensity', positiveOnly: true),
    );
  }

  static PricingOverrides? tryParse(String? json) {
    if (json == null || json.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map<String, dynamic>) {
        return PricingOverrides.fromJson(decoded);
      }
      if (decoded is Map) {
        return PricingOverrides.fromJson(Map<String, dynamic>.from(decoded));
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}

/// Pure input representation of a formula line item for concentrate costing.
class FormulaCostItemInput {
  final double partsPerThousand;
  final double specifiedDilutionPercent;
  final double materialCostPerGram;
  final double materialDilutionPercent;
  final double? materialDensity;

  const FormulaCostItemInput({
    required this.partsPerThousand,
    this.specifiedDilutionPercent = 100.0,
    required this.materialCostPerGram,
    this.materialDilutionPercent = 100.0,
    this.materialDensity,
  });
}

/// Pure input representation of an inventory material or ready oil row.
class InventoryStockItem {
  final double stockGrams;
  final double costPerGram;

  const InventoryStockItem({
    required this.stockGrams,
    required this.costPerGram,
  });
}

class ConcentrateCostResult {
  final double costPerGram;
  final double costPer100Grams;
  final double autoOilDensity;
  final int unpricedItemCount;
  final double unpricedPercent;

  const ConcentrateCostResult({
    required this.costPerGram,
    required this.costPer100Grams,
    required this.autoOilDensity,
    required this.unpricedItemCount,
    required this.unpricedPercent,
  });
}

class BottleCostRow {
  final int sizeMl;
  final double oilGrams;
  final double alcoholGrams;
  final double waterGrams;
  final double oilCost;
  final double alcoholCost;
  final double packagingCost;
  final double totalCost;
  final double sellingPrice;
  final double netProfit;
  final double effectiveMarginPercent;
  final double effectiveMultiplier;

  const BottleCostRow({
    required this.sizeMl,
    required this.oilGrams,
    required this.alcoholGrams,
    required this.waterGrams,
    required this.oilCost,
    required this.alcoholCost,
    required this.packagingCost,
    required this.totalCost,
    required this.sellingPrice,
    required this.netProfit,
    required this.effectiveMarginPercent,
    required this.effectiveMultiplier,
  });
}

class InventoryValuationResult {
  final double materialsValue;
  final double readyOilsValue;
  final double totalValue;
  final int materialsCount;
  final int readyOilsCount;

  const InventoryValuationResult({
    required this.materialsValue,
    required this.readyOilsValue,
    required this.totalValue,
    required this.materialsCount,
    required this.readyOilsCount,
  });
}

/// Pure stateless calculation engine for concentrate cost, bottle pricing,
/// currency formatting, and lab inventory valuation.
class PricingService {
  const PricingService();

  static const double _fallbackAlcoholDensity = 0.81;
  static const double _fallbackOilDensity = 0.95;

  String currencySymbolFor(String code) {
    switch (code) {
      case 'EGP':
        return 'E£';
      case 'SAR':
        return 'SAR ';
      case 'AED':
        return 'AED ';
      case 'EUR':
        return '€';
      case 'USD':
      default:
        return r'$';
    }
  }

  /// Formats monetary values with a leading LTR mark (`\u200E`) so sign,
  /// currency symbol, and digits remain stable inside RTL Arabic layouts.
  String formatMoney(
    double amount,
    String currencyCode, {
    int decimals = 2,
    bool signed = false,
  }) {
    final safeDecimals = decimals < 0 ? 0 : decimals;
    final safeAmount = amount.isFinite ? amount : 0.0;
    final absFixed = safeAmount.abs().toStringAsFixed(safeDecimals);
    final zeroFixed = 0.0.toStringAsFixed(safeDecimals);
    final isZero = absFixed == zeroFixed;
    final parts = absFixed.split('.');
    final intWithCommas = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    final formatted = parts.length > 1 ? '$intWithCommas.${parts[1]}' : intWithCommas;
    final sign = isZero
        ? ''
        : (safeAmount < 0 ? '-' : (signed ? '+' : ''));
    final symbol = currencySymbolFor(currencyCode);
    return '\u200E$sign$symbol$formatted';
  }

  /// Computes effective unit cost per gram when diluting a stronger stock
  /// down to [itemSpecifiedDilutionPercent]. Values `<= 0` are treated as neat (100%).
  double effectiveMaterialCostPerGram({
    required double materialCostPerGram,
    required double materialDilutionPercent,
    required double itemSpecifiedDilutionPercent,
    double solventCostPerGram = 0.0,
  }) {
    final safeCost =
        (materialCostPerGram.isFinite && materialCostPerGram > 0)
            ? materialCostPerGram
            : 0.0;
    final safeSolvent =
        (solventCostPerGram.isFinite && solventCostPerGram > 0)
            ? solventCostPerGram
            : 0.0;
    final matDil =
        (materialDilutionPercent.isFinite && materialDilutionPercent > 0)
            ? materialDilutionPercent
            : 100.0;
    final itemDil = (itemSpecifiedDilutionPercent.isFinite &&
            itemSpecifiedDilutionPercent > 0)
        ? itemSpecifiedDilutionPercent
        : 100.0;

    if (itemDil >= matDil) {
      return safeCost;
    }
    final stockRatio = itemDil / matDil;
    return (stockRatio * safeCost) + ((1.0 - stockRatio) * safeSolvent);
  }

  ConcentrateCostResult calculateFormulaConcentrateCost({
    required List<FormulaCostItemInput> items,
    double solventCostPerGram = 0.0,
    double defaultOilDensityFallback = _fallbackOilDensity,
  }) {
    final safeFallback = (defaultOilDensityFallback.isFinite &&
            defaultOilDensityFallback > 0)
        ? defaultOilDensityFallback.clamp(0.60, 1.50).toDouble()
        : _fallbackOilDensity;

    var totalPpt = 0.0;
    var unpricedItemCount = 0;
    for (final item in items) {
      if (item.partsPerThousand.isFinite && item.partsPerThousand > 0) {
        totalPpt += item.partsPerThousand;
      }
      if (!item.materialCostPerGram.isFinite || item.materialCostPerGram <= 0) {
        unpricedItemCount += 1;
      }
    }

    if (totalPpt <= 0) {
      return ConcentrateCostResult(
        costPerGram: 0.0,
        costPer100Grams: 0.0,
        autoOilDensity: safeFallback,
        unpricedItemCount: unpricedItemCount,
        unpricedPercent: 0.0,
      );
    }

    var costPerGram = 0.0;
    var unpricedPercent = 0.0;
    var densityWeightedSum = 0.0;
    var densityTotalWeight = 0.0;

    for (final item in items) {
      final ppt =
          (item.partsPerThousand.isFinite && item.partsPerThousand > 0)
              ? item.partsPerThousand
              : 0.0;
      if (ppt <= 0) continue;

      final weightShare = ppt / totalPpt;
      final unitCost = effectiveMaterialCostPerGram(
        materialCostPerGram: item.materialCostPerGram,
        materialDilutionPercent: item.materialDilutionPercent,
        itemSpecifiedDilutionPercent: item.specifiedDilutionPercent,
        solventCostPerGram: solventCostPerGram,
      );
      costPerGram += weightShare * unitCost;

      if (!item.materialCostPerGram.isFinite || item.materialCostPerGram <= 0) {
        unpricedPercent += weightShare * 100.0;
      }

      final density = item.materialDensity;
      if (density != null && density.isFinite && density > 0) {
        densityWeightedSum += ppt * density;
        densityTotalWeight += ppt;
      }
    }

    final rawAutoDensity = densityTotalWeight > 0
        ? (densityWeightedSum / densityTotalWeight)
        : safeFallback;

    return ConcentrateCostResult(
      costPerGram: costPerGram,
      costPer100Grams: costPerGram * 100.0,
      autoOilDensity: rawAutoDensity.clamp(0.60, 1.50).toDouble(),
      unpricedItemCount: unpricedItemCount,
      unpricedPercent: unpricedPercent.clamp(0.0, 100.0).toDouble(),
    );
  }

  BottleCostRow calculateBottlePricing({
    required int sizeMl,
    required double concentrateCostPerGram,
    required double concentrationPercent,
    double waterPercent = 0.0,
    required double alcoholCostPerGram,
    required double oilDensity,
    required double alcoholDensity,
    double packagingCost = 0.0,
    required PricingMode pricingMode,
    double multiplier = 2.5,
    double marginPercent = 60.0,
  }) {
    final safeSizeMl = sizeMl > 0 ? sizeMl : 0;
    final safeConcCost =
        (concentrateCostPerGram.isFinite && concentrateCostPerGram > 0)
            ? concentrateCostPerGram
            : 0.0;
    final safeAlcCost =
        (alcoholCostPerGram.isFinite && alcoholCostPerGram > 0)
            ? alcoholCostPerGram
            : 0.0;
    final safePkgCost =
        (packagingCost.isFinite && packagingCost > 0) ? packagingCost : 0.0;
    final safeOilDensity = (oilDensity.isFinite && oilDensity > 0)
        ? oilDensity
        : _fallbackOilDensity;
    final safeAlcDensity = (alcoholDensity.isFinite && alcoholDensity > 0)
        ? alcoholDensity
        : _fallbackAlcoholDensity;

    final concClamped = concentrationPercent.isFinite
        ? concentrationPercent.clamp(0.0, 100.0).toDouble()
        : 0.0;
    final waterClamped = waterPercent.isFinite
        ? waterPercent.clamp(0.0, 100.0 - concClamped).toDouble()
        : 0.0;

    final c = concClamped / 100.0;
    final w = waterClamped / 100.0;
    final alcoholFraction = math.max(0.0, 1.0 - c - w);

    final specificVolumeMlPerGram =
        (c / safeOilDensity) + (w / 1.0) + (alcoholFraction / safeAlcDensity);

    final totalLiquidGrams =
        (specificVolumeMlPerGram.isFinite && specificVolumeMlPerGram > 0)
            ? safeSizeMl / specificVolumeMlPerGram
            : 0.0;

    final oilGrams = totalLiquidGrams * c;
    final waterGrams = totalLiquidGrams * w;
    final alcoholGrams = totalLiquidGrams * alcoholFraction;

    final oilCost = oilGrams * safeConcCost;
    final alcoholCost = alcoholGrams * safeAlcCost;
    final totalCost = oilCost + alcoholCost + safePkgCost;

    final double sellingPrice;
    switch (pricingMode) {
      case PricingMode.multiplier:
        final safeMult =
            multiplier.isFinite ? (multiplier < 1.0 ? 1.0 : multiplier) : 2.5;
        sellingPrice = totalCost * safeMult;
      case PricingMode.marginPercent:
        final safeMargin = marginPercent.isFinite
            ? marginPercent.clamp(0.0, 95.0).toDouble()
            : 60.0;
        sellingPrice = totalCost / (1.0 - (safeMargin / 100.0));
    }

    final netProfit = sellingPrice - totalCost;
    final effectiveMarginPercent =
        sellingPrice > 0 ? (netProfit / sellingPrice) * 100.0 : 0.0;
    final effectiveMultiplier =
        totalCost > 0 ? sellingPrice / totalCost : 0.0;

    return BottleCostRow(
      sizeMl: safeSizeMl,
      oilGrams: oilGrams,
      alcoholGrams: alcoholGrams,
      waterGrams: waterGrams,
      oilCost: oilCost,
      alcoholCost: alcoholCost,
      packagingCost: safePkgCost,
      totalCost: totalCost,
      sellingPrice: sellingPrice,
      netProfit: netProfit,
      effectiveMarginPercent: effectiveMarginPercent,
      effectiveMultiplier: effectiveMultiplier,
    );
  }

  List<BottleCostRow> calculateStandardBottles({
    required double concentrateCostPerGram,
    required double defaultConcentrationPercent,
    required PricingDefaults defaults,
    PricingOverrides? overrides,
    double? autoOilDensity,
    List<int> sizesMl = kStandardBottleSizesMl,
  }) {
    final concentrationPercent =
        overrides?.customConcentrationPercent ?? defaultConcentrationPercent;
    final waterPercent = overrides?.customWaterPercent ?? 0.0;
    final oilDensity = overrides?.customOilDensity ??
        autoOilDensity ??
        defaults.defaultOilDensityFallback;
    final rawAlcDensity =
        overrides?.customAlcoholDensity ?? defaults.defaultAlcoholDensity;
    final alcDensity = (rawAlcDensity.isFinite && rawAlcDensity > 0)
        ? rawAlcDensity
        : _fallbackAlcoholDensity;
    final rawAlcCostPerLiter =
        overrides?.customAlcoholCostPerLiter ?? defaults.alcoholCostPerLiter;
    final alcCostPerLiter =
        (rawAlcCostPerLiter.isFinite && rawAlcCostPerLiter >= 0)
            ? rawAlcCostPerLiter
            : 0.0;
    final alcoholCostPerGram = alcCostPerLiter / (1000.0 * alcDensity);

    final pricingMode = overrides?.pricingMode ?? defaults.defaultPricingMode;
    final multiplier = overrides?.multiplier ?? defaults.defaultMultiplier;
    final marginPercent =
        overrides?.marginPercent ?? defaults.defaultMarginPercent;

    return sizesMl.map((sizeMl) {
      final packagingCost = overrides?.bottlePackagingCosts?[sizeMl] ??
          defaults.bottlePackagingCosts[sizeMl] ??
          0.0;
      return calculateBottlePricing(
        sizeMl: sizeMl,
        concentrateCostPerGram: concentrateCostPerGram,
        concentrationPercent: concentrationPercent,
        waterPercent: waterPercent,
        alcoholCostPerGram: alcoholCostPerGram,
        oilDensity: oilDensity,
        alcoholDensity: alcDensity,
        packagingCost: packagingCost,
        pricingMode: pricingMode,
        multiplier: multiplier,
        marginPercent: marginPercent,
      );
    }).toList();
  }

  InventoryValuationResult calculateInventoryValuation({
    required List<InventoryStockItem> materials,
    required List<InventoryStockItem> readyOils,
  }) {
    double sumStockValue(List<InventoryStockItem> items) {
      var total = 0.0;
      for (final item in items) {
        final stock = (item.stockGrams.isFinite && item.stockGrams > 0)
            ? item.stockGrams
            : 0.0;
        final cost = (item.costPerGram.isFinite && item.costPerGram > 0)
            ? item.costPerGram
            : 0.0;
        total += stock * cost;
      }
      return total;
    }

    final materialsValue = sumStockValue(materials);
    final readyOilsValue = sumStockValue(readyOils);

    return InventoryValuationResult(
      materialsValue: materialsValue,
      readyOilsValue: readyOilsValue,
      totalValue: materialsValue + readyOilsValue,
      materialsCount: materials.length,
      readyOilsCount: readyOils.length,
    );
  }
}
