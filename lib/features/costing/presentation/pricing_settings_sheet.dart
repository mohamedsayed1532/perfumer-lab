import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';

class PricingSettingsSheet extends ConsumerStatefulWidget {
  const PricingSettingsSheet({super.key});

  @override
  ConsumerState<PricingSettingsSheet> createState() =>
      _PricingSettingsSheetState();
}

class _PricingSettingsSheetState extends ConsumerState<PricingSettingsSheet> {
  late String _currencyCode;
  late PricingMode _pricingMode;
  late final TextEditingController _alcoholCostController;
  late final TextEditingController _alcoholDensityController;
  late final TextEditingController _solventCostController;
  late final TextEditingController _oilDensityController;
  late final TextEditingController _multiplierController;
  late final TextEditingController _marginController;
  late final Map<int, TextEditingController> _packagingControllers;

  @override
  void initState() {
    super.initState();
    final defaults = ref.read(appPreferencesProvider).pricingDefaults;
    _currencyCode = defaults.currencyCode;
    _pricingMode = defaults.defaultPricingMode;
    _alcoholCostController = TextEditingController(
      text: defaults.alcoholCostPerLiter > 0
          ? _formatCurrencyNum(defaults.alcoholCostPerLiter)
          : '',
    );
    _alcoholDensityController = TextEditingController(
      text: _formatFixedTrimmed(defaults.defaultAlcoholDensity, 3),
    );
    _solventCostController = TextEditingController(
      text: defaults.solventCostPerGram > 0
          ? _formatFixedTrimmed(defaults.solventCostPerGram, 4)
          : '',
    );
    _oilDensityController = TextEditingController(
      text: _formatFixedTrimmed(defaults.defaultOilDensityFallback, 3),
    );
    _multiplierController = TextEditingController(
      text: _formatFixedTrimmed(defaults.defaultMultiplier, 2),
    );
    _marginController = TextEditingController(
      text: _formatFixedTrimmed(defaults.defaultMarginPercent, 2),
    );
    _packagingControllers = {
      for (final size in kStandardBottleSizesMl)
        size: TextEditingController(
          text: (defaults.bottlePackagingCosts[size] ?? 0.0) > 0
              ? _formatCurrencyNum(defaults.bottlePackagingCosts[size]!)
              : '',
        ),
    };
  }

  String _formatCurrencyNum(double value) {
    final safe = value.isFinite ? value : 0.0;
    final two = safe.toStringAsFixed(2);
    if (two.endsWith('00')) return safe.toStringAsFixed(1);
    return two;
  }

  String _formatFixedTrimmed(double value, int maxDecimals) {
    final safe = value.isFinite ? value : 0.0;
    final fixed = safe.toStringAsFixed(maxDecimals);
    final dot = fixed.indexOf('.');
    if (dot == -1) return fixed;
    var end = fixed.length;
    while (end > dot + 2 && fixed[end - 1] == '0') {
      end--;
    }
    return fixed.substring(0, end);
  }

  @override
  void dispose() {
    _alcoholCostController.dispose();
    _alcoholDensityController.dispose();
    _solventCostController.dispose();
    _oilDensityController.dispose();
    _multiplierController.dispose();
    _marginController.dispose();
    for (final c in _packagingControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  double _parseNonNegative(TextEditingController c, double fallback) {
    final text = c.text.trim();
    if (text.isEmpty) return 0.0;
    final parsed = double.tryParse(text);
    if (parsed == null || !parsed.isFinite || parsed < 0) return fallback;
    return parsed;
  }

  double _parsePositive(TextEditingController c, double fallback) {
    final parsed = double.tryParse(c.text.trim());
    if (parsed == null || !parsed.isFinite || parsed <= 0) return fallback;
    return parsed;
  }

  Future<void> _save() async {
    final current = ref.read(appPreferencesProvider).pricingDefaults;
    final packaging = <int, double>{
      for (final size in kStandardBottleSizesMl)
        size: _parseNonNegative(
          _packagingControllers[size]!,
          current.bottlePackagingCosts[size] ?? 0.0,
        ),
    };

    final next = PricingDefaults(
      currencyCode: _currencyCode,
      alcoholCostPerLiter: _parseNonNegative(
        _alcoholCostController,
        current.alcoholCostPerLiter,
      ),
      defaultAlcoholDensity: _parsePositive(
        _alcoholDensityController,
        current.defaultAlcoholDensity,
      ),
      defaultOilDensityFallback: _parsePositive(
        _oilDensityController,
        current.defaultOilDensityFallback,
      ),
      solventCostPerGram: _parseNonNegative(
        _solventCostController,
        current.solventCostPerGram,
      ),
      bottlePackagingCosts: packaging,
      defaultPricingMode: _pricingMode,
      defaultMultiplier: _parsePositive(
        _multiplierController,
        current.defaultMultiplier,
      ),
      defaultMarginPercent: _parseNonNegative(
        _marginController,
        current.defaultMarginPercent,
      ),
    ).sanitized();

    await ref.read(appPreferencesProvider.notifier).setPricingDefaults(next);
    await LabHaptics.stepCompleted();
    if (mounted) await Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const pricing = PricingService();
    final activeSymbol = pricing.currencySymbolFor(_currencyCode).trim();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          l10n.pricingDefaultsTitle,
          style: AppTypography.headline(context),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(
            l10n.save,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            _buildSectionHeader(l10n.currencyLabel.toUpperCase()),
            _buildGroupedCard([
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kSupportedCurrencies.map((code) {
                    final selected = _currencyCode == code;
                    final symbol = pricing.currencySymbolFor(code).trim();
                    return CupertinoButton(
                      key: ValueKey('currency_$code'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: const Size(52, 44),
                      color: selected
                          ? AppColors.accent.resolveFrom(context)
                          : AppColors.tertiarySystemGroupedBackground
                              .resolveFrom(context),
                      borderRadius: BorderRadius.circular(10),
                      onPressed: () {
                        LabHaptics.selection();
                        setState(() => _currencyCode = code);
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            code,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.onAccent(context)
                                  : AppColors.label.resolveFrom(context),
                            ),
                          ),
                          if (symbol != code) ...[
                            const SizedBox(width: 4),
                            Text(
                              symbol,
                              style: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? AppColors.onAccent(context)
                                    : AppColors.secondaryLabel
                                        .resolveFrom(context),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ]),
            const SizedBox(height: 22),
            _buildSectionHeader(l10n.alcoholAndSolventSection),
            _buildGroupedCard([
              _buildNumberRow(
                label: '${l10n.alcoholCostPerLiterLabel} ($activeSymbol)',
                controller: _alcoholCostController,
                fieldKey: const ValueKey('alcohol_cost_per_liter_field'),
                placeholder: '0.00',
              ),
              _buildDivider(),
              _buildNumberRow(
                label: l10n.alcoholDensityLabel,
                controller: _alcoholDensityController,
                fieldKey: const ValueKey('alcohol_density_field'),
                placeholder: '0.81',
              ),
              _buildDivider(),
              _buildNumberRow(
                label: '${l10n.solventCostPerGramLabel} ($activeSymbol)',
                controller: _solventCostController,
                fieldKey: const ValueKey('solvent_cost_per_gram_field'),
                placeholder: '0.00',
              ),
              _buildDivider(),
              _buildNumberRow(
                label: l10n.oilDensityFallbackLabel,
                controller: _oilDensityController,
                fieldKey: const ValueKey('oil_density_fallback_field'),
                placeholder: '0.95',
              ),
            ]),
            const SizedBox(height: 22),
            _buildSectionHeader(l10n.packagingDefaultsSection),
            _buildGroupedCard([
              for (int i = 0; i < kStandardBottleSizesMl.length; i++) ...[
                if (i > 0) _buildDivider(),
                _buildNumberRow(
                  label:
                      '${l10n.bottleMlLabel(kStandardBottleSizesMl[i])} ($activeSymbol)',
                  controller: _packagingControllers[kStandardBottleSizesMl[i]]!,
                  fieldKey: ValueKey(
                    'default_packaging_${kStandardBottleSizesMl[i]}_field',
                  ),
                  placeholder: '0.00',
                ),
              ],
            ]),
            const SizedBox(height: 22),
            _buildSectionHeader(l10n.pricingRuleSection),
            _buildGroupedCard([
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.defaultPricingRuleLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<PricingMode>(
                        groupValue: _pricingMode,
                        thumbColor: AppColors.accent.resolveFrom(context),
                        backgroundColor:
                            AppColors.recessedWell.resolveFrom(context),
                        children: {
                          PricingMode.multiplier: _segmentLabel(
                            context,
                            l10n.multiplierModeLabel,
                            _pricingMode == PricingMode.multiplier,
                          ),
                          PricingMode.marginPercent: _segmentLabel(
                            context,
                            l10n.marginModeLabel,
                            _pricingMode == PricingMode.marginPercent,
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
                  ],
                ),
              ),
              _buildDivider(),
              if (_pricingMode == PricingMode.multiplier)
                _buildNumberRow(
                  label: l10n.multiplierValueLabel,
                  controller: _multiplierController,
                  fieldKey: const ValueKey('default_multiplier_field'),
                  placeholder: '2.5',
                )
              else
                _buildNumberRow(
                  label: l10n.marginPercentValueLabel,
                  controller: _marginController,
                  fieldKey: const ValueKey('default_margin_field'),
                  placeholder: '60',
                ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _segmentLabel(BuildContext context, String text, bool selected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected
              ? AppColors.onAccent(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: AppColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.cardBorder.resolveFrom(context),
          width: 0.75,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 0.5,
      margin: const EdgeInsetsDirectional.only(start: 16),
      color: AppColors.separator.resolveFrom(context),
    );
  }

  Widget _buildNumberRow({
    required String label,
    required TextEditingController controller,
    required Key fieldKey,
    required String placeholder,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.label.resolveFrom(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: CupertinoTextField(
              key: fieldKey,
              controller: controller,
              placeholder: placeholder,
              textAlign: TextAlign.end,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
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
            ),
          ),
        ],
      ),
    );
  }
}
