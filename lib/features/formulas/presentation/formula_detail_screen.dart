import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/accords_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/ifra_safety_service.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/core/services/stability_advisor_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_popover_menu.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/aging/presentation/blotter_timer_screen.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/utilities/presentation/bottle_qr_label_sheet.dart';

import '../data/formula_pdf_exporter.dart';
import '../data/formulas_repository.dart';
import 'accords_library_screen.dart';
import 'bench_compounding_screen.dart';
import 'add_or_edit_ingredient_sheet.dart';
import 'widgets/concentration_dial.dart';
import 'create_formula_sheet.dart';
import 'formula_compare_screen.dart';
import 'smart_paste_screen.dart';
import 'widgets/ifra_safety_banner.dart';
import 'widgets/odor_radar_chart.dart';
import 'widgets/olfactory_pyramid_bar.dart';

class FormulaDetailScreen extends ConsumerStatefulWidget {
  final String formulaId;
  const FormulaDetailScreen({super.key, required this.formulaId});

  @override
  ConsumerState<FormulaDetailScreen> createState() =>
      _FormulaDetailScreenState();
}

class _FormulaDetailScreenState extends ConsumerState<FormulaDetailScreen> {
  String _viewMode = 'ppt'; // 'ppt' | 'grams' | 'active'
  int _detailSection = 0; // 0: Formula | 1: Pyramid | 2: IFRA
  String _ifraCategory = 'Cat 4';
  late final Stream<FormulaWithMaterials?> _formulaStream;

  @override
  void initState() {
    super.initState();
    _formulaStream = ref
        .read(formulasRepositoryProvider)
        .watchFormulaWithItems(widget.formulaId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(ifraCatalogProvider).value;

    return StreamBuilder<FormulaWithMaterials?>(
      stream: _formulaStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const GlassListSkeletonPage(withNavigationBar: true);
        }

        final data = snapshot.data!;
        final formula = data.formula;
        final items = data.items;
        final totalPpt = data.totalPpt;
        final totalPercent = totalPpt / 10.0;

        const ifraService = IfraSafetyService();
        final safetyInputs = items.map((i) {
          final std = catalog?.findStandardForMaterial(
            casNumber: i.material.casNumber,
            name: i.material.name,
          );
          final officialLimit = std?.numericLimitFor(_ifraCategory);
          final isProhibited = std?.type == 'PROHIBITION';
          final effectiveLimit = _ifraCategory == 'Cat 4'
              ? (officialLimit ?? i.material.idealMaxPercent)
              : officialLimit;
          return FormulaItemSafetyInput(
            id: i.item.id,
            name: i.material.name,
            partsPerThousand: i.item.partsPerThousand,
            specifiedDilutionPercent: i.item.specifiedDilutionPercent,
            idealMaxPercent: effectiveLimit,
            isProhibited: isProhibited,
          );
        }).toList();

        final ifraEvaluation = ifraService.evaluateFormulaSafety(
          targetConcentrationPercent: formula.targetConcentrationPercent,
          items: safetyInputs,
        );

        return LiquidGlassBackground(
          child: CupertinoPageScaffold(
            backgroundColor: CupertinoColors.transparent,
            navigationBar: CupertinoNavigationBar(
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              middle: GestureDetector(
                onTap: () => _showConcentrationDialSheet(context, ref, formula),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(formula.name, style: AppTypography.headline(context)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${formula.version} • ${formula.targetConcentrationPercent.toStringAsFixed(0)}% EdP',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accentInk.resolveFrom(context),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          CupertinoIcons.chevron_down,
                          size: 10,
                          color: AppColors.accentInk.resolveFrom(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: context.l10n.tabMore,
                    child: Builder(
                      builder: (btnCtx) => CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () =>
                            _showMoreActionsSheet(btnCtx, ref, data),
                        child: const Icon(
                          CupertinoIcons.ellipsis_circle,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: context.l10n.addIngredientTitle,
                    child: CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () =>
                          _showAddIngredientSheet(context, formula.id),
                      child: const Icon(CupertinoIcons.add, size: 24),
                    ),
                  ),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Centered Hero Concentration Dial + Compact Integrity Pill
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            child: Column(
                              children: [
                                Center(
                                  child: GestureDetector(
                                    onTap: () => _showConcentrationDialSheet(
                                      context,
                                      ref,
                                      formula,
                                    ),
                                    child: ConcentrationDialRing(
                                      valuePercent:
                                          formula.targetConcentrationPercent,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                LiquidGlass(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 9,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${totalPpt.toStringAsFixed(1)} / 1,000 ppt',
                                        style: AppTypography.monoData(
                                          context,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        l10n.balancedPercent(
                                          totalPercent.toStringAsFixed(1),
                                        ),
                                        style: AppTypography.monoData(
                                          context,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.naturalGreen
                                              .resolveFrom(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Liquid Glass Section Switcher (Formulas | Pyramid | IFRA)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                            child: LiquidGlassSegmentedControl<int>(
                              groupValue: _detailSection,
                              children: {
                                0: _buildModeTab(
                                  l10n.tabFormulas,
                                  _detailSection == 0,
                                ),
                                1: _buildModeTab(
                                  l10n.pyramidTabLabel,
                                  _detailSection == 1,
                                ),
                                2: _buildModeTab(
                                  l10n.ifra51st,
                                  _detailSection == 2,
                                ),
                              },
                              onValueChanged: (v) {
                                if (v != null)
                                  setState(() => _detailSection = v);
                              },
                            ),
                          ),

                          // IFRA 51st Amendment Safety Banner + Category Selector
                          if (_detailSection == 2)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        l10n.ifraComplianceCheck,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.tertiaryLabel
                                              .resolveFrom(context),
                                        ),
                                      ),
                                      Builder(
                                        builder: (catCtx) => GestureDetector(
                                          onTap: () =>
                                              _pickIfraCategory(catCtx),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 9,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors
                                                  .secondarySystemBackground
                                                  .resolveFrom(context),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.cardBorder
                                                    .resolveFrom(context),
                                                width: 0.75,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  _ifraCategory,
                                                  style: AppTypography.monoData(
                                                    context,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.accentInk
                                                        .resolveFrom(context),
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                Icon(
                                                  CupertinoIcons
                                                      .chevron_up_chevron_down,
                                                  size: 11,
                                                  color: AppColors.accentInk
                                                      .resolveFrom(context),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  IfraSafetyBanner(
                                    evaluation: ifraEvaluation,
                                    targetConcentrationPercent:
                                        formula.targetConcentrationPercent,
                                    categoryKey: _ifraCategory,
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final advisories =
                                          StabilityAdvisorService.evaluate(
                                            items,
                                            targetConcentrationPercent: formula
                                                .targetConcentrationPercent,
                                          );
                                      if (advisories.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Column(
                                          children: advisories.map((w) {
                                            final l = context.l10n;
                                            final (
                                              wTitle,
                                              wDetail,
                                            ) = switch (w.kind) {
                                              StabilityWarningKind.schiffBase =>
                                                (
                                                  l.stabilitySchiffTitle,
                                                  l.stabilitySchiffDetail,
                                                ),
                                              StabilityWarningKind
                                                  .highVanillin =>
                                                (
                                                  l.stabilityVanillinTitle,
                                                  l.stabilityVanillinDetail,
                                                ),
                                              StabilityWarningKind
                                                  .aldehydeOxidation =>
                                                (
                                                  l.stabilityAldehydeTitle,
                                                  l.stabilityAldehydeDetail,
                                                ),
                                              StabilityWarningKind
                                                  .lowStrengthCloudiness =>
                                                (
                                                  l.stabilityCloudinessTitle,
                                                  l.stabilityCloudinessDetail,
                                                ),
                                              null => (w.title, w.detail),
                                            };
                                            return Container(
                                              width: double.infinity,
                                              margin: const EdgeInsets.only(
                                                bottom: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 7,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    (w.isHighRisk
                                                            ? CupertinoColors
                                                                  .systemRed
                                                            : CupertinoColors
                                                                  .systemOrange)
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color:
                                                      (w.isHighRisk
                                                              ? CupertinoColors
                                                                    .systemRed
                                                              : CupertinoColors
                                                                    .systemOrange)
                                                          .withValues(
                                                            alpha: 0.45,
                                                          ),
                                                  width: 0.6,
                                                ),
                                              ),
                                              child: Text(
                                                '$wTitle: $wDetail',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: AppColors.label
                                                      .resolveFrom(context),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                          // Olfactory Balance Bar
                          if (_detailSection == 0 || _detailSection == 1)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: OlfactoryPyramidBar(formulaData: data),
                            ),

                          // Aggregated Formula Odor Profile Breakdown
                          if (_detailSection == 1)
                            Builder(
                              builder: (context) {
                                final odorSlices = computeFormulaOdorBreakdown(
                                  items.map(
                                    (e) => (
                                      partsPerThousand: e.item.partsPerThousand,
                                      odorProfilesJson:
                                          e.material.odorProfilesJson,
                                    ),
                                  ),
                                );
                                if (odorSlices.isEmpty)
                                  return const SizedBox.shrink();
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    4,
                                    16,
                                    4,
                                  ),
                                  child: LiquidGlass(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.formulaOdorProfileTitle,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.tertiaryLabel
                                                .resolveFrom(context),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          child: SizedBox(
                                            height: 6,
                                            child: Row(
                                              children: odorSlices.map((s) {
                                                final flex =
                                                    (s.weightPercent * 10)
                                                        .round()
                                                        .clamp(1, 1000);
                                                return Expanded(
                                                  flex: flex,
                                                  child: Container(
                                                    color: parseOdorColor(
                                                      s.colorHex,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 5,
                                          children: odorSlices.take(5).map((s) {
                                            final c = parseOdorColor(
                                              s.colorHex,
                                            );
                                            return Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: c.withValues(
                                                  alpha: 0.14,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: c.withValues(
                                                    alpha: 0.45,
                                                  ),
                                                  width: 0.6,
                                                ),
                                              ),
                                              child: Text(
                                                '${s.family} ${s.weightPercent.toStringAsFixed(0)}%',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.label
                                                      .resolveFrom(context),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                        if (odorSlices.length >= 3) ...[
                                          const SizedBox(height: 12),
                                          Builder(
                                            builder: (context) {
                                              final topSlices = odorSlices
                                                  .take(6)
                                                  .toList();
                                              final maxPct = topSlices
                                                  .fold<double>(
                                                    1.0,
                                                    (m, s) =>
                                                        s.weightPercent > m
                                                        ? s.weightPercent
                                                        : m,
                                                  );
                                              return OdorRadarChart(
                                                axes: topSlices
                                                    .map(
                                                      (s) => OdorRadarAxis(
                                                        label: s.family,
                                                        value:
                                                            s.weightPercent /
                                                            maxPct,
                                                      ),
                                                    )
                                                    .toList(),
                                              );
                                            },
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                          if (_detailSection == 0 && items.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                              child: LiquidGlassSegmentedControl<String>(
                                groupValue: _viewMode,
                                children: {
                                  'ppt': _buildModeTab(
                                    l10n.partsPer1000,
                                    _viewMode == 'ppt',
                                  ),
                                  'grams': _buildModeTab(
                                    l10n.weight100g,
                                    _viewMode == 'grams',
                                  ),
                                  'active': _buildModeTab(
                                    l10n.pureActive,
                                    _viewMode == 'active',
                                  ),
                                },
                                onValueChanged: (v) {
                                  if (v != null) setState(() => _viewMode = v);
                                },
                              ),
                            ),

                          const SizedBox(height: 2),

                          // Ingredients List grouped by Top / Heart / Base
                          if (_detailSection == 0)
                            if (items.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 32,
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        CupertinoIcons.list_bullet_indent,
                                        size: 48,
                                        color: AppColors.tertiaryLabel
                                            .resolveFrom(context),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        l10n.noIngredientsYet,
                                        style: AppTypography.headline(context),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        l10n.noIngredientsHint,
                                        style: AppTypography.subheadline(
                                          context,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      CupertinoButton.filled(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 10,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        onPressed: () =>
                                            _showAddIngredientSheet(
                                              context,
                                              formula.id,
                                            ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              CupertinoIcons.add,
                                              size: 18,
                                              color: AppColors.onAccent(
                                                context,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              l10n.addIngredientTitle,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.onAccent(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              _buildGroupedIngredientsList(
                                context,
                                formula: formula,
                                items: items,
                                totalPpt: totalPpt,
                                ifraService: ifraService,
                                catalog: catalog,
                              ),
                        ],
                      ),
                    ),
                  ),
                  if (items.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      decoration: BoxDecoration(
                        color:
                            CupertinoTheme.brightnessOf(context) ==
                                Brightness.dark
                            ? const Color(0xD90A0D14)
                            : const Color(0xE6EEF3F8),
                        border: Border(
                          top: BorderSide(
                            color: AppColors.separator
                                .resolveFrom(context)
                                .withValues(alpha: 0.35),
                            width: 0.5,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          LiquidGlassButton(
                            style: LiquidGlassButtonStyle.secondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            onPressed: () =>
                                _showAddIngredientSheet(context, formula.id),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  CupertinoIcons.add,
                                  size: 16,
                                  color: AppColors.label.resolveFrom(context),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.addIngredientBtn,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.label.resolveFrom(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: LiquidGlassButton(
                              style: LiquidGlassButtonStyle.primary,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              borderRadius: BorderRadius.circular(14),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (_) => BenchCompoundingScreen(
                                      formulaWithMaterials: data,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    CupertinoIcons.lab_flask_solid,
                                    size: 16,
                                    color: AppColors.onAccent(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      l10n.scaleAndCompound,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.onAccent(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeTab(String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? LiquidGlassSegmentedControl.selectedTextColor(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  void _pickIfraCategory(BuildContext anchorContext) {
    final l10n = anchorContext.l10n;
    final commonCats = [
      ('Cat 1', l10n.ifraCat1Desc),
      ('Cat 2', l10n.ifraCat2Desc),
      ('Cat 3', l10n.ifraCat3Desc),
      ('Cat 4', l10n.ifraCat4Desc),
      ('Cat 5A', l10n.ifraCat5ADesc),
      ('Cat 9', l10n.ifraCat9Desc),
      ('Cat 10A', l10n.ifraCat10ADesc),
      ('Cat 12', l10n.ifraCat12Desc),
    ];
    showGlassPopoverMenu(
      anchorContext: anchorContext,
      width: 245,
      actions: commonCats
          .map(
            (c) => GlassPopoverAction(
              label: c.$2,
              icon: CupertinoIcons.shield_lefthalf_fill,
              isSelected: c.$1 == _ifraCategory,
              onTap: () => setState(() => _ifraCategory = c.$1),
            ),
          )
          .toList(),
    );
  }

  Widget _buildGroupedIngredientsList(
    BuildContext context, {
    required Formula formula,
    required List<FormulaItemWithMaterial> items,
    required double totalPpt,
    required IfraSafetyService ifraService,
    required IfraCatalogData? catalog,
  }) {
    final topItems = <FormulaItemWithMaterial>[];
    final heartItems = <FormulaItemWithMaterial>[];
    final baseItems = <FormulaItemWithMaterial>[];

    for (final row in items) {
      final note = row.material.pyramidNote.toLowerCase().trim();
      if (note == 'top') {
        topItems.add(row);
      } else if (note == 'heart' || note == 'middle') {
        heartItems.add(row);
      } else {
        baseItems.add(row);
      }
    }

    final sections = [
      (
        title: context.l10n.topNotes,
        color: AppColors.accent.resolveFrom(context),
        icon: CupertinoIcons.sparkles,
        rows: topItems,
      ),
      (
        title: context.l10n.heartNotes,
        color: AppColors.naturalGreen.resolveFrom(context),
        icon: CupertinoIcons.heart_fill,
        rows: heartItems,
      ),
      (
        title: context.l10n.baseNotes,
        color: AppColors.secondaryLabel.resolveFrom(context),
        icon: CupertinoIcons.shield_fill,
        rows: baseItems,
      ),
    ].where((s) => s.rows.isNotEmpty).toList();

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final section in sections) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: section.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      section.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.label.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
                Text(
                  _formatSectionTotal(section.rows, totalPpt),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
          LiquidGlass(
            isContentLayer: true,
            padding: EdgeInsets.zero,
            borderRadius: BorderRadius.circular(18),
            child: Column(
              children: [
                for (var idx = 0; idx < section.rows.length; idx++) ...[
                  if (idx > 0)
                    Container(
                      height: 0.5,
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      color: AppColors.separator
                          .resolveFrom(context)
                          .withValues(alpha: 0.35),
                    ),
                  _buildIngredientCard(
                    context,
                    formula: formula,
                    row: section.rows[idx],
                    totalPpt: totalPpt,
                    ifraService: ifraService,
                    catalog: catalog,
                    noteColor: section.color,
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _formatSectionTotal(
    List<FormulaItemWithMaterial> rows,
    double totalPpt,
  ) {
    final sumPpt = rows.fold<double>(
      0.0,
      (sum, r) => sum + r.item.partsPerThousand,
    );
    final pct = totalPpt > 0 ? (sumPpt / totalPpt) * 100.0 : 0.0;
    return '${sumPpt.toStringAsFixed(1)} ppt • ${pct.toStringAsFixed(0)}%';
  }

  Widget _buildIngredientCard(
    BuildContext context, {
    required Formula formula,
    required FormulaItemWithMaterial row,
    required double totalPpt,
    required IfraSafetyService ifraService,
    required IfraCatalogData? catalog,
    required Color noteColor,
  }) {
    final mat = row.material;
    final item = row.item;
    final percent = totalPpt > 0
        ? (item.partsPerThousand / totalPpt) * 100.0
        : item.partsPerThousand / 10.0;

    final std = catalog?.findStandardForMaterial(
      casNumber: mat.casNumber,
      name: mat.name,
    );
    final officialLimit = std?.numericLimitFor(_ifraCategory);
    final isProhibited = std?.type == 'PROHIBITION';
    final effectiveMaxPercent = _ifraCategory == 'Cat 4'
        ? (officialLimit ?? mat.idealMaxPercent)
        : officialLimit;

    final hasIfraLimit =
        isProhibited ||
        (effectiveMaxPercent != null && effectiveMaxPercent > 0);
    final skinExposure = hasIfraLimit
        ? ifraService.calculateSkinExposure(
            partsPerThousand: item.partsPerThousand,
            totalPpt: totalPpt > 0 ? totalPpt : 1000.0,
            specifiedDilutionPercent: item.specifiedDilutionPercent,
            targetConcentrationPercent: formula.targetConcentrationPercent,
          )
        : 0.0;
    final isOverIfra =
        isProhibited ||
        (effectiveMaxPercent != null &&
            effectiveMaxPercent > 0 &&
            skinExposure > (effectiveMaxPercent + 0.00001));

    String primaryMetric;
    String secondaryMetric;
    switch (_viewMode) {
      case 'grams':
        final gramsIn100 = totalPpt > 0
            ? (item.partsPerThousand / totalPpt) * 100.0
            : 0.0;
        primaryMetric = '${gramsIn100.toStringAsFixed(2)} g';
        secondaryMetric = '${item.partsPerThousand.toStringAsFixed(1)} ppt';
        break;
      case 'active':
        final pureActive = percent * (item.specifiedDilutionPercent / 100.0);
        primaryMetric = '${pureActive.toStringAsFixed(2)}%';
        secondaryMetric =
            '${item.specifiedDilutionPercent.toStringAsFixed(0)}% dil.';
        break;
      case 'ppt':
      default:
        primaryMetric = '${item.partsPerThousand.toStringAsFixed(1)} ppt';
        secondaryMetric = '${percent.toStringAsFixed(2)}%';
        break;
    }

    final linkedAccord = ref
        .read(accordsProvider)
        .where((a) => a.linkedMaterialId == mat.id)
        .firstOrNull;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (linkedAccord != null) {
          _showAccordItemActions(context, formula.id, row, linkedAccord);
        } else {
          _openEditIngredientSheet(context, formula.id, row);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: noteColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          mat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.atelierCardTitle(
                            context,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: Text(
                      '${context.l10n.dilutionShort(item.specifiedDilutionPercent.toStringAsFixed(0))}${mat.casNumber != null && mat.casNumber!.isNotEmpty ? ' • \u200E${mat.casNumber}\u200E' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  ),
                  if (hasIfraLimit) ...[
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 14),
                      child: Row(
                        children: [
                          Icon(
                            isOverIfra
                                ? CupertinoIcons.exclamationmark_triangle_fill
                                : CupertinoIcons.checkmark_shield_fill,
                            size: 11,
                            color: isOverIfra
                                ? CupertinoColors.systemRed
                                : CupertinoColors.systemGreen,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              isProhibited
                                  ? context.l10n.ifra51stProhibited
                                  : (isOverIfra
                                        ? context.l10n.ifraViolationShort(
                                            skinExposure.toStringAsFixed(2),
                                            effectiveMaxPercent!
                                                .toStringAsFixed(2),
                                          )
                                        : context.l10n.ifraSafeShort(
                                            _ifraCategory,
                                            skinExposure.toStringAsFixed(2),
                                            effectiveMaxPercent!
                                                .toStringAsFixed(2),
                                          )),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isOverIfra
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isOverIfra
                                    ? CupertinoColors.systemRed
                                    : CupertinoColors.systemGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 54),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    primaryMetric,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.precisionNumber(context, fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    secondaryMetric,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreActionsSheet(
    BuildContext anchorContext,
    WidgetRef ref,
    FormulaWithMaterials data,
  ) {
    final formula = data.formula;
    final l10n = context.l10n;
    showGlassPopoverMenu(
      anchorContext: anchorContext,
      width: 268,
      actions: [
        GlassPopoverAction(
          label: l10n.editFormula,
          icon: CupertinoIcons.pencil,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => CreateFormulaSheet(existing: formula),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.exportFormulaPdf,
          icon: CupertinoIcons.doc_text_fill,
          onTap: () => FormulaPdfExporter.exportAndPrintFormulaPdf(
            data,
            ifraCategory: _ifraCategory,
          ),
        ),
        GlassPopoverAction(
          label: l10n.bottleQrLabel,
          icon: CupertinoIcons.qrcode,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => BottleQrLabelScreen(
                title: formula.name,
                subtitle:
                    '${formula.version} · ${formula.targetConcentrationPercent.toStringAsFixed(0)}%',
                qrPayload: 'perflab:formula:${formula.id}',
              ),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.compareFormulas,
          icon: CupertinoIcons.arrow_right_arrow_left,
          dividerBefore: true,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => FormulaCompareScreen(baseFormula: data),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.normalizeTo1000Ppt,
          icon: CupertinoIcons.slider_horizontal_3,
          onTap: () async {
            await ref
                .read(formulasRepositoryProvider)
                .normalizeFormulaTo1000(formula.id);
            await LabHaptics.selection();
          },
        ),
        GlassPopoverAction(
          label: l10n.smartPasteIngredients,
          icon: CupertinoIcons.doc_on_clipboard,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => SmartPasteScreen(formulaId: formula.id),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.saveAsReusableAccord,
          icon: CupertinoIcons.layers_alt,
          dividerBefore: true,
          onTap: () => _saveFormulaAsAccord(context, ref, data),
        ),
        GlassPopoverAction(
          label: l10n.insertSavedAccord,
          icon: CupertinoIcons.plus_square_on_square,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => AccordsLibraryScreen(targetFormulaId: formula.id),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.blotterLongevityTimer,
          icon: CupertinoIcons.timer,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => BlotterTimerScreen(formulaName: formula.name),
            ),
          ),
        ),
        GlassPopoverAction(
          label: l10n.duplicateAsMod,
          icon: CupertinoIcons.doc_on_doc,
          dividerBefore: true,
          onTap: () => _showDuplicateModDialog(context, ref, formula),
        ),
        GlassPopoverAction(
          label: l10n.deleteFormula,
          icon: CupertinoIcons.trash,
          isDestructive: true,
          onTap: () => _confirmDeleteFormula(context, ref, formula),
        ),
      ],
    );
  }

  void _showAccordItemActions(
    BuildContext context,
    String formulaId,
    FormulaItemWithMaterial row,
    SavedAccord accord,
  ) {
    final l10n = context.l10n;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(
          l10n.accordPartsTitle(
            row.material.name,
            '${accord.ingredients.length}',
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.pop(ctx);
              final accordTotal = accord.totalPpt;
              if (accordTotal <= 0) return;
              final factor = row.item.partsPerThousand / accordTotal;
              await ref
                  .read(formulasRepositoryProvider)
                  .explodeAccordInFormula(
                    formulaId: formulaId,
                    accordItemId: row.item.id,
                    parts: accord.ingredients
                        .map(
                          (i) => (
                            materialId: i.materialId,
                            ppt: double.parse(
                              (i.ppt * factor).toStringAsFixed(2),
                            ),
                            dilutionPercent: i.dilutionPercent,
                          ),
                        )
                        .toList(),
                  );
              await LabHaptics.batchSuccess();
            },
            child: Text(l10n.explodeAccordIntoMaterials),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _openEditIngredientSheet(context, formulaId, row);
            },
            child: Text(l10n.editAccordQuantity),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }

  Future<void> _saveFormulaAsAccord(
    BuildContext context,
    WidgetRef ref,
    FormulaWithMaterials data,
  ) async {
    if (data.items.isEmpty) return;
    final accordId = const Uuid().v4();
    final materialId = const Uuid().v4();
    final accordName = context.l10n.accordSuffix(data.formula.name);
    final totalPpt = data.totalPpt > 0 ? data.totalPpt : 1000.0;
    final weightedCost =
        data.items.fold<double>(
          0.0,
          (sum, e) => sum + (e.item.partsPerThousand * e.material.costPerGram),
        ) /
        totalPpt;

    await ref
        .read(materialsRepositoryProvider)
        .createOrUpdateMaterial(
          MaterialsCompanion.insert(
            id: materialId,
            name: accordName,
            pyramidNote: const drift.Value('heart'),
            categoriesJson: const drift.Value('["Mix"]'),
            costPerGram: drift.Value(weightedCost),
          ),
        );

    await ref
        .read(accordsProvider.notifier)
        .saveAccord(
          SavedAccord(
            id: accordId,
            name: accordName,
            linkedMaterialId: materialId,
            ingredients: data.items
                .map(
                  (e) => AccordIngredient(
                    materialId: e.material.id,
                    materialName: e.material.name,
                    ppt: e.item.partsPerThousand,
                    dilutionPercent: e.item.specifiedDilutionPercent,
                  ),
                )
                .toList(),
          ),
        );
    await LabHaptics.batchSuccess();
  }

  void _showAddIngredientSheet(BuildContext context, String formulaId) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => AddOrEditIngredientSheet(formulaId: formulaId),
    );
  }

  void _openEditIngredientSheet(
    BuildContext context,
    String formulaId,
    FormulaItemWithMaterial row,
  ) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) =>
          AddOrEditIngredientSheet(formulaId: formulaId, existing: row),
    );
  }

  void _showDuplicateModDialog(
    BuildContext context,
    WidgetRef ref,
    Formula formula,
  ) {
    final l10n = context.l10n;
    final nameController = TextEditingController(text: '${formula.name} Mod 2');
    final versionController = TextEditingController(text: 'Mod 2');

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.duplicateModTitle),
        content: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            children: [
              Text(l10n.duplicateModDesc, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: nameController,
                placeholder: l10n.formulaNamePlaceholder,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                controller: versionController,
                placeholder: l10n.versionModTagPlaceholder,
                style: const TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(l10n.duplicateBtn),
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isEmpty) return;
              Navigator.pop(ctx);

              final repo = ref.read(formulasRepositoryProvider);
              final newId = await repo.duplicateFormulaAsMod(
                sourceFormulaId: formula.id,
                newName: newName,
                newVersion: versionController.text.trim(),
              );
              await LabHaptics.batchSuccess();

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => FormulaDetailScreen(formulaId: newId),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFormula(
    BuildContext context,
    WidgetRef ref,
    Formula formula,
  ) {
    final l10n = context.l10n;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.deleteMaterialTitle(formula.name)),
        content: Text(l10n.deleteFormulaMsg(formula.name)),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: Text(l10n.delete),
            onPressed: () async {
              Navigator.pop(ctx);
              final repo = ref.read(formulasRepositoryProvider);
              await repo.deleteFormula(formula.id);
              await LabHaptics.batchSuccess();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showConcentrationDialSheet(
    BuildContext context,
    WidgetRef ref,
    Formula formula,
  ) {
    var currentPct = formula.targetConcentrationPercent;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: CupertinoPopupSurface(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryLabel.resolveFrom(ctx),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.concentrationTarget,
                          style: AppTypography.headline(ctx),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await ref
                                .read(formulasRepositoryProvider)
                                .updateFormula(
                                  FormulasCompanion(
                                    id: drift.Value(formula.id),
                                    targetConcentrationPercent: drift.Value(
                                      currentPct,
                                    ),
                                    updatedAt: drift.Value(DateTime.now()),
                                  ),
                                );
                          },
                          child: Text(context.l10n.done),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ConcentrationDial(
                      valuePercent: currentPct,
                      onChanged: (v) => setModalState(() => currentPct = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
