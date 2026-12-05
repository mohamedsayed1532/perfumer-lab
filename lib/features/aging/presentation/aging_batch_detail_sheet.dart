import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import '../data/aging_repository.dart';
import 'add_evaluation_sheet.dart';
import 'edit_aging_batch_sheet.dart';

/// Displays live elapsed & remaining aging counters (days + HH:mm:ss),
/// batch parameters, sensory evaluation history, and an Edit Batch action.
class AgingBatchDetailSheet extends ConsumerStatefulWidget {
  final AgingBatche batch;
  const AgingBatchDetailSheet({super.key, required this.batch});

  @override
  ConsumerState<AgingBatchDetailSheet> createState() =>
      _AgingBatchDetailSheetState();
}

class _AgingBatchDetailSheetState
    extends ConsumerState<AgingBatchDetailSheet> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatClock(Duration duration) {
    final safe = duration.isNegative ? Duration.zero : duration;
    final hours = (safe.inHours % 24).toString().padLeft(2, '0');
    final mins = (safe.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (safe.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeCurrencyCode = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults.currencyCode),
    );
    final activeBatches = ref.watch(activeAgingBatchesStreamProvider).value;
    final currentBatch = activeBatches?.firstWhere(
          (b) => b.id == widget.batch.id,
          orElse: () => widget.batch,
        ) ??
        widget.batch;

    final elapsed = _now.difference(currentBatch.startDate);
    final safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final targetDuration = Duration(days: currentBatch.targetAgingDays);
    final remaining = targetDuration - safeElapsed;
    final isDone = remaining <= Duration.zero;
    final safeRemaining = isDone ? Duration.zero : remaining;

    final progress = targetDuration.inSeconds > 0
        ? (safeElapsed.inSeconds / targetDuration.inSeconds).clamp(0.0, 1.0)
        : 1.0;

    final isMaturation = currentBatch.stage == 'maturation';
    final stageColor = isMaturation
        ? AppColors.naturalGreen.resolveFrom(context)
        : AppColors.accent.resolveFrom(context);

    final evaluationsAsync = ref.watch(_batchEvaluationsProvider(currentBatch.id));

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(
          l10n.agingBatchDetailsTitle,
          style: AppTypography.headline(context),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => _openEdit(context, currentBatch),
          child: Text(
            l10n.editBatch,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            LiquidGlass(
              padding: const EdgeInsets.all(16),
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isMaturation
                            ? l10n.maturationOil
                            : l10n.macerationPerfume,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: stageColor,
                        ),
                      ),
                      Text(
                        currentBatch.batchNumber,
                        style: AppTypography.monoData(context, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentBatch.name,
                    style: AppTypography.atelierCardTitle(context, fontSize: 20),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTimerWell(
                          context,
                          label: l10n.elapsedTimeLabel,
                          daysText: l10n.daysShortUnit(safeElapsed.inDays),
                          clockText: _formatClock(safeElapsed),
                          color: AppColors.accent.resolveFrom(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTimerWell(
                          context,
                          label: l10n.remainingTimeLabel,
                          daysText: isDone
                              ? l10n.maturityTargetReached
                              : l10n.daysShortUnit(safeRemaining.inDays),
                          clockText: _formatClock(safeRemaining),
                          color: isDone
                              ? AppColors.naturalGreen.resolveFrom(context)
                              : AppColors.accentInk.resolveFrom(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      width: double.infinity,
                      height: 6,
                      color: AppColors.cardBorder.resolveFrom(context),
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: progress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.naturalGreen.resolveFrom(context)
                                : stageColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildSectionHeader(context, l10n.parametersSection),
            _buildGroupedCard(context, [
              _buildInfoRow(
                context,
                l10n.totalBatchGramsLabel,
                '\u200E${currentBatch.totalWeightGrams.toStringAsFixed(1)} g',
              ),
              _buildDivider(context),
              _buildInfoRow(
                context,
                l10n.concentrationPercentLabel,
                '${currentBatch.concentrationPercent.toStringAsFixed(0)}%',
              ),
              _buildDivider(context),
              _buildInfoRow(
                context,
                l10n.waterPercentLabel,
                '${currentBatch.waterPercent.toStringAsFixed(1)}%',
              ),
              if (currentBatch.alcoholType != null &&
                  currentBatch.alcoholType!.isNotEmpty) ...[
                _buildDivider(context),
                _buildInfoRow(
                  context,
                  l10n.alcoholUsedLabel,
                  currentBatch.alcoholType! == '96° Perfumer’s Alcohol' ||
                          currentBatch.alcoholType! == "96° Perfumer's Alcohol"
                      ? l10n.perfumersAlcohol96
                      : currentBatch.alcoholType!,
                ),
              ],
              _buildDivider(context),
              _buildInfoRow(
                context,
                l10n.targetDaysLabel,
                '${currentBatch.targetAgingDays}',
              ),
              if (currentBatch.snapshotTotalCost != null) ...[
                _buildDivider(context),
                _buildProductionCostRow(
                  context,
                  currentBatch,
                  activeCurrencyCode,
                ),
              ],
            ]),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionHeader(context, l10n.sensoryHistorySection),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  onPressed: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => AddEvaluationSheet(batch: currentBatch),
                      ),
                    );
                  },
                  child: Text(
                    '+ ${l10n.logSensoryCheck}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                ),
              ],
            ),
            evaluationsAsync.when(
              data: (evals) {
                if (evals.isEmpty) {
                  return LiquidGlass(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l10n.noEvaluationsYet,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  );
                }
                return Column(
                  children: evals
                      .map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: LiquidGlass(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        l10n.evaluationDayTitle(e.dayNumber),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${e.alcoholSoftness}/5 • ${e.harmonyScore}/5',
                                        style: AppTypography.monoData(
                                            context, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  if (e.perfumerNotes != null &&
                                      e.perfumerNotes!.trim().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      e.perfumerNotes!,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.secondaryLabel
                                            .resolveFrom(context),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ))
                      .toList(),
                );
              },
              loading: () => const Center(child: CupertinoActivityIndicator()),
              error: (err, _) => Text(l10n.errorPrefix('$err')),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: LiquidGlassButton(
                style: LiquidGlassButtonStyle.primary,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                borderRadius: BorderRadius.circular(14),
                onPressed: () => _openEdit(context, currentBatch),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.pencil,
                      size: 18,
                      color: AppColors.onAccent(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.editBatch,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.onAccent(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  void _openEdit(BuildContext context, AgingBatche currentBatch) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => EditAgingBatchSheet(batch: currentBatch),
      ),
    );
  }

  Widget _buildTimerWell(
    BuildContext context, {
    required String label,
    required String daysText,
    required String clockText,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.recessedWell.resolveFrom(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.cardBorder.resolveFrom(context),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              color: AppColors.tertiaryLabel.resolveFrom(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            daysText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              clockText,
              style: AppTypography.precisionNumber(context, fontSize: 18)
                  .copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(BuildContext context, List<Widget> children) {
    return LiquidGlass(
      borderRadius: BorderRadius.circular(16),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              color: AppColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.label.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductionCostRow(
    BuildContext context,
    AgingBatche batch,
    String fallbackCurrencyCode,
  ) {
    final l10n = context.l10n;
    const pricing = PricingService();
    final currencyCode = batch.snapshotCurrencyCode ?? fallbackCurrencyCode;
    final totalCost = batch.snapshotTotalCost!;
    final perGram = batch.snapshotCostPerGram ??
        (batch.totalWeightGrams > 0
            ? totalCost / batch.totalWeightGrams
            : 0.0);
    final unpricedCount = batch.snapshotUnpricedCount ?? 0;

    final totalFormatted = pricing.formatMoney(totalCost, currencyCode);
    final perGramFormatted = pricing.formatMoney(perGram, currencyCode);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.productionCostLabel,
            style: TextStyle(
              fontSize: 14.5,
              color: AppColors.secondaryLabel.resolveFrom(context),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$totalFormatted ($perGramFormatted / ${l10n.gramUnitShort})',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.label.resolveFrom(context),
                  ),
                ),
                if (unpricedCount > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemOrange
                          .resolveFrom(context)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: CupertinoColors.systemOrange
                            .resolveFrom(context)
                            .withValues(alpha: 0.45),
                        width: 0.6,
                      ),
                    ),
                    child: Text(
                      l10n.unpricedItemsSuffix(unpricedCount),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.systemOrange.resolveFrom(context),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      height: 0.5,
      margin: const EdgeInsetsDirectional.only(start: 16),
      color: AppColors.separator.resolveFrom(context),
    );
  }
}

final _batchEvaluationsProvider =
    StreamProvider.autoDispose.family<List<AgingEvaluation>, String>((ref, id) {
  return ref.watch(agingRepositoryProvider).watchEvaluationsForBatch(id);
});
