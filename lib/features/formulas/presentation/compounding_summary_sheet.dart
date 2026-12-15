import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/aging/presentation/maceration_helper_screen.dart';
import 'package:perfumery_lab/features/formulas/data/formula_pdf_exporter.dart';
import '../data/formulas_repository.dart';

class CompoundingSummarySheet extends StatelessWidget {
  final CompoundingExecutionResult result;
  final FormulaWithMaterials formulaData;

  const CompoundingSummarySheet({
    super.key,
    required this.result,
    required this.formulaData,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassBackground(
      child: CupertinoPopupSurface(
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Grabber & Title
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryLabel.resolveFrom(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: CupertinoColors.systemGreen
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              CupertinoIcons.checkmark_alt,
                              color: CupertinoColors.systemGreen,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.compoundingComplete,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.label.resolveFrom(context),
                                  ),
                                ),
                                Text(
                                  context.l10n
                                      .batchWithNumber(result.batchNumber),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryLabel
                                        .resolveFrom(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    CupertinoButton(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      child: Text(context.l10n.done),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Metrics highlight card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.recessedWell.resolveFrom(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.cardBorder.resolveFrom(context),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildMetric(
                          context,
                          label: context.l10n.yieldWeighedLabel,
                          value:
                              '${result.totalWeighedGrams.toStringAsFixed(2)} g',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: const Color(0x2AFFFFFF),
                      ),
                      Expanded(
                        child: _buildMetric(
                          context,
                          label: context.l10n.agingStageLabel,
                          value: context.l10n.maturation14dValue,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: const Color(0x2AFFFFFF),
                      ),
                      Expanded(
                        child: _buildMetric(
                          context,
                          label: context.l10n.inventoryLabel,
                          value: context.l10n.deductedCountValue(
                              '${result.itemResults.length}'),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  context.l10n.stockDeductionSummary,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 8),

                // Deducted Items List
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: result.itemResults.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, index) {
                      final item = result.itemResults[index];
                      final isLow = item.remainingStockGrams < 10.0 &&
                          item.remainingStockGrams >= 0.0;
                      final isDeficit = item.remainingStockGrams < 0.0;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0x12FFFFFF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDeficit
                                ? const Color(0x4DFF3B30)
                                : isLow
                                    ? const Color(0x4DFF9500)
                                    : const Color(0x1FFFFFFF),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.materialName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    context.l10n.deductedGramsLine(
                                        item.weighedGrams.toStringAsFixed(3)),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.secondaryLabel
                                          .resolveFrom(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  context.l10n.gramsLeftShort(
                                      item.remainingStockGrams.toStringAsFixed(1)),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDeficit
                                        ? CupertinoColors.systemRed
                                        : isLow
                                            ? CupertinoColors.systemOrange
                                            : AppColors.label
                                                .resolveFrom(context),
                                  ),
                                ),
                                if (isDeficit)
                                  Text(
                                    context.l10n.depletedDeficit,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: CupertinoColors.systemRed,
                                    ),
                                  )
                                else if (isLow)
                                  Text(
                                    context.l10n.lowStockAlert,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: CupertinoColors.systemOrange,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Primary Action: Export Lab Binder Worksheet (PDF)
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton.filled(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    onPressed: () async {
                      await LabHaptics.selection();
                      await _exportBatchWorksheet();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(CupertinoIcons.square_arrow_up,
                            size: 18, color: AppColors.onAccent(context)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.exportLabBatchSheetBtn,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onAccent(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    color: AppColors.recessedWell.resolveFrom(context),
                    borderRadius: BorderRadius.circular(14),
                    onPressed: () {
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => MacerationHelperScreen(
                            initialOilGrams: result.totalWeighedGrams,
                            initialConcentrationPercent:
                                formulaData.formula.targetConcentrationPercent,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      context.l10n.calcMacerationBtn,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent.resolveFrom(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(BuildContext context,
      {required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: AppColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBatchWorksheet() =>
      FormulaPdfExporter.exportAndPrintBatchWorksheetPdf(result, formulaData);
}
