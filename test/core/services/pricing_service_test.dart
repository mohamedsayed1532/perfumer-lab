import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';

void main() {
  group('PricingDefaults & AppPreferences backward compatibility', () {
    test('AppPreferences.fromJson without pricingDefaults yields expected defaults', () {
      final prefs = AppPreferences.fromJson(const {'localeCode': 'ar'});

      expect(prefs.localeCode, 'ar');
      expect(prefs.pricingDefaults.currencyCode, 'USD');
      expect(prefs.pricingDefaults.alcoholCostPerLiter, 0.0);
      expect(prefs.pricingDefaults.defaultAlcoholDensity, closeTo(0.81, 0.0001));
      expect(prefs.pricingDefaults.defaultOilDensityFallback, closeTo(0.95, 0.0001));
      expect(prefs.pricingDefaults.solventCostPerGram, 0.0);
      expect(prefs.pricingDefaults.bottlePackagingCosts, {
        10: 0.0,
        30: 0.0,
        50: 0.0,
        100: 0.0,
      });
      expect(prefs.pricingDefaults.defaultPricingMode, PricingMode.multiplier);
      expect(prefs.pricingDefaults.defaultMultiplier, closeTo(2.5, 0.0001));
      expect(prefs.pricingDefaults.defaultMarginPercent, closeTo(60.0, 0.0001));
      expect(prefs.pricingDefaults.alcoholCostPerGram, 0.0);
    });

    test('PricingDefaults round-trips toJson/fromJson and clamps out-of-range values', () {
      const defaults = PricingDefaults(
        currencyCode: 'EGP',
        alcoholCostPerLiter: 81.0,
        defaultAlcoholDensity: 0.81,
        defaultOilDensityFallback: 0.92,
        solventCostPerGram: 0.05,
        bottlePackagingCosts: {10: 5.0, 30: 10.0, 50: 15.0, 100: 25.0},
        defaultPricingMode: PricingMode.marginPercent,
        defaultMultiplier: 3.0,
        defaultMarginPercent: 70.0,
      );

      expect(defaults.alcoholCostPerGram, closeTo(0.10, 0.0001));

      final parsed = AppPreferences.fromJson(
        AppPreferences(pricingDefaults: defaults).toJson(),
      );

      expect(parsed.pricingDefaults.currencyCode, 'EGP');
      expect(parsed.pricingDefaults.alcoholCostPerLiter, 81.0);
      expect(parsed.pricingDefaults.defaultAlcoholDensity, closeTo(0.81, 0.0001));
      expect(parsed.pricingDefaults.defaultOilDensityFallback, closeTo(0.92, 0.0001));
      expect(parsed.pricingDefaults.solventCostPerGram, closeTo(0.05, 0.0001));
      expect(parsed.pricingDefaults.bottlePackagingCosts[50], 15.0);
      expect(parsed.pricingDefaults.defaultPricingMode, PricingMode.marginPercent);
      expect(parsed.pricingDefaults.defaultMultiplier, 3.0);
      expect(parsed.pricingDefaults.defaultMarginPercent, 70.0);

      final clamped = PricingDefaults.fromJson(const {
        'currencyCode': 'UNKNOWN',
        'alcoholCostPerLiter': -10.0,
        'defaultAlcoholDensity': 0.0,
        'defaultOilDensityFallback': -0.5,
        'defaultMultiplier': 0.4,
        'defaultMarginPercent': 99.0,
      });

      expect(clamped.currencyCode, 'USD');
      expect(clamped.alcoholCostPerLiter, 0.0);
      expect(clamped.defaultAlcoholDensity, closeTo(0.81, 0.0001));
      expect(clamped.defaultOilDensityFallback, closeTo(0.95, 0.0001));
      expect(clamped.defaultMultiplier, 1.0);
      expect(clamped.defaultMarginPercent, 95.0);
    });

    test('AppPreferencesNotifier.setPricingDefaults updates state and sanitizes', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(appPreferencesProvider.notifier).setPricingDefaults(
            const PricingDefaults(
              currencyCode: 'SAR',
              alcoholCostPerLiter: 40.5,
              defaultAlcoholDensity: 0.81,
              defaultMultiplier: 0.5,
              defaultMarginPercent: 98.0,
            ),
          );

      final updated = container.read(appPreferencesProvider).pricingDefaults;
      expect(updated.currencyCode, 'SAR');
      expect(updated.alcoholCostPerGram, closeTo(0.05, 0.0001));
      expect(updated.defaultMultiplier, 1.0);
      expect(updated.defaultMarginPercent, 95.0);
    });
  });

  group('PricingService currency formatting', () {
    const service = PricingService();

    test('maps currency symbols and formats with LTR isolate', () {
      expect(service.currencySymbolFor('USD'), r'$');
      expect(service.currencySymbolFor('EGP'), 'E£');
      expect(service.currencySymbolFor('SAR'), 'SAR ');
      expect(service.currencySymbolFor('AED'), 'AED ');
      expect(service.currencySymbolFor('EUR'), '€');
      expect(service.currencySymbolFor('OTHER'), r'$');

      expect(service.formatMoney(12.345, 'USD'), '\u200E\$12.35');
      expect(service.formatMoney(13876.72, 'USD'), '\u200E\$13,876.72');
      expect(service.formatMoney(-5.5, 'EGP'), '\u200E-E£5.50');
      expect(service.formatMoney(100.0, 'SAR', decimals: 0), '\u200ESAR 100');
      expect(service.formatMoney(42.1, 'AED'), '\u200EAED 42.10');
      expect(service.formatMoney(9.99, 'EUR'), '\u200E€9.99');
      expect(service.formatMoney(-0.0001, 'USD'), '\u200E\$0.00');
      expect(service.formatMoney(double.nan, 'USD'), '\u200E\$0.00');
      expect(service.formatMoney(double.infinity, 'EUR'), '\u200E€0.00');
    });
  });

  group('PricingOverrides serialization', () {
    test('round-trips JSON and handles null/invalid inputs cleanly', () {
      expect(PricingOverrides.tryParse(null), isNull);
      expect(PricingOverrides.tryParse(''), isNull);
      expect(PricingOverrides.tryParse('{not valid json'), isNull);
      expect(PricingOverrides.tryParse('[1, 2, 3]'), isNull);

      const original = PricingOverrides(
        pricingMode: PricingMode.marginPercent,
        multiplier: 3.2,
        marginPercent: 65.0,
        bottlePackagingCosts: {10: 1.5, 50: 3.0},
        customConcentrationPercent: 25.0,
        customWaterPercent: 5.0,
        customAlcoholCostPerLiter: 20.0,
        customAlcoholDensity: 0.80,
        customOilDensity: 0.94,
      );

      final parsed = PricingOverrides.tryParse(original.toJsonString());
      expect(parsed, isNotNull);
      expect(parsed!.pricingMode, PricingMode.marginPercent);
      expect(parsed.multiplier, 3.2);
      expect(parsed.marginPercent, 65.0);
      expect(parsed.bottlePackagingCosts, {10: 1.5, 50: 3.0});
      expect(parsed.customConcentrationPercent, 25.0);
      expect(parsed.customWaterPercent, 5.0);
      expect(parsed.customAlcoholCostPerLiter, 20.0);
      expect(parsed.customAlcoholDensity, 0.80);
      expect(parsed.customOilDensity, 0.94);
    });
  });

  group('PricingService effectiveMaterialCostPerGram', () {
    const service = PricingService();

    test('computes diluted effective cost when itemDil < matDil', () {
      final cost = service.effectiveMaterialCostPerGram(
        materialCostPerGram: 10.0,
        materialDilutionPercent: 100.0,
        itemSpecifiedDilutionPercent: 10.0,
        solventCostPerGram: 0.05,
      );

      // 0.1 * 10.0 + 0.9 * 0.05 = 1.045
      expect(cost, closeTo(1.045, 0.00001));
    });

    test('returns stock cost directly when itemDil >= matDil or dilutions <= 0', () {
      expect(
        service.effectiveMaterialCostPerGram(
          materialCostPerGram: 4.5,
          materialDilutionPercent: 10.0,
          itemSpecifiedDilutionPercent: 20.0,
          solventCostPerGram: 0.05,
        ),
        closeTo(4.5, 0.00001),
      );

      expect(
        service.effectiveMaterialCostPerGram(
          materialCostPerGram: 4.5,
          materialDilutionPercent: 0.0,
          itemSpecifiedDilutionPercent: 0.0,
          solventCostPerGram: 0.05,
        ),
        closeTo(4.5, 0.00001),
      );
    });
  });

  group('PricingService calculateFormulaConcentrateCost', () {
    const service = PricingService();

    test('computes concentrate cost, unpriced metrics, and fallback oil density', () {
      final result = service.calculateFormulaConcentrateCost(
        items: const [
          FormulaCostItemInput(
            partsPerThousand: 200.0,
            specifiedDilutionPercent: 100.0,
            materialCostPerGram: 2.0,
            materialDilutionPercent: 100.0,
          ),
          FormulaCostItemInput(
            partsPerThousand: 600.0,
            specifiedDilutionPercent: 10.0,
            materialCostPerGram: 10.0,
            materialDilutionPercent: 100.0,
          ),
          FormulaCostItemInput(
            partsPerThousand: 200.0,
            specifiedDilutionPercent: 100.0,
            materialCostPerGram: 0.0,
            materialDilutionPercent: 100.0,
          ),
        ],
        solventCostPerGram: 0.05,
        defaultOilDensityFallback: 0.95,
      );

      // item1 share 0.2 * 2.0 = 0.4
      // item2 share 0.6 * (0.1*10 + 0.9*0.05 = 1.045) = 0.627
      // item3 share 0.2 * 0.0 = 0.0
      // total = 1.027 / g
      expect(result.costPerGram, closeTo(1.027, 0.00001));
      expect(result.costPer100Grams, closeTo(102.7, 0.001));
      expect(result.unpricedItemCount, 1);
      expect(result.unpricedPercent, closeTo(20.0, 0.0001));
      expect(result.autoOilDensity, closeTo(0.95, 0.0001));
    });

    test('computes weighted autoOilDensity clamped to 0.60..1.50', () {
      final weighted = service.calculateFormulaConcentrateCost(
        items: const [
          FormulaCostItemInput(
            partsPerThousand: 300.0,
            materialCostPerGram: 1.0,
            materialDensity: 0.85,
          ),
          FormulaCostItemInput(
            partsPerThousand: 700.0,
            materialCostPerGram: 1.0,
            materialDensity: 1.05,
          ),
        ],
      );
      // (300*0.85 + 700*1.05) / 1000 = (255 + 735)/1000 = 0.99
      expect(weighted.autoOilDensity, closeTo(0.99, 0.0001));

      final clampedHigh = service.calculateFormulaConcentrateCost(
        items: const [
          FormulaCostItemInput(
            partsPerThousand: 100.0,
            materialCostPerGram: 1.0,
            materialDensity: 2.2,
          ),
        ],
      );
      expect(clampedHigh.autoOilDensity, closeTo(1.50, 0.0001));

      final clampedLow = service.calculateFormulaConcentrateCost(
        items: const [
          FormulaCostItemInput(
            partsPerThousand: 100.0,
            materialCostPerGram: 1.0,
            materialDensity: 0.3,
          ),
        ],
      );
      expect(clampedLow.autoOilDensity, closeTo(0.60, 0.0001));
    });

    test('handles empty or zero totalPpt cleanly without NaN or Infinity', () {
      final emptyResult = service.calculateFormulaConcentrateCost(items: const []);
      expect(emptyResult.costPerGram, 0.0);
      expect(emptyResult.costPer100Grams, 0.0);
      expect(emptyResult.autoOilDensity, closeTo(0.95, 0.0001));
      expect(emptyResult.unpricedItemCount, 0);
      expect(emptyResult.unpricedPercent, 0.0);

      final zeroPptResult = service.calculateFormulaConcentrateCost(
        items: const [
          FormulaCostItemInput(partsPerThousand: 0.0, materialCostPerGram: 0.0),
        ],
      );
      expect(zeroPptResult.costPerGram.isFinite, isTrue);
      expect(zeroPptResult.costPerGram, 0.0);
      expect(zeroPptResult.unpricedPercent, 0.0);
    });
  });

  group('PricingService bottle pricing', () {
    const service = PricingService();

    test('exact mass-volume closure at 100 ml, 20% conc, 0% water, multiplier 2.5x', () {
      final row = service.calculateBottlePricing(
        sizeMl: 100,
        concentrateCostPerGram: 1.0,
        concentrationPercent: 20.0,
        waterPercent: 0.0,
        alcoholCostPerGram: 0.1,
        oilDensity: 0.95,
        alcoholDensity: 0.81,
        packagingCost: 2.0,
        pricingMode: PricingMode.multiplier,
        multiplier: 2.5,
      );

      // specificVolume = 0.2/0.95 + 0.8/0.81 = 1.1981806368
      // totalLiquidGrams = 100 / 1.1981806368 = 83.45987 g
      final totalLiquid = row.oilGrams + row.alcoholGrams + row.waterGrams;
      expect(totalLiquid, closeTo(83.46, 0.01));
      expect(row.oilGrams, closeTo(16.692, 0.01));
      expect(row.alcoholGrams, closeTo(66.768, 0.01));
      expect(row.waterGrams, 0.0);
      expect(row.oilCost, closeTo(16.692, 0.01));
      expect(row.alcoholCost, closeTo(6.677, 0.01));
      expect(row.packagingCost, 2.0);
      expect(row.totalCost, closeTo(25.369, 0.01));
      expect(row.sellingPrice, closeTo(row.totalCost * 2.5, 0.001));
      expect(row.netProfit, closeTo(row.sellingPrice - row.totalCost, 0.001));
      expect(row.effectiveMultiplier, closeTo(2.5, 0.001));
      expect(row.effectiveMarginPercent, closeTo(60.0, 0.01));
    });

    test('clamps marginPercent to 95% and handles zero/invalid densities safely', () {
      final rowMargin = service.calculateBottlePricing(
        sizeMl: 50,
        concentrateCostPerGram: 1.0,
        concentrationPercent: 20.0,
        alcoholCostPerGram: 0.0,
        oilDensity: 0.0,
        alcoholDensity: -1.0,
        packagingCost: 0.0,
        pricingMode: PricingMode.marginPercent,
        marginPercent: 100.0,
      );

      expect(rowMargin.totalCost.isFinite, isTrue);
      expect(rowMargin.sellingPrice.isFinite, isTrue);
      // Clamped to 95% margin => sellingPrice = totalCost / 0.05 = totalCost * 20
      expect(rowMargin.effectiveMarginPercent, closeTo(95.0, 0.01));
      expect(rowMargin.effectiveMultiplier, closeTo(20.0, 0.01));
    });

    test('calculateStandardBottles applies overrides over defaults for 10/30/50/100 ml', () {
      const defaults = PricingDefaults(
        alcoholCostPerLiter: 81.0,
        defaultAlcoholDensity: 0.81,
        defaultOilDensityFallback: 0.95,
        bottlePackagingCosts: {10: 1.0, 30: 2.0, 50: 3.0, 100: 4.0},
        defaultPricingMode: PricingMode.multiplier,
        defaultMultiplier: 2.5,
      );

      const overrides = PricingOverrides(
        pricingMode: PricingMode.marginPercent,
        marginPercent: 50.0,
        bottlePackagingCosts: {50: 5.0},
        customConcentrationPercent: 25.0,
        customWaterPercent: 5.0,
        customOilDensity: 0.90,
      );

      final rows = service.calculateStandardBottles(
        concentrateCostPerGram: 2.0,
        defaultConcentrationPercent: 20.0,
        defaults: defaults,
        overrides: overrides,
      );

      expect(rows.map((r) => r.sizeMl).toList(), [10, 30, 50, 100]);
      expect(rows[0].packagingCost, 1.0);
      expect(rows[2].packagingCost, 5.0);
      expect(rows[2].effectiveMarginPercent, closeTo(50.0, 0.01));
      expect(rows[2].effectiveMultiplier, closeTo(2.0, 0.01));
      expect(rows[2].waterGrams, greaterThan(0.0));
    });
  });

  group('PricingService calculateInventoryValuation', () {
    const service = PricingService();

    test('sums positive stock*cost and ignores negative or non-finite values', () {
      final result = service.calculateInventoryValuation(
        materials: const [
          InventoryStockItem(stockGrams: 100.0, costPerGram: 2.5),
          InventoryStockItem(stockGrams: -50.0, costPerGram: 10.0),
          InventoryStockItem(stockGrams: 20.0, costPerGram: -3.0),
          InventoryStockItem(stockGrams: double.nan, costPerGram: 5.0),
        ],
        readyOils: const [
          InventoryStockItem(stockGrams: 40.0, costPerGram: 1.5),
          InventoryStockItem(stockGrams: 10.0, costPerGram: double.infinity),
        ],
      );

      expect(result.materialsValue, closeTo(250.0, 0.0001));
      expect(result.readyOilsValue, closeTo(60.0, 0.0001));
      expect(result.totalValue, closeTo(310.0, 0.0001));
      expect(result.materialsCount, 4);
      expect(result.readyOilsCount, 2);
    });
  });
}
