import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:perfumery_lab/features/ready_oils/data/ready_oils_repository.dart';

class BottlePricingDetailSheet extends ConsumerStatefulWidget {
  final FormulaWithMaterials? formulaWithMaterials;
  final ReadyOil? readyOil;

  const BottlePricingDetailSheet({
    super.key,
    this.formulaWithMaterials,
    this.readyOil,
  }) : assert(formulaWithMaterials != null || readyOil != null);

  @override
  ConsumerState<BottlePricingDetailSheet> createState() =>
      _BottlePricingDetailSheetState();
}

class _BottlePricingDetailSheetState
    extends ConsumerState<BottlePricingDetailSheet> {
  static const _pricing = PricingService();
  static const _quickMultipliers = ['2.0', '2.5', '3.0', '4.0'];
  static const _quickMargins = ['50', '60', '70'];

  late PricingMode _pricingMode;
  late final TextEditingController _concentrationController;
  late final TextEditingController _waterController;
  late final TextEditingController _oilDensityController;
  late final TextEditingController _alcoholDensityController;
  late final TextEditingController _multiplierController;
  late final TextEditingController _marginController;
  late final Map<int, TextEditingController> _packagingControllers;
  double? _preservedCustomAlcCostPerLiter;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(appPreferencesProvider).pricingDefaults;
    final overrides = PricingOverrides.tryParse(
      widget.formulaWithMaterials?.formula.pricingOverridesJson ??
          widget.readyOil?.pricingOverridesJson,
    );
    _preservedCustomAlcCostPerLiter = overrides?.customAlcoholCostPerLiter;

    final baseConc = _baseConcentration();
    final autoOilDensity = _computeInitialAutoOilDensity(defaults);

    _pricingMode = overrides?.pricingMode ?? defaults.defaultPricingMode;
    _concentrationController = TextEditingController(
      text: _formatNumber(overrides?.customConcentrationPercent ?? baseConc),
    );
    _waterController = TextEditingController(
      text: _formatNumber(overrides?.customWaterPercent ?? 0.0),
    );
    _oilDensityController = TextEditingController(
      text: _formatDensity(overrides?.customOilDensity ?? autoOilDensity),
    );
    _alcoholDensityController = TextEditingController(
      text: _formatDensity(
        overrides?.customAlcoholDensity ?? defaults.defaultAlcoholDensity,
      ),
    );
    _multiplierController = TextEditingController(
      text: _formatNumber(overrides?.multiplier ?? defaults.defaultMultiplier),
    );
    _marginController = TextEditingController(
      text: _formatNumber(
        overrides?.marginPercent ?? defaults.defaultMarginPercent,
      ),
    );
    _packagingControllers = {
      for (final size in kStandardBottleSizesMl)
        size: TextEditingController(
          text: _formatNumber(
            overrides?.bottlePackagingCosts?[size] ??
                defaults.bottlePackagingCosts[size] ??
                0.0,
          ),
        ),
    };
  }

  double _baseConcentration() {
    if (widget.formulaWithMaterials != null) {
      return widget.formulaWithMaterials!.formula.targetConcentrationPercent;
    }
    return widget.readyOil!.recommendedDosagePercent ?? 20.0;
  }

  double _computeInitialAutoOilDensity(PricingDefaults defaults) {
    final f = widget.formulaWithMaterials;
    if (f == null) return defaults.defaultOilDensityFallback;
    return _calculateFormulaConcentrate(f, defaults).autoOilDensity;
  }

  ConcentrateCostResult _calculateFormulaConcentrate(
    FormulaWithMaterials formulaData,
    PricingDefaults defaults,
  ) {
    return _pricing.calculateFormulaConcentrateCost(
      items: formulaData.items
          .map(
            (i) => FormulaCostItemInput(
              partsPerThousand: i.item.partsPerThousand,
              specifiedDilutionPercent: i.item.specifiedDilutionPercent,
              materialCostPerGram: i.material.costPerGram,
              materialDilutionPercent: i.material.dilutionPercent,
              materialDensity: i.material.density,
            ),
          )
          .toList(),
      solventCostPerGram: defaults.solventCostPerGram,
      defaultOilDensityFallback: defaults.defaultOilDensityFallback,
    );
  }

  String _formatNumber(double value) {
    final safe = value.isFinite ? value : 0.0;
    if ((safe - safe.roundToDouble()).abs() < 0.005) {
      return safe.toStringAsFixed(1);
    }
    return safe.toStringAsFixed(2);
  }

  String _formatDensity(double value) {
    final safe = value.isFinite && value > 0 ? value : 0.95;
    if ((safe * 100 - (safe * 100).round()).abs() < 0.005) {
      return safe.toStringAsFixed(2);
    }
    return safe.toStringAsFixed(3);
  }

  @override
  void dispose() {
    _concentrationController.dispose();
    _waterController.dispose();
    _oilDensityController.dispose();
    _alcoholDensityController.dispose();
    _multiplierController.dispose();
    _marginController.dispose();
    for (final c in _packagingControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _parseFinite(TextEditingController controller) {
    final raw = controller.text.trim();
    if (raw.isEmpty) return null;
    final val = double.tryParse(raw);
    if (val == null || !val.isFinite) return null;
    return val;
  }

  PricingOverrides _liveOverrides(
    PricingDefaults defaults,
    double baseConc,
    double autoOilDensity,
  ) {
    final conc = (_parseFinite(_concentrationController) ?? baseConc)
        .clamp(0.0, 100.0)
        .toDouble();
    final water = (_parseFinite(_waterController) ?? 0.0)
        .clamp(0.0, 100.0 - conc)
        .toDouble();
    final rawOilDensity = _parseFinite(_oilDensityController);
    final oilDensity = (rawOilDensity != null && rawOilDensity > 0)
        ? rawOilDensity
        : autoOilDensity;
    final rawAlcDensity = _parseFinite(_alcoholDensityController);
    final alcDensity = (rawAlcDensity != null && rawAlcDensity > 0)
        ? rawAlcDensity
        : defaults.defaultAlcoholDensity;
    final rawMult = _parseFinite(_multiplierController);
    final multiplier = (rawMult != null && rawMult >= 1.0)
        ? rawMult
        : (rawMult != null ? 1.0 : defaults.defaultMultiplier);
    final rawMargin = _parseFinite(_marginController);
    final margin = (rawMargin != null)
        ? rawMargin.clamp(0.0, 95.0).toDouble()
        : defaults.defaultMarginPercent;

    final pkg = <int, double>{};
    for (final size in kStandardBottleSizesMl) {
      final parsed = _parseFinite(_packagingControllers[size]!);
      final val = (parsed != null && parsed >= 0)
          ? parsed
          : (defaults.bottlePackagingCosts[size] ?? 0.0);
      pkg[size] = val;
    }

    return PricingOverrides(
      pricingMode: _pricingMode,
      multiplier: multiplier,
      marginPercent: margin,
      bottlePackagingCosts: pkg,
      customConcentrationPercent: conc,
      customWaterPercent: water,
      customAlcoholCostPerLiter: _preservedCustomAlcCostPerLiter,
      customAlcoholDensity: alcDensity,
      customOilDensity: oilDensity,
    );
  }

  PricingOverrides _persistedOverridesDiff(
    PricingDefaults defaults,
    double baseConc,
    double autoOilDensity,
  ) {
    final live = _liveOverrides(defaults, baseConc, autoOilDensity);
    final pkgOverrides = <int, double>{};
    for (final size in kStandardBottleSizesMl) {
      final liveVal = live.bottlePackagingCosts?[size] ?? 0.0;
      final defVal = defaults.bottlePackagingCosts[size] ?? 0.0;
      if ((liveVal - defVal).abs() > 0.0001) {
        pkgOverrides[size] = liveVal;
      }
    }

    final modeChanged = _pricingMode != defaults.defaultPricingMode;
    final multChanged = _pricingMode == PricingMode.multiplier &&
        ((live.multiplier ?? defaults.defaultMultiplier) -
                    defaults.defaultMultiplier)
                .abs() >
            0.0001;
    final marginChanged = _pricingMode == PricingMode.marginPercent &&
        ((live.marginPercent ?? defaults.defaultMarginPercent) -
                    defaults.defaultMarginPercent)
                .abs() >
            0.0001;

    final concMatchesBase =
        _concentrationController.text.trim() == _formatNumber(baseConc);
    final concChanged = !concMatchesBase &&
        ((live.customConcentrationPercent ?? baseConc) - baseConc).abs() >
            0.0001;
    final waterChanged = (live.customWaterPercent ?? 0.0) > 0.0001;
    final oilDensityMatchesAuto =
        _oilDensityController.text.trim() == _formatDensity(autoOilDensity);
    final oilDensityChanged = !oilDensityMatchesAuto &&
        ((live.customOilDensity ?? autoOilDensity) - autoOilDensity).abs() >
            0.0001;
    final alcDensityMatchesDefault = _alcoholDensityController.text.trim() ==
        _formatDensity(defaults.defaultAlcoholDensity);
    final alcDensityChanged = !alcDensityMatchesDefault &&
        ((live.customAlcoholDensity ?? defaults.defaultAlcoholDensity) -
                    defaults.defaultAlcoholDensity)
                .abs() >
            0.0001;

    return PricingOverrides(
      pricingMode: (modeChanged || multChanged || marginChanged)
          ? _pricingMode
          : null,
      multiplier:
          (_pricingMode == PricingMode.multiplier && (modeChanged || multChanged))
              ? live.multiplier
              : null,
      marginPercent: (_pricingMode == PricingMode.marginPercent &&
              (modeChanged || marginChanged))
          ? live.marginPercent
          : null,
      bottlePackagingCosts: pkgOverrides.isEmpty ? null : pkgOverrides,
      customConcentrationPercent:
          concChanged ? live.customConcentrationPercent : null,
      customWaterPercent: waterChanged ? live.customWaterPercent : null,
      customAlcoholCostPerLiter: _preservedCustomAlcCostPerLiter,
      customAlcoholDensity: alcDensityChanged ? live.customAlcoholDensity : null,
      customOilDensity: oilDensityChanged ? live.customOilDensity : null,
    );
  }

  Future<void> _saveOverrides(
    String itemId,
    bool isFormula,
    PricingDefaults defaults,
    double baseConc,
    double autoOilDensity,
  ) async {
    final diff = _persistedOverridesDiff(defaults, baseConc, autoOilDensity);
    final json = diff.isEmpty ? null : diff.toJsonString();
    if (isFormula) {
      await ref
          .read(formulasRepositoryProvider)
          .updateFormulaPricingOverrides(itemId, json);
    } else {
      await ref
          .read(readyOilsRepositoryProvider)
          .updateReadyOilPricingOverrides(itemId, json);
    }
    await LabHaptics.stepCompleted();
    if (mounted) await Navigator.maybePop(context);
  }

  Future<void> _resetToDefaults(
    String itemId,
    bool isFormula,
    PricingDefaults defaults,
    double baseConc,
    double autoOilDensity,
  ) async {
    if (isFormula) {
      await ref
          .read(formulasRepositoryProvider)
          .updateFormulaPricingOverrides(itemId, null);
    } else {
      await ref
          .read(readyOilsRepositoryProvider)
          .updateReadyOilPricingOverrides(itemId, null);
    }
    await LabHaptics.selection();
    if (!mounted) return;
    setState(() {
      _preservedCustomAlcCostPerLiter = null;
      _pricingMode = defaults.defaultPricingMode;
      _concentrationController.text = _formatNumber(baseConc);
      _waterController.text = _formatNumber(0.0);
      _oilDensityController.text = _formatDensity(autoOilDensity);
      _alcoholDensityController.text =
          _formatDensity(defaults.defaultAlcoholDensity);
      _multiplierController.text = _formatNumber(defaults.defaultMultiplier);
      _marginController.text = _formatNumber(defaults.defaultMarginPercent);
      for (final size in kStandardBottleSizesMl) {
        _packagingControllers[size]!.text =
            _formatNumber(defaults.bottlePackagingCosts[size] ?? 0.0);
      }
    });
  }

  Future<void> _saveSnapshot(String formulaId, double costPerGram) async {
    await ref
        .read(formulasRepositoryProvider)
        .saveFormulaCostSnapshot(formulaId, costPerGram);
    await LabHaptics.stepCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final defaults = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults),
    );
    final currencyCode = defaults.currencyCode;

    final liveFormula = widget.formulaWithMaterials != null
        ? ref.watch(formulasWithItemsStreamProvider).maybeWhen(
              data: (list) {
                final id = widget.formulaWithMaterials!.formula.id;
                for (final f in list) {
                  if (f.formula.id == id) return f;
                }
                return widget.formulaWithMaterials!;
              },
              orElse: () => widget.formulaWithMaterials!,
            )
        : null;

    final liveReadyOil = widget.readyOil != null
        ? ref.watch(readyOilsStreamProvider).maybeWhen(
              data: (list) {
                final id = widget.readyOil!.id;
                for (final o in list) {
                  if (o.id == id) return o;
                }
                return widget.readyOil!;
              },
              orElse: () => widget.readyOil!,
            )
        : null;

    final isFormula = liveFormula != null;
    final itemId =
        isFormula ? liveFormula.formula.id : liveReadyOil!.id;
    final itemName =
        isFormula ? liveFormula.formula.name : liveReadyOil!.name;
    final baseConc = isFormula
        ? liveFormula.formula.targetConcentrationPercent
        : (liveReadyOil!.recommendedDosagePercent ?? 20.0);

    final ConcentrateCostResult concResult;
    if (isFormula) {
      concResult = _calculateFormulaConcentrate(liveFormula, defaults);
    } else {
      final oilCost =
          (liveReadyOil!.costPerGram.isFinite && liveReadyOil.costPerGram > 0)
              ? liveReadyOil.costPerGram
              : 0.0;
      concResult = ConcentrateCostResult(
        costPerGram: oilCost,
        costPer100Grams: oilCost * 100.0,
        autoOilDensity: defaults.defaultOilDensityFallback,
        unpricedItemCount: oilCost <= 0 ? 1 : 0,
        unpricedPercent: oilCost <= 0 ? 100.0 : 0.0,
      );
    }

    final liveOverrides =
        _liveOverrides(defaults, baseConc, concResult.autoOilDensity);
    final bottles = _pricing.calculateStandardBottles(
      concentrateCostPerGram: concResult.costPerGram,
      defaultConcentrationPercent: baseConc,
      defaults: defaults,
      overrides: liveOverrides,
      autoOilDensity: concResult.autoOilDensity,
    );

    final effectiveAlcCost =
        _preservedCustomAlcCostPerLiter ?? defaults.alcoholCostPerLiter;
    final snapshotCost = liveFormula?.formula.snapshotCostPerGram;

    return CupertinoPageScaffold(
      backgroundColor: AppColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          itemName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.headline(context),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _buildConcentrateSummaryCard(
              context: context,
              concResult: concResult,
              currencyCode: currencyCode,
              snapshotCost: snapshotCost,
              showAlcoholNote: effectiveAlcCost <= 0,
            ),
            const SizedBox(height: 16),
            _buildFormulationInputsCard(
              context: context,
              autoOilDensity: concResult.autoOilDensity,
            ),
            const SizedBox(height: 16),
            _buildPricingRuleCard(context),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.bottlePricingSection,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
            ...bottles.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildBottleCard(
                  context: context,
                  row: row,
                  currencyCode: currencyCode,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (isFormula) ...[
              CupertinoButton(
                padding: const EdgeInsets.symmetric(vertical: 13),
                color: AppColors.secondarySystemGroupedBackground
                    .resolveFrom(context),
                borderRadius: BorderRadius.circular(12),
                onPressed: () =>
                    _saveSnapshot(itemId, concResult.costPerGram),
                child: Text(
                  l10n.savePriceSnapshotBtn,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(vertical: 14),
              borderRadius: BorderRadius.circular(12),
              onPressed: () => _saveOverrides(
                itemId,
                isFormula,
                defaults,
                baseConc,
                concResult.autoOilDensity,
              ),
              child: Text(
                l10n.saveCustomPricingBtn,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onAccent(context),
                ),
              ),
            ),
            const SizedBox(height: 10),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 12),
              onPressed: () => _resetToDefaults(
                itemId,
                isFormula,
                defaults,
                baseConc,
                concResult.autoOilDensity,
              ),
              child: Text(
                l10n.resetToLabDefaultsBtn,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.secondaryLabel.resolveFrom(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConcentrateSummaryCard({
    required BuildContext context,
    required ConcentrateCostResult concResult,
    required String currencyCode,
    required double? snapshotCost,
    required bool showAlcoholNote,
  }) {
    final l10n = context.l10n;
    String? snapshotText;
    Color? deltaColor;
    if (snapshotCost != null) {
      final delta = concResult.costPerGram - snapshotCost;
      final savedStr = _pricing.formatMoney(snapshotCost, currencyCode);
      final deltaStr =
          _pricing.formatMoney(delta, currencyCode, signed: true);
      snapshotText = l10n.snapshotSavedDelta(savedStr, deltaStr);
      deltaColor = delta > 0.0001
          ? AppColors.amberRose.resolveFrom(context)
          : AppColors.naturalGreen.resolveFrom(context);
    }

    return LiquidGlass(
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
                      l10n.concentrateCostPerGramLabel,
                      style: AppTypography.caption1(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _pricing.formatMoney(
                        concResult.costPerGram,
                        currencyCode,
                      ),
                      style: AppTypography.precisionNumber(
                        context,
                        fontSize: 22,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.concentrateCostPer100gLabel,
                      style: AppTypography.caption1(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _pricing.formatMoney(
                        concResult.costPer100Grams,
                        currencyCode,
                      ),
                      style: AppTypography.precisionNumber(
                        context,
                        fontSize: 22,
                      ).copyWith(color: AppColors.accentInk.resolveFrom(context)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (snapshotText != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.recessedWell.resolveFrom(context),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                snapshotText,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: deltaColor,
                ),
              ),
            ),
          ],
          if (concResult.unpricedItemCount > 0) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.amberRose
                    .resolveFrom(context)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.exclamationmark_triangle_fill,
                    size: 15,
                    color: AppColors.amberRose.resolveFrom(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.unpricedWarningBanner(concResult.unpricedItemCount),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amberRose.resolveFrom(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (showAlcoholNote) ...[
            const SizedBox(height: 8),
            Text(
              l10n.alcoholNotPricedNote,
              style: AppTypography.caption1(context),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormulationInputsCard({
    required BuildContext context,
    required double autoOilDensity,
  }) {
    final l10n = context.l10n;
    return LiquidGlass(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildLabeledInput(
                  context: context,
                  label: l10n.concentrationLabel,
                  controller: _concentrationController,
                  fieldKey: const ValueKey('concentration_percent_field'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLabeledInput(
                  context: context,
                  label: l10n.waterPercentLabel,
                  controller: _waterController,
                  fieldKey: const ValueKey('water_percent_field'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.oilDensityLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption1(context),
                          ),
                        ),
                        CupertinoButton(
                          key: const ValueKey('reset_auto_oil_density'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: const Size(44, 44),
                          onPressed: () {
                            LabHaptics.selection();
                            setState(() {
                              _oilDensityController.text =
                                  _formatDensity(autoOilDensity);
                            });
                          },
                          child: Text(
                            l10n.resetAutoLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent.resolveFrom(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _buildNumericField(
                      context: context,
                      controller: _oilDensityController,
                      fieldKey: const ValueKey('oil_density_field'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildLabeledInput(
                  context: context,
                  label: l10n.alcoholDensityLabel,
                  controller: _alcoholDensityController,
                  fieldKey: const ValueKey('alcohol_density_field'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPricingRuleCard(BuildContext context) {
    final l10n = context.l10n;
    final chips = _pricingMode == PricingMode.multiplier
        ? _quickMultipliers
        : _quickMargins;

    return LiquidGlass(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: CupertinoSlidingSegmentedControl<PricingMode>(
              groupValue: _pricingMode,
              thumbColor: AppColors.accent.resolveFrom(context),
              backgroundColor: AppColors.recessedWell.resolveFrom(context),
              children: {
                PricingMode.multiplier: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Text(
                    l10n.multiplierModeLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: _pricingMode == PricingMode.multiplier
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: _pricingMode == PricingMode.multiplier
                          ? AppColors.onAccent(context)
                          : AppColors.label.resolveFrom(context),
                    ),
                  ),
                ),
                PricingMode.marginPercent: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Text(
                    l10n.marginModeLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: _pricingMode == PricingMode.marginPercent
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: _pricingMode == PricingMode.marginPercent
                          ? AppColors.onAccent(context)
                          : AppColors.label.resolveFrom(context),
                    ),
                  ),
                ),
              },
              onValueChanged: (mode) {
                if (mode != null) {
                  LabHaptics.selection();
                  setState(() => _pricingMode = mode);
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  _pricingMode == PricingMode.multiplier
                      ? l10n.multiplierValueLabel
                      : l10n.marginPercentValueLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.label.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _buildNumericField(
                  context: context,
                  controller: _pricingMode == PricingMode.multiplier
                      ? _multiplierController
                      : _marginController,
                  fieldKey: ValueKey(
                    _pricingMode == PricingMode.multiplier
                        ? 'detail_multiplier_field'
                        : 'detail_margin_field',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips.map((val) {
              final label = _pricingMode == PricingMode.multiplier
                  ? '×$val'
                  : '$val%';
              final activeCtrl = _pricingMode == PricingMode.multiplier
                  ? _multiplierController
                  : _marginController;
              final isActive =
                  (double.tryParse(activeCtrl.text.trim()) ?? -1) ==
                      double.tryParse(val);
              return CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: const Size(48, 44),
                color: isActive
                    ? AppColors.accent.resolveFrom(context)
                    : AppColors.recessedWell.resolveFrom(context),
                borderRadius: BorderRadius.circular(8),
                onPressed: () {
                  LabHaptics.selection();
                  setState(() => activeCtrl.text = val);
                },
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isActive
                        ? AppColors.onAccent(context)
                        : AppColors.label.resolveFrom(context),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottleCard({
    required BuildContext context,
    required BottleCostRow row,
    required String currencyCode,
  }) {
    final l10n = context.l10n;
    final pkgCtrl = _packagingControllers[row.sizeMl]!;
    final oilGramsStr = row.oilGrams.toStringAsFixed(1);
    final alcGramsStr = row.alcoholGrams.toStringAsFixed(1);
    final weightSummary = row.waterGrams > 0.05
        ? l10n.bottleWeightsWithWater(
            oilGramsStr,
            alcGramsStr,
            row.waterGrams.toStringAsFixed(1),
          )
        : l10n.bottleWeightsBreakdown(oilGramsStr, alcGramsStr);

    return LiquidGlass(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent
                      .resolveFrom(context)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  l10n.bottleMlLabel(row.sizeMl),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentInk.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  weightSummary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption1(context),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.sellingPriceCol,
                    style: AppTypography.caption1(context),
                  ),
                  Text(
                    _pricing.formatMoney(row.sellingPrice, currencyCode),
                    style: AppTypography.precisionNumber(
                      context,
                      fontSize: 18,
                    ).copyWith(color: AppColors.accentInk.resolveFrom(context)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _metricCell(
                context,
                l10n.oilCostCol,
                _pricing.formatMoney(row.oilCost, currencyCode),
              ),
              _metricCell(
                context,
                l10n.alcoholPackagingCol,
                _pricing.formatMoney(
                  row.alcoholCost + row.packagingCost,
                  currencyCode,
                ),
              ),
              _metricCell(
                context,
                l10n.netCostCol,
                _pricing.formatMoney(row.totalCost, currencyCode),
              ),
              _metricCell(
                context,
                l10n.netProfitCol,
                _pricing.formatMoney(row.netProfit, currencyCode),
                valueColor: AppColors.naturalGreen.resolveFrom(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  l10n.packagingCostLabel,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _buildNumericField(
                  context: context,
                  controller: pkgCtrl,
                  fieldKey: ValueKey('packaging_${row.sizeMl}_field'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCell(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption1(context),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: AppTypography.monoData(
                context,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.label.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabeledInput({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required Key fieldKey,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption1(context),
        ),
        const SizedBox(height: 6),
        _buildNumericField(
          context: context,
          controller: controller,
          fieldKey: fieldKey,
        ),
      ],
    );
  }

  Widget _buildNumericField({
    required BuildContext context,
    required TextEditingController controller,
    required Key fieldKey,
  }) {
    return CupertinoTextField(
      key: fieldKey,
      controller: controller,
      textAlign: TextAlign.end,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.recessedWell.resolveFrom(context),
        borderRadius: BorderRadius.circular(8),
      ),
      style: AppTypography.monoData(
        context,
        fontSize: 14,
        color: AppColors.label.resolveFrom(context),
      ),
      onChanged: (_) => setState(() {}),
    );
  }
}
