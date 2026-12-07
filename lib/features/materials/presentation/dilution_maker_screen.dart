import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_popover_menu.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import '../data/materials_repository.dart';

class DilutionMakerScreen extends ConsumerStatefulWidget {
  final Material? initialMaterial;
  const DilutionMakerScreen({super.key, this.initialMaterial});

  @override
  ConsumerState<DilutionMakerScreen> createState() =>
      _DilutionMakerScreenState();
}

class _DilutionMakerScreenState extends ConsumerState<DilutionMakerScreen> {
  String? _selectedMaterialId;
  String _solvent = 'DPG';
  final _concController = TextEditingController(text: '10');
  final _batchController = TextEditingController(text: '10');
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedMaterialId = widget.initialMaterial?.id;
  }

  @override
  void dispose() {
    _concController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materialsAsync = ref.watch(materialsStreamProvider);
    final accent = AppColors.accent.resolveFrom(context);
    final solventCost = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults.solventCostPerGram),
    );

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.dilutionMakerTitle),
        ),
        child: SafeArea(
          child: materialsAsync.when(
            loading: () => const GlassListSkeletonPage(),
            error: (e, _) => Center(child: Text('$e')),
            data: (materials) {
              if (materials.isEmpty) {
                return Center(child: Text(l10n.noRawMaterialsAvailable));
              }
              final source = materials.firstWhere(
                (m) => m.id == _selectedMaterialId,
                orElse: () => materials.first,
              );
              final targetConc =
                  (double.tryParse(_concController.text) ?? 10.0)
                      .clamp(0.1, source.dilutionPercent);
              final batchGrams =
                  (double.tryParse(_batchController.text) ?? 10.0)
                      .clamp(0.1, 100000.0);
              final sourceUsed =
                  (targetConc / source.dilutionPercent) * batchGrams;
              final solventGrams =
                  (batchGrams - sourceUsed).clamp(0.0, batchGrams);
              final lowStock = source.stockGrams < sourceUsed;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  GestureDetector(
                    onTap: () => _pickMaterial(context, materials),
                    child: LiquidGlass(
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.sourceMaterialWithDilution(
                                      source.dilutionPercent.toStringAsFixed(0)),
                                  style: AppTypography.caption1(context),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  source.name,
                                  style: AppTypography.headline(context),
                                ),
                                Text(
                                  l10n.stockColonGrams(
                                      source.stockGrams.toStringAsFixed(2)),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: lowStock
                                        ? CupertinoColors.systemOrange
                                        : AppColors.secondaryLabel
                                            .resolveFrom(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            CupertinoIcons.chevron_up_chevron_down,
                            size: 16,
                            color: accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.targetConcentrationPercentLabel,
                            style: AppTypography.subheadline(context)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final p in [1, 5, 10, 20]) ...[
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(
                                      () => _concController.text = '$p'),
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: (targetConc - p).abs() < 0.05
                                          ? accent
                                          : AppColors.recessedWell
                                              .resolveFrom(context),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$p%',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: (targetConc - p).abs() < 0.05
                                            ? AppColors.onAccent(context)
                                            : AppColors.label
                                                .resolveFrom(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (p != 20) const SizedBox(width: 8),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        CupertinoTextField(
                          controller: _concController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          padding: const EdgeInsets.all(10),
                          suffix: const Padding(
                            padding: EdgeInsetsDirectional.only(end: 10),
                            child: Text('%'),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.totalDilutionBatchWeightG,
                            style: AppTypography.subheadline(context)),
                        const SizedBox(height: 8),
                        CupertinoTextField(
                          controller: _batchController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          padding: const EdgeInsets.all(10),
                          suffix: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 10),
                            child: Text(l10n.gramUnitShort),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.carrierSolventLabel,
                            style: AppTypography.subheadline(context)),
                        const SizedBox(height: 8),
                        LiquidGlassSegmentedControl<String>(
                          groupValue: _solvent,
                          children: const {
                            'DPG': Text('DPG'),
                            'Ethanol': Text('Ethanol'),
                            'TEC': Text('TEC'),
                            'IPM': Text('IPM'),
                          },
                          onValueChanged: (v) {
                            if (v != null) setState(() => _solvent = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.weighOnScaleHeader,
                            style: AppTypography.caption1(context)),
                        const SizedBox(height: 8),
                        _calcRow(
                          context,
                          source.name,
                          '${sourceUsed.toStringAsFixed(3)} ${l10n.gramUnitShort}',
                          color: lowStock ? CupertinoColors.systemOrange : null,
                        ),
                        const SizedBox(height: 6),
                        _calcRow(
                          context,
                          _solvent,
                          '${solventGrams.toStringAsFixed(3)} ${l10n.gramUnitShort}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  CupertinoButton.filled(
                    borderRadius: BorderRadius.circular(14),
                    onPressed: _saving
                        ? null
                        : () async {
                            setState(() => _saving = true);
                            final res = await ref
                                .read(materialsRepositoryProvider)
                                .createDilutionFromMaterial(
                                  source: source,
                                  targetConcentrationPercent: targetConc,
                                  batchGrams: batchGrams,
                                  solvent: _solvent,
                                  solventCostPerGram: solventCost,
                                );
                            await LabHaptics.batchSuccess();
                            if (!context.mounted) return;
                            setState(() => _saving = false);
                            await showCupertinoDialog<void>(
                              context: context,
                              builder: (ctx) => CupertinoAlertDialog(
                                title: Text(l10n.dilutionSavedTitle),
                                content: Text(
                                  l10n.dilutionSavedMsg(
                                    res.sourceUsedGrams.toStringAsFixed(2),
                                    source.name,
                                    res.solventGrams.toStringAsFixed(2),
                                    _solvent,
                                    batchGrams.toStringAsFixed(1),
                                  ),
                                ),
                                actions: [
                                  CupertinoDialogAction(
                                    child: Text(l10n.ok),
                                    onPressed: () => Navigator.pop(ctx),
                                  ),
                                ],
                              ),
                            );
                          },
                    child: Text(l10n.mixDilutionUpdateStockBtn),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _calcRow(BuildContext context, String label, String val,
      {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: AppTypography.body(context))),
        Text(
          val,
          style: AppTypography.precisionNumber(context, fontSize: 16)
              .copyWith(color: color),
        ),
      ],
    );
  }

  void _pickMaterial(BuildContext anchorContext, List<Material> materials) {
    showGlassPopoverMenu(
      anchorContext: anchorContext,
      width: 260,
      actions: materials
          .take(25)
          .map(
            (m) => GlassPopoverAction(
              label: '${m.name} (${m.dilutionPercent.toStringAsFixed(0)}%)',
              icon: CupertinoIcons.drop,
              isSelected: m.id == _selectedMaterialId,
              onTap: () => setState(() => _selectedMaterialId = m.id),
            ),
          )
          .toList(),
    );
  }
}
