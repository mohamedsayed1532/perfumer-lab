import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/services/maceration_calculator.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

/// Maceration Dilution Helper: strictly weight-by-weight (w/w% in grams)
/// for finishing an already-compounded oil mass on the bench scale.
class MacerationHelperScreen extends StatefulWidget {
  final double initialOilGrams;
  final double initialConcentrationPercent;

  const MacerationHelperScreen({
    super.key,
    this.initialOilGrams = 18.4,
    this.initialConcentrationPercent = 20.0,
  });

  @override
  State<MacerationHelperScreen> createState() => _MacerationHelperScreenState();
}

class _MacerationHelperScreenState extends State<MacerationHelperScreen> {
  late final TextEditingController _oilController;
  late final TextEditingController _concController;
  late final TextEditingController _waterController;

  @override
  void initState() {
    super.initState();
    _oilController =
        TextEditingController(text: widget.initialOilGrams.toStringAsFixed(2));
    _concController = TextEditingController(
        text: widget.initialConcentrationPercent.toStringAsFixed(0));
    _waterController = TextEditingController(text: '5');
  }

  @override
  void dispose() {
    _oilController.dispose();
    _concController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oil = double.tryParse(_oilController.text) ?? 0.0;
    final conc = double.tryParse(_concController.text) ?? 20.0;
    final water = double.tryParse(_waterController.text) ?? 0.0;
    final res = MacerationCalculator.calculate(
      oilGrams: oil,
      targetConcentrationPercent: conc,
      waterPercent: water,
    );
    final accent = AppColors.accent.resolveFrom(context);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: const Text('Maceration Dilution (g)'),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              LiquidGlass(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Actual Concentrate Oil on Scale (g)',
                        style: AppTypography.subheadline(context)),
                    const SizedBox(height: 6),
                    CupertinoTextField(
                      controller: _oilController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      padding: const EdgeInsets.all(10),
                      suffix: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Text('g'),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    Text('Target Strength % (w/w)',
                        style: AppTypography.subheadline(context)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final c in [10, 15, 20, 25, 30]) ...[
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _concController.text = '$c'),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: (conc - c).abs() < 0.05
                                      ? accent
                                      : AppColors.recessedWell
                                          .resolveFrom(context),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$c%',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: (conc - c).abs() < 0.05
                                        ? AppColors.onAccent(context)
                                        : AppColors.label.resolveFrom(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (c != 30) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    CupertinoTextField(
                      controller: _concController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      padding: const EdgeInsets.all(10),
                      suffix: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Text('%'),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    Text('Distilled Water % (w/w)',
                        style: AppTypography.subheadline(context)),
                    const SizedBox(height: 6),
                    CupertinoTextField(
                      controller: _waterController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      padding: const EdgeInsets.all(10),
                      suffix: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Text('%'),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              LiquidGlass(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ADD ON SCALE (GRAMS)',
                        style: AppTypography.caption1(context)),
                    const SizedBox(height: 10),
                    _row(context, 'Perfumer’s Alcohol 96°',
                        '${res.alcoholGrams.toStringAsFixed(2)} g',
                        accent: accent),
                    const SizedBox(height: 8),
                    _row(context, 'Distilled Water',
                        '${res.waterGrams.toStringAsFixed(2)} g'),
                    const SizedBox(height: 10),
                    Container(
                      height: 0.75,
                      color: AppColors.separator.resolveFrom(context),
                    ),
                    const SizedBox(height: 10),
                    _row(context, 'Total Finished Batch',
                        '${res.totalBatchGrams.toStringAsFixed(2)} g',
                        bold: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String val,
      {Color? accent, bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: bold
              ? AppTypography.headline(context)
              : AppTypography.body(context),
        ),
        Text(
          val,
          style: AppTypography.precisionNumber(context, fontSize: bold ? 20 : 17)
              .copyWith(color: accent),
        ),
      ],
    );
  }
}
