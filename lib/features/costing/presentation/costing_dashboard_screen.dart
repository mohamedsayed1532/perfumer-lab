import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';
import 'bottle_pricing_detail_sheet.dart';
import 'pricing_settings_sheet.dart';

enum _CostingSegment { formulas, readyOils }

class _ValuationSlice {
  final String label;
  final double value;
  final Color color;

  const _ValuationSlice(this.label, this.value, this.color);
}

class CostingDashboardScreen extends ConsumerStatefulWidget {
  const CostingDashboardScreen({super.key});

  @override
  ConsumerState<CostingDashboardScreen> createState() =>
      _CostingDashboardScreenState();
}

class _CostingDashboardScreenState
    extends ConsumerState<CostingDashboardScreen> {
  static const _pricing = PricingService();

  _CostingSegment _segment = _CostingSegment.formulas;
  String _searchQuery = '';
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _openSettings() {
    LabHaptics.selection();
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => const PricingSettingsSheet()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final defaults = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults),
    );
    final currencyCode = defaults.currencyCode;

    final materials =
        ref.watch(materialsStreamProvider).value ?? const <Material>[];
    final readyOilsAsync = ref.watch(readyOilsStreamProvider);
    final formulasAsync = ref.watch(formulasWithItemsStreamProvider);
    final readyOils = readyOilsAsync.value ?? const <ReadyOil>[];

    final valuation = _pricing.calculateInventoryValuation(
      materials: materials
          .map(
            (m) => InventoryStockItem(
              stockGrams: m.stockGrams,
              costPerGram: m.costPerGram,
            ),
          )
          .toList(),
      readyOils: readyOils
          .map(
            (o) => InventoryStockItem(
              stockGrams: o.stockGrams,
              costPerGram: o.costPerGram,
            ),
          )
          .toList(),
    );

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              largeTitle: Text(l10n.costingTitle),
              trailing: CupertinoButton(
                key: const ValueKey('costing_settings_btn'),
                padding: EdgeInsets.zero,
                onPressed: _openSettings,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      currencyCode,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      CupertinoIcons.slider_horizontal_3,
                      size: 21,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _buildValuationCard(
                  context: context,
                  valuation: valuation,
                  currencyCode: currencyCode,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: LiquidGlassSearchField(
                  focusNode: _searchFocusNode,
                  placeholder: l10n.searchCostingHint,
                  onChanged: (val) =>
                      setState(() => _searchQuery = val.trim().toLowerCase()),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: LiquidGlassSegmentedControl<_CostingSegment>(
                  groupValue: _segment,
                  children: {
                    _CostingSegment.formulas: _segmentLabel(
                      context,
                      l10n.tabFormulas,
                      _segment == _CostingSegment.formulas,
                    ),
                    _CostingSegment.readyOils: _segmentLabel(
                      context,
                      l10n.tabReadyOils,
                      _segment == _CostingSegment.readyOils,
                    ),
                  },
                  onValueChanged: (val) {
                    if (val != null) {
                      LabHaptics.selection();
                      setState(() => _segment = val);
                    }
                  },
                ),
              ),
            ),
            if (_segment == _CostingSegment.formulas)
              formulasAsync.when(
                data: (formulas) => _buildFormulasSliver(
                  context,
                  formulas,
                  defaults,
                ),
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CupertinoActivityIndicator()),
                ),
                error: (err, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l10n.errorPrefix(err.toString()))),
                ),
              )
            else
              readyOilsAsync.when(
                data: (oils) => _buildReadyOilsSliver(
                  context,
                  oils,
                  defaults,
                ),
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CupertinoActivityIndicator()),
                ),
                error: (err, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l10n.errorPrefix(err.toString()))),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _segmentLabel(BuildContext context, String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? LiquidGlassSegmentedControl.selectedTextColor(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildValuationCard({
    required BuildContext context,
    required InventoryValuationResult valuation,
    required String currencyCode,
  }) {
    final l10n = context.l10n;
    return LiquidGlass(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.chart_bar_alt_fill,
                size: 17,
                color: AppColors.accent.resolveFrom(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.inventoryValuationTitle,
                  style: AppTypography.headline(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalLabStockValue,
                      style: AppTypography.caption1(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _pricing.formatMoney(valuation.totalValue, currencyCode),
                      style: AppTypography.precisionNumber(context, fontSize: 26)
                          .copyWith(color: AppColors.accentInk.resolveFrom(context)),
                    ),
                  ],
                ),
              ),
              if (valuation.totalValue > 0)
                SizedBox(
                  width: 78,
                  height: 78,
                  child: SfCircularChart(
                    margin: EdgeInsets.zero,
                    series: <CircularSeries<_ValuationSlice, String>>[
                      DoughnutSeries<_ValuationSlice, String>(
                        dataSource: [
                          _ValuationSlice(
                            l10n.materialsStockValue,
                            valuation.materialsValue,
                            AppColors.accent.resolveFrom(context),
                          ),
                          _ValuationSlice(
                            l10n.readyOilsStockValue,
                            valuation.readyOilsValue,
                            AppColors.naturalGreen.resolveFrom(context),
                          ),
                        ],
                        xValueMapper: (s, _) => s.label,
                        yValueMapper: (s, _) => s.value,
                        pointColorMapper: (s, _) => s.color,
                        innerRadius: '64%',
                        radius: '92%',
                        animationDuration: 0,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _valuationPill(
                  context,
                  label: l10n.materialsStockValue,
                  value: _pricing.formatMoney(
                    valuation.materialsValue,
                    currencyCode,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _valuationPill(
                  context,
                  label: l10n.readyOilsStockValue,
                  value: _pricing.formatMoney(
                    valuation.readyOilsValue,
                    currencyCode,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _valuationPill(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.recessedWell.resolveFrom(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption1(context),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: AppTypography.monoData(
                context,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.label.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulasSliver(
    BuildContext context,
    List<FormulaWithMaterials> formulas,
    PricingDefaults defaults,
  ) {
    final l10n = context.l10n;
    final filtered = formulas.where((f) {
      if (_searchQuery.isEmpty) return true;
      return f.formula.name.toLowerCase().contains(_searchQuery) ||
          f.formula.version.toLowerCase().contains(_searchQuery);
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptySliver(context, l10n.noCostingItemsYet);
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = filtered[index];
            final conc = _pricing.calculateFormulaConcentrateCost(
              items: item.items
                  .map(
                    (i) => FormulaCostItemInput(
                      partsPerThousand: i.item.partsPerThousand,
                      specifiedDilutionPercent:
                          i.item.specifiedDilutionPercent,
                      materialCostPerGram: i.material.costPerGram,
                      materialDilutionPercent: i.material.dilutionPercent,
                      materialDensity: i.material.density,
                    ),
                  )
                  .toList(),
              solventCostPerGram: defaults.solventCostPerGram,
              defaultOilDensityFallback: defaults.defaultOilDensityFallback,
            );
            final overrides =
                PricingOverrides.tryParse(item.formula.pricingOverridesJson);
            final bottles = _pricing.calculateStandardBottles(
              concentrateCostPerGram: conc.costPerGram,
              defaultConcentrationPercent:
                  item.formula.targetConcentrationPercent,
              defaults: defaults,
              overrides: overrides,
              autoOilDensity: conc.autoOilDensity,
            );
            final bottle50 = bottles.firstWhere(
              (b) => b.sizeMl == 50,
              orElse: () => bottles.first,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildItemCard(
                context: context,
                title: item.formula.name,
                subtitle: item.formula.version,
                hasCustomOverrides: overrides?.hasOverrides ?? false,
                concentratePerGram: conc.costPerGram,
                unpricedCount: conc.unpricedItemCount,
                bottle50: bottle50,
                currencyCode: defaults.currencyCode,
                onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) =>
                        BottlePricingDetailSheet(formulaWithMaterials: item),
                  ),
                ),
              ),
            );
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  Widget _buildReadyOilsSliver(
    BuildContext context,
    List<ReadyOil> oils,
    PricingDefaults defaults,
  ) {
    final l10n = context.l10n;
    final filtered = oils.where((o) {
      if (_searchQuery.isEmpty) return true;
      return o.name.toLowerCase().contains(_searchQuery) ||
          (o.supplier?.toLowerCase().contains(_searchQuery) ?? false);
    }).toList();

    if (filtered.isEmpty) {
      return _buildEmptySliver(context, l10n.noCostingItemsYet);
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final oil = filtered[index];
            final concCost =
                (oil.costPerGram.isFinite && oil.costPerGram > 0)
                    ? oil.costPerGram
                    : 0.0;
            final overrides =
                PricingOverrides.tryParse(oil.pricingOverridesJson);
            final bottles = _pricing.calculateStandardBottles(
              concentrateCostPerGram: concCost,
              defaultConcentrationPercent:
                  oil.recommendedDosagePercent ?? 20.0,
              defaults: defaults,
              overrides: overrides,
            );
            final bottle50 = bottles.firstWhere(
              (b) => b.sizeMl == 50,
              orElse: () => bottles.first,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildItemCard(
                context: context,
                title: oil.name,
                subtitle: oil.supplier ?? '—',
                hasCustomOverrides: overrides?.hasOverrides ?? false,
                concentratePerGram: concCost,
                unpricedCount: concCost <= 0 ? 1 : 0,
                bottle50: bottle50,
                currencyCode: defaults.currencyCode,
                onTap: () => Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => BottlePricingDetailSheet(readyOil: oil),
                  ),
                ),
              ),
            );
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  Widget _buildEmptySliver(BuildContext context, String message) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 110),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.tag,
                size: 44,
                color: AppColors.tertiaryLabel.resolveFrom(context),
              ),
              const SizedBox(height: 10),
              Text(message, style: AppTypography.headline(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItemCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool hasCustomOverrides,
    required double concentratePerGram,
    required int unpricedCount,
    required BottleCostRow bottle50,
    required String currencyCode,
    required VoidCallback onTap,
  }) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: onTap,
      child: LiquidGlass(
        isContentLayer: true,
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.atelierCardTitle(
                          context,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTypography.caption1(context),
                      ),
                    ],
                  ),
                ),
                if (hasCustomOverrides)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent
                          .resolveFrom(context)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      l10n.customOverridesBadge,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentInk.resolveFrom(context),
                      ),
                    ),
                  ),
                const SizedBox(width: 6),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: 16,
                  color: AppColors.tertiaryLabel.resolveFrom(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.concentrateCostPerGramLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption1(context),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _pricing.formatMoney(
                              concentratePerGram,
                              currencyCode,
                            ),
                            style: AppTypography.monoData(
                              context,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.label.resolveFrom(context),
                            ),
                          ),
                          if (unpricedCount > 0)
                            Text(
                              l10n.unpricedItemsSuffix(unpricedCount),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    AppColors.amberRose.resolveFrom(context),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '${l10n.bottleMlLabel(bottle50.sizeMl)} • ${l10n.netCostCol} ${_pricing.formatMoney(bottle50.totalCost, currencyCode)}',
                          maxLines: 1,
                          style: AppTypography.caption1(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          '${l10n.sellingPriceCol}: ${_pricing.formatMoney(bottle50.sellingPrice, currencyCode)}',
                          maxLines: 1,
                          style: AppTypography.monoData(
                            context,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentInk.resolveFrom(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
