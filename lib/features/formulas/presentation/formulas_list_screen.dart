import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/ifra_safety_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/lab_motion.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/features/materials/presentation/low_stock_shortage_screen.dart';

import '../data/formulas_repository.dart';
import 'bench_compounding_screen.dart';
import 'create_formula_sheet.dart';
import 'formula_detail_screen.dart';

IfraFormulaEvaluation _evaluateFormulaIfra(
  IfraSafetyService service,
  FormulaWithMaterials data,
  IfraCatalogData? catalog,
) {
  final inputs = data.items.map((i) {
    final std = catalog?.findStandardForMaterial(
      casNumber: i.material.casNumber,
      name: i.material.name,
    );
    final officialLimit = std?.numericLimitFor('Cat 4');
    final isProhibited = std?.type == 'PROHIBITION';
    return FormulaItemSafetyInput(
      id: i.item.id,
      name: i.material.name,
      partsPerThousand: i.item.partsPerThousand,
      specifiedDilutionPercent: i.item.specifiedDilutionPercent,
      idealMaxPercent: officialLimit ?? i.material.idealMaxPercent,
      isProhibited: isProhibited,
    );
  }).toList();
  return service.evaluateFormulaSafety(
    targetConcentrationPercent: data.formula.targetConcentrationPercent,
    items: inputs,
  );
}

/// Caches per-formula IFRA compliance across formula list and catalog updates
/// so filter taps and scroll rebuilds do O(1) map lookups.
final formulasIfraComplianceProvider =
    Provider<({int compliantCount, Map<String, bool> byFormulaId})>((ref) {
      final allFormulas = ref.watch(
        formulasWithItemsStreamProvider.select((v) => v.value),
      );
      final catalog = ref.watch(ifraCatalogProvider.select((v) => v.value));
      if (allFormulas == null || allFormulas.isEmpty) {
        return const (compliantCount: 0, byFormulaId: <String, bool>{});
      }

      const ifraService = IfraSafetyService();
      var compliantCount = 0;
      final byFormulaId = <String, bool>{};
      for (final f in allFormulas) {
        final isCompliant = _evaluateFormulaIfra(
          ifraService,
          f,
          catalog,
        ).isCompliant;
        byFormulaId[f.formula.id] = isCompliant;
        if (isCompliant) compliantCount++;
      }
      return (
        compliantCount: compliantCount,
        byFormulaId: Map<String, bool>.unmodifiable(byFormulaId),
      );
    });

class FormulasListScreen extends ConsumerStatefulWidget {
  const FormulasListScreen({super.key});

  @override
  ConsumerState<FormulasListScreen> createState() => _FormulasListScreenState();
}

class _FormulasListScreenState extends ConsumerState<FormulasListScreen> {
  String _filter = 'all';
  String _searchQuery = '';
  bool _onlyIfraAlerts = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formulasAsync = ref.watch(formulasWithItemsStreamProvider);
    final compliance = ref.watch(formulasIfraComplianceProvider);
    final materials = ref.watch(materialsStreamProvider).value ?? const [];
    final lowStockCount = materials.where((m) => m.stockGrams <= 0.5).length;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              largeTitle: Text(l10n.formulasLabTitle),
            ),
            formulasAsync.when(
              data: (allFormulas) {
                if (allFormulas.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              CupertinoIcons.lab_flask,
                              size: 48,
                              color: AppColors.tertiaryLabel.resolveFrom(
                                context,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noFormulasTitle,
                              style: AppTypography.headline(context),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.noFormulasSubtitle,
                              textAlign: TextAlign.center,
                              style: AppTypography.subheadline(context),
                            ),
                            const SizedBox(height: 20),
                            CupertinoButton.filled(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              onPressed: () => _openCreateFormula(context),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    CupertinoIcons.add,
                                    size: 18,
                                    color: AppColors.onAccent(context),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n.createFormula,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.onAccent(context),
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
                }

                final query = _searchQuery.trim().toLowerCase();
                final filtered = allFormulas.where((data) {
                  if (query.isNotEmpty) {
                    final nameMatch = data.formula.name.toLowerCase().contains(
                      query,
                    );
                    final versionMatch = data.formula.version
                        .toLowerCase()
                        .contains(query);
                    final matMatch = data.items.any(
                      (i) => i.material.name.toLowerCase().contains(query),
                    );
                    if (!nameMatch && !versionMatch && !matMatch) return false;
                  }
                  if (_onlyIfraAlerts &&
                      (compliance.byFormulaId[data.formula.id] ?? true)) {
                    return false;
                  }
                  final conc = data.formula.targetConcentrationPercent;
                  switch (_filter) {
                    case 'conc':
                      return conc >= 99.5;
                    case 'edp':
                      return conc >= 16.0 && conc < 99.5;
                    case 'edt':
                      return conc < 16.0;
                    case 'all':
                    default:
                      return true;
                  }
                }).toList();

                final diluted = allFormulas
                    .where((f) => f.formula.targetConcentrationPercent < 99.5)
                    .toList();
                final concSample = diluted.isNotEmpty ? diluted : allFormulas;
                final avgConc = concSample.isEmpty
                    ? 0
                    : (concSample
                                  .map(
                                    (f) => f.formula.targetConcentrationPercent,
                                  )
                                  .reduce((a, b) => a + b) /
                              concSample.length)
                          .round();

                return SliverMainAxisGroup(
                  slivers: [
                    // Spotlight Search Pill
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                        child: LiquidGlassSearchField(
                          placeholder: '${l10n.formulasLabTitle}...',
                          onChanged: (val) =>
                              setState(() => _searchQuery = val),
                        ),
                      ),
                    ),

                    // Interactive 3-Tile Studio Telemetry Strip
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: GlassPressScale(
                                child: Semantics(
                                  key: const ValueKey('kpi_ifra_filter'),
                                  container: true,
                                  excludeSemantics: true,
                                  button: true,
                                  selected: _onlyIfraAlerts,
                                  label:
                                      '${l10n.ifra51st} ${compliance.compliantCount}/${allFormulas.length}',
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      LabHaptics.selection();
                                      setState(
                                        () =>
                                            _onlyIfraAlerts = !_onlyIfraAlerts,
                                      );
                                    },
                                    child: LiquidGlass(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 10,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      backgroundColor: _onlyIfraAlerts
                                          ? AppColors.accent
                                                .resolveFrom(context)
                                                .withValues(alpha: 0.18)
                                          : (compliance.compliantCount ==
                                                    allFormulas.length
                                                ? AppColors.naturalGreen
                                                      .resolveFrom(context)
                                                      .withValues(alpha: 0.14)
                                                : null),
                                      borderColor: _onlyIfraAlerts
                                          ? AppColors.accent.resolveFrom(
                                              context,
                                            )
                                          : null,
                                      child: _buildTelemetryTile(
                                        context,
                                        label: l10n.ifra51st,
                                        value:
                                            '${compliance.compliantCount}/${allFormulas.length}',
                                        sub: _onlyIfraAlerts
                                            ? l10n.ifraAlert
                                            : l10n.compliantSub,
                                        valueColor: _onlyIfraAlerts
                                            ? AppColors.accentInk.resolveFrom(
                                                context,
                                              )
                                            : (compliance.compliantCount ==
                                                      allFormulas.length
                                                  ? AppColors.naturalGreen
                                                        .resolveFrom(context)
                                                  : AppColors.accentInk
                                                        .resolveFrom(context)),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GlassPressScale(
                                child: Semantics(
                                  container: true,
                                  excludeSemantics: true,
                                  button: true,
                                  label: '${l10n.lowStock} $lowStockCount',
                                  child: GestureDetector(
                                    key: const ValueKey('kpi_stock_health'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      LabHaptics.selection();
                                      Navigator.push(
                                        context,
                                        CupertinoPageRoute(
                                          builder: (_) =>
                                              const LowStockShortageScreen(),
                                        ),
                                      );
                                    },
                                    child: LiquidGlass(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 10,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      child: _buildTelemetryTile(
                                        context,
                                        label: l10n.lowStock,
                                        value: '$lowStockCount',
                                        sub: lowStockCount == 0
                                            ? l10n.inStock
                                            : '${materials.length} ${l10n.vessels}',
                                        valueColor: lowStockCount > 0
                                            ? AppColors.accent.resolveFrom(
                                                context,
                                              )
                                            : AppColors.naturalGreen
                                                  .resolveFrom(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GlassPressScale(
                                child: Semantics(
                                  container: true,
                                  excludeSemantics: true,
                                  button: true,
                                  label:
                                      '${l10n.tabFormulas} ${allFormulas.length}',
                                  child: GestureDetector(
                                    key: const ValueKey('kpi_catalog_reset'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      LabHaptics.selection();
                                      setState(() {
                                        _filter = 'all';
                                        _onlyIfraAlerts = false;
                                      });
                                    },
                                    child: LiquidGlass(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 10,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      child: _buildTelemetryTile(
                                        context,
                                        label: l10n.tabFormulas,
                                        value: '${allFormulas.length}',
                                        sub: '$avgConc% ${l10n.edp}',
                                        valueColor: AppColors.goldAccent
                                            .resolveFrom(context),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Filter Segment Bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: LiquidGlassSegmentedControl<String>(
                          groupValue: _filter,
                          children: {
                            'all': _buildFilterTab(
                              context,
                              l10n.allCount(allFormulas.length),
                              _filter == 'all',
                            ),
                            'conc': _buildFilterTab(
                              context,
                              l10n.concentrate,
                              _filter == 'conc',
                            ),
                            'edp': _buildFilterTab(
                              context,
                              l10n.edp,
                              _filter == 'edp',
                            ),
                            'edt': _buildFilterTab(
                              context,
                              l10n.edt,
                              _filter == 'edt',
                            ),
                          },
                          onValueChanged: (v) {
                            if (v != null) {
                              LabHaptics.selection();
                              setState(() => _filter = v);
                            }
                          },
                        ),
                      ),
                    ),

                    // Animated Formula Cards
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: AnimatedSize(
                          duration: LabMotion.duration(
                            context,
                            LabMotion.state,
                          ),
                          curve: LabMotion.curve,
                          alignment: Alignment.topCenter,
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey(
                              '$_filter|$_onlyIfraAlerts|${query.isNotEmpty}|${filtered.length}',
                            ),
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: LabMotion.duration(
                              context,
                              LabMotion.state,
                            ),
                            curve: LabMotion.curve,
                            builder: (context, t, child) {
                              if (t >= 0.999) return child!;
                              return Opacity(
                                opacity: 0.35 + 0.65 * t,
                                child: Transform.translate(
                                  offset: Offset(0, 6 * (1.0 - t)),
                                  child: child,
                                ),
                              );
                            },
                            child: filtered.isEmpty
                                ? LiquidGlass(
                                    isContentLayer: true,
                                    padding: const EdgeInsets.all(20),
                                    borderRadius: BorderRadius.circular(18),
                                    child: Column(
                                      children: [
                                        Text(
                                          l10n.tryAdjustingSearch,
                                          textAlign: TextAlign.center,
                                          style: AppTypography.headline(
                                            context,
                                          ),
                                        ),
                                        if (_onlyIfraAlerts ||
                                            _filter != 'all') ...[
                                          const SizedBox(height: 12),
                                          LiquidGlassButton(
                                            style: LiquidGlassButtonStyle
                                                .secondary,
                                            minHeight: 44,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 8,
                                            ),
                                            onPressed: () {
                                              LabHaptics.selection();
                                              setState(() {
                                                _filter = 'all';
                                                _onlyIfraAlerts = false;
                                              });
                                            },
                                            child: Text(
                                              l10n.all,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.accentInk
                                                    .resolveFrom(context),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  )
                                : Column(
                                    children: [
                                      for (final data in filtered)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: _buildFormulaCard(
                                            context,
                                            data: data,
                                            isCompliant:
                                                compliance.byFormulaId[data
                                                    .formula
                                                    .id] ??
                                                true,
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const FormulasSkeletonSliver(),
              error: (err, _) => SliverFillRemaining(
                child: Center(child: Text('Error: $err')),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryTile(
    BuildContext context, {
    required String label,
    required String value,
    required String sub,
    required Color valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.tertiaryLabel.resolveFrom(context),
          ),
        ),
        const SizedBox(height: 2),
        TweenAnimationBuilder<double>(
          key: ValueKey(value),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: LabMotion.duration(context, LabMotion.state),
          curve: LabMotion.curve,
          builder: (context, t, child) => t >= 0.999
              ? child!
              : Opacity(opacity: 0.4 + 0.6 * t, child: child),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.precisionNumber(
              context,
              fontSize: 18.5,
            ).copyWith(color: valueColor),
          ),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            color: AppColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTab(BuildContext context, String label, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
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

  Widget _buildFormulaCard(
    BuildContext context, {
    required FormulaWithMaterials data,
    required bool isCompliant,
  }) {
    final formula = data.formula;
    final items = data.items;
    final totalPpt = data.totalPpt;

    double topPpt = 0;
    double heartPpt = 0;
    double basePpt = 0;
    for (final row in items) {
      final n = row.material.pyramidNote.toLowerCase().trim();
      if (n == 'top') {
        topPpt += row.item.partsPerThousand;
      } else if (n == 'heart' || n == 'middle') {
        heartPpt += row.item.partsPerThousand;
      } else {
        basePpt += row.item.partsPerThousand;
      }
    }
    final tPct = totalPpt > 0 ? (topPpt / totalPpt * 100).round() : 0;
    final hPct = totalPpt > 0 ? (heartPpt / totalPpt * 100).round() : 0;
    final bPct = totalPpt > 0 ? (basePpt / totalPpt * 100).round() : 0;

    final statusColor = isCompliant
        ? AppColors.naturalGreen.resolveFrom(context)
        : CupertinoColors.systemRed;

    final l10n = context.l10n;
    final conc = formula.targetConcentrationPercent;
    final concText = conc >= 99.5
        ? 'Conc • 100%'
        : conc < 16
        ? '${l10n.edt} • ${conc.toStringAsFixed(0)}%'
        : conc < 25
        ? '${l10n.edp} • ${conc.toStringAsFixed(0)}%'
        : 'Extrait • ${conc.toStringAsFixed(0)}%';
    final hasLowStock = items.any((r) => r.material.stockGrams <= 0.5);

    return GlassPressScale(
      child: GestureDetector(
        onTap: () {
          LabHaptics.selection();
          _openDetail(context, formula.id);
        },
        child: LiquidGlass(
          isContentLayer: true,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Title + Version + IFRA badge + Low-Stock indicator + Compound pill
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            formula.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection:
                                RegExp(r'[\u0600-\u06FF]')
                                    .hasMatch(formula.name)
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            style: AppTypography.atelierCardTitle(
                              context,
                              fontSize: 17.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.recessedWell.resolveFrom(context),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColors.cardBorder.resolveFrom(context),
                              width: 0.5,
                            ),
                          ),
                          child: Text(
                            formula.version.startsWith('v')
                                ? formula.version
                                : 'v${formula.version}',
                            style: AppTypography.monoData(
                              context,
                              fontSize: 10,
                              color: AppColors.accentInk.resolveFrom(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          isCompliant
                              ? CupertinoIcons.checkmark_shield_fill
                              : CupertinoIcons.exclamationmark_triangle_fill,
                          size: 13,
                          color: statusColor,
                        ),
                        if (hasLowStock) ...[
                          const SizedBox(width: 5),
                          Semantics(
                            key: ValueKey('formula_low_stock_${formula.id}'),
                            label: l10n.lowStock,
                            child: Icon(
                              CupertinoIcons.exclamationmark_circle_fill,
                              size: 13,
                              color: AppColors.accent.resolveFrom(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    LiquidGlassButton(
                      style: LiquidGlassButtonStyle.secondary,
                      minHeight: 44,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      onPressed: () {
                        LabHaptics.selection();
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => BenchCompoundingScreen(
                              formulaWithMaterials: data,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        l10n.compound,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentInk.resolveFrom(context),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 5),

              // Row 2: Concentration & Pyramid Breakdown + Total PPT
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$concText • ${l10n.materialsCount(items.length)} • ${tPct}T/${hPct}H/${bPct}B',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${totalPpt.toStringAsFixed(1)} ppt',
                    style: AppTypography.monoData(
                      context,
                      fontSize: 11.5,
                      color: AppColors.label.resolveFrom(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Hairline Volatility Profile Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 2.5,
                  child: totalPpt <= 0
                      ? Container(
                          color: AppColors.recessedWell.resolveFrom(context),
                        )
                      : Row(
                          children: [
                            if (tPct > 0)
                              Expanded(
                                flex: tPct,
                                child: Container(
                                  color: AppColors.accent.resolveFrom(context),
                                ),
                              ),
                            if (hPct > 0)
                              Expanded(
                                flex: hPct,
                                child: Container(
                                  color: AppColors.secondaryLabel.resolveFrom(
                                    context,
                                  ),
                                ),
                              ),
                            if (bPct > 0)
                              Expanded(
                                flex: bPct,
                                child: Container(
                                  color: AppColors.naturalGreen.resolveFrom(
                                    context,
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
      ),
    );
  }

  void _openDetail(BuildContext context, String formulaId) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => FormulaDetailScreen(formulaId: formulaId),
      ),
    );
  }

  void _openCreateFormula(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (ctx) => const CreateFormulaSheet()),
    );
  }
}
