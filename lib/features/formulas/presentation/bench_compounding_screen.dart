import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_safety_service.dart';
import 'package:perfumery_lab/core/services/lab_notification_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import '../data/formulas_repository.dart';
import 'ble_scale_picker_sheet.dart';
import 'compounding_summary_sheet.dart';

class BenchCompoundingScreen extends ConsumerStatefulWidget {
  final FormulaWithMaterials formulaWithMaterials;
  const BenchCompoundingScreen({super.key, required this.formulaWithMaterials});

  @override
  ConsumerState<BenchCompoundingScreen> createState() =>
      _BenchCompoundingScreenState();
}

class _BenchCompoundingScreenState
    extends ConsumerState<BenchCompoundingScreen> {
  double _targetBatchGrams = 50.0; // Default 50g bench batch
  bool _showVolumeMl = false;
  bool _isCompoundingStarted = false;
  int _currentStepIndex = 0;
  late final TextEditingController _batchController;
  late final TextEditingController _stepWeightController;
  final Map<String, double> _addedWeights = {};
  final Set<String> _completedItems = {};

  @override
  void initState() {
    super.initState();
    _batchController =
        TextEditingController(text: _targetBatchGrams.toStringAsFixed(0));
    _stepWeightController = TextEditingController();
    unawaited(WakelockPlus.enable().catchError((_) {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIfraSafetyAdvisory();
    });
  }

  @override
  void dispose() {
    _batchController.dispose();
    _stepWeightController.dispose();
    unawaited(WakelockPlus.disable().catchError((_) {}));
    super.dispose();
  }

  void _syncStepController(
    List<FormulaItemWithMaterial> items,
    double totalPpt,
  ) {
    if (items.isEmpty || _currentStepIndex >= items.length) return;
    final row = items[_currentStepIndex];
    final target = (row.item.partsPerThousand / totalPpt) * _targetBatchGrams;
    final existing = _addedWeights[row.item.id];
    _stepWeightController.text = (existing ?? target).toStringAsFixed(3);
  }

  void _startCompounding(
    List<FormulaItemWithMaterial> items,
    double totalPpt,
  ) {
    if (items.isEmpty) return;
    setState(() {
      _isCompoundingStarted = true;
      _currentStepIndex = 0;
      _syncStepController(items, totalPpt);
    });
  }

  void _checkIfraSafetyAdvisory() {
    const ifraService = IfraSafetyService();
    final items = widget.formulaWithMaterials.items;
    final formula = widget.formulaWithMaterials.formula;

    final inputs = items
        .map(
          (i) => FormulaItemSafetyInput(
            id: i.item.id,
            name: i.material.name,
            partsPerThousand: i.item.partsPerThousand,
            specifiedDilutionPercent: i.item.specifiedDilutionPercent,
            idealMaxPercent: i.material.idealMaxPercent,
          ),
        )
        .toList();

    final evaluation = ifraService.evaluateFormulaSafety(
      targetConcentrationPercent: formula.targetConcentrationPercent,
      items: inputs,
    );

    if (!evaluation.isCompliant && mounted) {
      final l10n = context.l10n;
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(CupertinoIcons.exclamationmark_shield_fill,
                  color: CupertinoColors.systemRed, size: 20),
              const SizedBox(width: 6),
              Text(l10n.ifraSafetyAdvisory),
            ],
          ),
          content: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.benchIfraWarningContent(
                '${evaluation.violations.length}',
                formula.targetConcentrationPercent.toStringAsFixed(0),
              ),
              style: const TextStyle(fontSize: 13.5, height: 1.35),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              child: Text(l10n.acknowledgeProceed),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formula = widget.formulaWithMaterials.formula;
    final items = widget.formulaWithMaterials.items;
    final totalPpt = widget.formulaWithMaterials.totalPpt > 0
        ? widget.formulaWithMaterials.totalPpt
        : 1000.0;

    double totalAddedSoFar = _addedWeights.values.fold(0.0, (a, b) => a + b);
    double progressPercent = (_targetBatchGrams > 0)
        ? (totalAddedSoFar / _targetBatchGrams).clamp(0.0, 1.0)
        : 0.0;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.compoundingTitle(formula.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.headline(context),
            ),
          ),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _showTargetBatchDialog,
            child: Text(
              l10n.targetBadge(_targetBatchGrams.toStringAsFixed(0)),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accentInk.resolveFrom(context),
              ),
            ),
          ),
        ),
        child: SafeArea(
          child: !_isCompoundingStarted
              ? _buildPrepStage(context, items, totalPpt)
              : _buildStepWeighingStage(
                  context,
                  items,
                  totalPpt,
                  totalAddedSoFar,
                  progressPercent,
                ),
        ),
      ),
    );
  }

  Widget _buildPrepStage(
    BuildContext context,
    List<FormulaItemWithMaterial> items,
    double totalPpt,
  ) {
    final l10n = context.l10n;
    final accent = AppColors.accent.resolveFrom(context);
    final shortageCount = items.where((r) {
      final req = (r.item.partsPerThousand / totalPpt) * _targetBatchGrams;
      return r.material.stockGrams < req;
    }).length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: LiquidGlass(
            padding: const EdgeInsets.all(14),
            borderRadius: BorderRadius.circular(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.setTargetBatchSize,
                  style: AppTypography.headline(context),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final preset in [10, 30, 50, 100]) ...[
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            LabHaptics.selection();
                            setState(() {
                              _targetBatchGrams = preset.toDouble();
                              _batchController.text = "$preset";
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (_targetBatchGrams - preset).abs() < 0.01
                                  ? accent.withValues(alpha: 0.24)
                                  : AppColors.recessedWell.resolveFrom(context),
                              borderRadius: BorderRadius.circular(9),
                              border: (_targetBatchGrams - preset).abs() < 0.01
                                  ? Border.all(
                                      color: accent.withValues(alpha: 0.55),
                                      width: 0.75,
                                    )
                                  : null,
                            ),
                            child: Text(
                              "${preset}g",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: (_targetBatchGrams - preset).abs() < 0.01
                                    ? LiquidGlassSegmentedControl
                                        .selectedTextColor(context)
                                    : AppColors.label.resolveFrom(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (preset != 100) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                CupertinoTextField(
                  controller: _batchController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  prefix: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    child: Text(
                      l10n.batchMassColon,
                      style: AppTypography.subheadline(context),
                    ),
                  ),
                  suffix: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Text(l10n.gramsUnit,
                        style: AppTypography.subheadline(context)),
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val);
                    if (parsed != null && parsed > 0) {
                      setState(() => _targetBatchGrams = parsed);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.requiredMaterialsCount('${items.length}'),
                style: AppTypography.caption1(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryLabel.resolveFrom(context),
                ),
              ),
              if (shortageCount > 0)
                Text(
                  l10n.lowStockCount('$shortageCount'),
                  style: AppTypography.caption1(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.systemOrange,
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              LiquidGlass(
                isContentLayer: true,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      if (index > 0)
                        Container(
                          height: 0.5,
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          color: AppColors.separator
                              .resolveFrom(context)
                              .withValues(alpha: 0.35),
                        ),
                      Builder(
                        builder: (context) {
                          final row = items[index];
                          final reqGrams =
                              (row.item.partsPerThousand / totalPpt) *
                                  _targetBatchGrams;
                          final density = row.material.density ?? 1.0;
                          final reqMl =
                              density > 0 ? reqGrams / density : reqGrams;
                          final lowStock = row.material.stockGrams < reqGrams;
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 24,
                                  child: Text(
                                    "${index + 1}".padLeft(2, "0"),
                                    style: AppTypography.monoData(
                                      context,
                                      fontSize: 11.5,
                                      color: AppColors.tertiaryLabel
                                          .resolveFrom(context),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        row.material.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.atelierCardTitle(
                                            context,
                                            fontSize: 15.5),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.dilutionStockLine(
                                          row.item.specifiedDilutionPercent
                                              .toStringAsFixed(0),
                                          row.material.stockGrams
                                              .toStringAsFixed(1),
                                        ),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: lowStock
                                              ? CupertinoColors.systemOrange
                                              : AppColors.secondaryLabel
                                                  .resolveFrom(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "${reqGrams.toStringAsFixed(3)} g",
                                      style: AppTypography.precisionNumber(
                                        context,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    Text(
                                      l10n.approxMlLine(
                                          reqMl.toStringAsFixed(2)),
                                      style: AppTypography.caption1(context),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: CupertinoButton.filled(
              borderRadius: BorderRadius.circular(16),
              onPressed: items.isEmpty
                  ? null
                  : () => _startCompounding(items, totalPpt),
              child: Text(
                l10n.startCompoundingMass(
                  _targetBatchGrams.toStringAsFixed(0),
                ),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onAccent(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepWeighingStage(
    BuildContext context,
    List<FormulaItemWithMaterial> items,
    double totalPpt,
    double totalAddedSoFar,
    double progressPercent,
  ) {
    final l10n = context.l10n;
    final accent = AppColors.accent.resolveFrom(context);
    final allDone = items.isNotEmpty && _completedItems.length >= items.length;
    final activeIndex = _currentStepIndex.clamp(0, items.length - 1);
    final row = items[activeIndex];
    final targetGrams =
        (row.item.partsPerThousand / totalPpt) * _targetBatchGrams;
    final density = row.material.density ?? 1.0;
    final targetMl = density > 0 ? targetGrams / density : targetGrams;
    final lowStock = row.material.stockGrams < targetGrams;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: LiquidGlass(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                Text(
                  '\u200E${totalAddedSoFar.toStringAsFixed(2)} g',
                  style: AppTypography.precisionNumber(context, fontSize: 32),
                ),
                const SizedBox(height: 3),
                Text(
                  '${l10n.cumulative} • ${l10n.targetMass}: ${_targetBatchGrams.toStringAsFixed(0)} g • ${l10n.stepLabel} ${activeIndex + 1}/${items.length}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    width: double.infinity,
                    height: 5,
                    color: AppColors.recessedWell.resolveFrom(context),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: progressPercent,
                        child: Container(
                          color: progressPercent >= 1.0
                              ? AppColors.naturalGreen.resolveFrom(context)
                              : accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: LiquidGlass(
              padding: const EdgeInsets.all(18),
              borderRadius: BorderRadius.circular(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.noteStepTag(
                            (switch (row.material.pyramidNote.toLowerCase()) {
                              'top' => l10n.topNote,
                              'heart' || 'middle' => l10n.heartNote,
                              _ => l10n.baseNote,
                            })
                                .toUpperCase(),
                            '${activeIndex + 1}',
                          ),
                          style: AppTypography.caption1(context).copyWith(
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _isCompoundingStarted = false),
                        child: Text(
                          l10n.prepListBtn,
                          style: AppTypography.caption1(context).copyWith(
                            fontWeight: FontWeight.w600,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    row.material.name,
                    style: AppTypography.title2(context),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.dilutionStockDetail(
                      row.item.specifiedDilutionPercent.toStringAsFixed(0),
                      row.material.stockGrams.toStringAsFixed(1),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      color: lowStock
                          ? CupertinoColors.systemOrange
                          : AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () => setState(() => _showVolumeMl = !_showVolumeMl),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.recessedWell.resolveFrom(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _showVolumeMl
                                    ? l10n.targetVolumeDensity(
                                        density.toStringAsFixed(2),
                                      )
                                    : l10n.targetWeightHeader,
                                style: AppTypography.caption1(context),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _showVolumeMl
                                    ? "${targetMl.toStringAsFixed(2)} ml"
                                    : "${targetGrams.toStringAsFixed(3)} g",
                                style: AppTypography.precisionNumber(
                                  context,
                                  fontSize: 26,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            _showVolumeMl ? l10n.switchToGrams : l10n.tapForMl,
                            style: AppTypography.caption1(context).copyWith(
                              fontWeight: FontWeight.w600,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CupertinoTextField(
                          controller: _stepWeightController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          style: AppTypography.precisionNumber(
                            context,
                            fontSize: 18,
                          ),
                          suffix: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: Text(l10n.gramsUnit,
                                style: AppTypography.headline(context)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      CupertinoButton(
                        padding: const EdgeInsets.all(12),
                        color: AppColors.recessedWell.resolveFrom(context),
                        borderRadius: BorderRadius.circular(12),
                        onPressed: () async {
                          final grams = await Navigator.push<double>(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const BleScalePickerScreen(),
                            ),
                          );
                          if (grams == null || !mounted) return;
                          setState(() {
                            _stepWeightController.text =
                                grams.toStringAsFixed(3);
                          });
                        },
                        child: Icon(
                          CupertinoIcons.bluetooth,
                          size: 22,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton.filled(
                      borderRadius: BorderRadius.circular(14),
                      onPressed: () {
                        final val =
                            double.tryParse(_stepWeightController.text) ??
                                targetGrams;
                        LabHaptics.selection();
                        setState(() {
                          _addedWeights[row.item.id] = val;
                          _completedItems.add(row.item.id);
                          if (activeIndex < items.length - 1) {
                            _currentStepIndex = activeIndex + 1;
                            _syncStepController(items, totalPpt);
                          }
                        });
                      },
                      child: Text(
                        activeIndex < items.length - 1
                            ? l10n.doneNextMaterial
                            : l10n.done,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onAccent(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        onPressed: activeIndex > 0
                            ? () => setState(() {
                                  _currentStepIndex = activeIndex - 1;
                                  _syncStepController(items, totalPpt);
                                })
                            : null,
                        child: Text(l10n.previousStepBtn),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        onPressed: activeIndex < items.length - 1
                            ? () => setState(() {
                                  _currentStepIndex = activeIndex + 1;
                                  _syncStepController(items, totalPpt);
                                })
                            : null,
                        child: Text(l10n.skipStepBtn),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (allDone || activeIndex == items.length - 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: LiquidGlassSlideAction(
              label: l10n.finishCompounding,
              onSlideComplete: () async {
                await LabHaptics.selection();
                await _finishCompounding();
              },
            ),
          ),
      ],
    );
  }

  void _showTargetBatchDialog() {
    final l10n = context.l10n;
    final controller =
        TextEditingController(text: _targetBatchGrams.toStringAsFixed(0));
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.setTargetBatchSize),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: CupertinoTextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffix: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(l10n.gramsUnit),
            ),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(l10n.updateBtn),
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null && val > 0) {
                setState(() {
                  _targetBatchGrams = val;
                  _batchController.text = val.toStringAsFixed(0);
                  if (_isCompoundingStarted) {
                    final items = widget.formulaWithMaterials.items;
                    final totalPpt = widget.formulaWithMaterials.totalPpt > 0
                        ? widget.formulaWithMaterials.totalPpt
                        : 1000.0;
                    _syncStepController(items, totalPpt);
                  }
                });
              }
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _finishCompounding() async {
    final l10n = context.l10n;
    final items = widget.formulaWithMaterials.items;
    final unweighedCount = items.length - _completedItems.length;

    if (unweighedCount > 0) {
      final shouldProceed = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(l10n.incompleteCompoundingTitle),
          content: Text(l10n.incompleteCompoundingMsg(unweighedCount)),
          actions: [
            CupertinoDialogAction(
              child: Text(l10n.returnToScale),
              onPressed: () => Navigator.pop(ctx, false),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: Text(l10n.finishAnyway),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (shouldProceed != true) return;
    }

    final repo = ref.read(formulasRepositoryProvider);
    final batchNumber =
        'MAT-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 10000}';

    // Map weighed grams by material ID
    final weighedByMaterial = <String, double>{};
    for (final row in items) {
      if (_completedItems.contains(row.item.id)) {
        final weighed = _addedWeights[row.item.id] ?? 0.0;
        if (weighed > 0) {
          weighedByMaterial[row.material.id] = weighed;
        }
      }
    }

    final pricingDefaults = ref.read(appPreferencesProvider).pricingDefaults;

    final result = await repo.compoundBatchAndDeductStock(
      formulaId: widget.formulaWithMaterials.formula.id,
      formulaName: widget.formulaWithMaterials.formula.name,
      batchNumber: batchNumber,
      targetBatchGrams: _targetBatchGrams,
      weighedGramsByMaterialId: weighedByMaterial,
      currencyCode: pricingDefaults.currencyCode,
    );

    await LabHaptics.batchSuccess();

    for (final item in result.itemResults) {
      if (item.remainingStockGrams <= 5.0) {
        unawaited(
          LabNotificationService.instance.showLowStockAlert(
            materialId: item.materialId,
            materialName: item.materialName,
            remainingGrams: item.remainingStockGrams,
          ),
        );
      }
    }

    if (mounted) {
      await showCupertinoModalPopup(
        context: context,
        builder: (ctx) => CompoundingSummarySheet(
          result: result,
          formulaData: widget.formulaWithMaterials,
        ),
      );

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
