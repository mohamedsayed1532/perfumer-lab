import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_popover_menu.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';

class FormulaCompareScreen extends ConsumerStatefulWidget {
  final FormulaWithMaterials baseFormula;
  const FormulaCompareScreen({super.key, required this.baseFormula});

  @override
  ConsumerState<FormulaCompareScreen> createState() =>
      _FormulaCompareScreenState();
}

class _FormulaCompareScreenState extends ConsumerState<FormulaCompareScreen> {
  String? _selectedTargetId;

  Map<String, double> _pyramidPercent(FormulaWithMaterials f) {
    final total = f.totalPpt;
    if (total <= 0) return {'top': 0, 'heart': 0, 'base': 0};
    double top = 0, heart = 0, base = 0;
    for (final i in f.items) {
      switch (i.material.pyramidNote.toLowerCase()) {
        case 'top':
          top += i.item.partsPerThousand;
          break;
        case 'heart':
          heart += i.item.partsPerThousand;
          break;
        default:
          base += i.item.partsPerThousand;
      }
    }
    return {
      'top': (top / total) * 100,
      'heart': (heart / total) * 100,
      'base': (base / total) * 100,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allAsync = ref.watch(formulasWithItemsStreamProvider);
    final accent = AppColors.accent.resolveFrom(context);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.compareFormulas),
        ),
        child: SafeArea(
          child: allAsync.when(
            loading: () => const GlassListSkeletonPage(),
            error: (e, _) => Center(child: Text('$e')),
            data: (formulas) {
              final candidates = formulas
                  .where((f) => f.formula.id != widget.baseFormula.formula.id)
                  .toList();
              if (candidates.isEmpty) {
                return Center(
                  child: Text(
                    l10n.needTwoFormulasToCompare,
                    style: AppTypography.subheadline(context),
                  ),
                );
              }
              final target = candidates.firstWhere(
                (f) => f.formula.id == _selectedTargetId,
                orElse: () => candidates.first,
              );

              final pA = _pyramidPercent(widget.baseFormula);
              final pB = _pyramidPercent(target);

              final mapA = {
                for (final i in widget.baseFormula.items) i.material.id: i,
              };
              final mapB = {
                for (final i in target.items) i.material.id: i,
              };
              final allIds = {...mapA.keys, ...mapB.keys}.toList()
                ..sort((a, b) {
                  final nameA =
                      (mapA[a]?.material.name ?? mapB[a]!.material.name);
                  final nameB =
                      (mapA[b]?.material.name ?? mapB[b]!.material.name);
                  return nameA.compareTo(nameB);
                });

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.all(14),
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
                                    l10n.compareBaseBadge,
                                    style: AppTypography.caption1(context),
                                  ),
                                  Text(
                                    '${widget.baseFormula.formula.name} (${widget.baseFormula.formula.version})',
                                    style: AppTypography.headline(context),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(
                                CupertinoIcons.arrow_right_arrow_left,
                                size: 16,
                                color: accent,
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _pickTarget(context, candidates),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      l10n.compareWithDropdown,
                                      style: AppTypography.caption1(context)
                                          .copyWith(color: accent),
                                    ),
                                    Text(
                                      '${target.formula.name} (${target.formula.version})',
                                      textAlign: TextAlign.end,
                                      style: AppTypography.headline(context)
                                          .copyWith(color: accent),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _pyramidRow(
                            context, l10n.topLabel, pA['top']!, pB['top']!),
                        _pyramidRow(
                            context, l10n.heartLabel, pA['heart']!, pB['heart']!),
                        _pyramidRow(
                            context, l10n.baseLabel, pA['base']!, pB['base']!),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.ingredientPptDiffHeader,
                    style: AppTypography.caption1(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...allIds.map((id) {
                    final a = mapA[id];
                    final b = mapB[id];
                    final name = a?.material.name ?? b!.material.name;
                    final pptA = a?.item.partsPerThousand ?? 0.0;
                    final pptB = b?.item.partsPerThousand ?? 0.0;
                    final diff = pptB - pptA;
                    final diffColor = diff.abs() < 0.01
                        ? AppColors.secondaryLabel.resolveFrom(context)
                        : diff > 0
                            ? CupertinoColors.systemGreen
                            : CupertinoColors.systemRed;
                    final diffText = diff.abs() < 0.01
                        ? '0.0'
                        : '${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)}';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: LiquidGlass(
                        borderRadius: BorderRadius.circular(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                name,
                                style: AppTypography.subheadline(context)
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                pptA.toStringAsFixed(1),
                                textAlign: TextAlign.end,
                                style: AppTypography.monoData(context,
                                    fontSize: 12),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                pptB.toStringAsFixed(1),
                                textAlign: TextAlign.end,
                                style: AppTypography.monoData(context,
                                    fontSize: 12),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                diffText,
                                textAlign: TextAlign.end,
                                style: AppTypography.monoData(
                                  context,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: diffColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _pyramidRow(
    BuildContext context,
    String label,
    double a,
    double b,
  ) {
    final diff = b - a;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(label, style: AppTypography.caption1(context)),
          ),
          Expanded(
            child: Text(
              '${a.toStringAsFixed(1)}%  →  ${b.toStringAsFixed(1)}%',
              style: AppTypography.monoData(context, fontSize: 12),
            ),
          ),
          Text(
            '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)}%',
            style: AppTypography.monoData(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: diff.abs() < 0.1
                  ? AppColors.secondaryLabel.resolveFrom(context)
                  : diff > 0
                      ? CupertinoColors.systemGreen
                      : CupertinoColors.systemRed,
            ),
          ),
        ],
      ),
    );
  }

  void _pickTarget(
    BuildContext anchorContext,
    List<FormulaWithMaterials> candidates,
  ) {
    showGlassPopoverMenu(
      anchorContext: anchorContext,
      width: 240,
      actions: candidates
          .map(
            (f) => GlassPopoverAction(
              label: '${f.formula.name} (${f.formula.version})',
              icon: CupertinoIcons.doc_text,
              isSelected: f.formula.id == _selectedTargetId,
              onTap: () => setState(() => _selectedTargetId = f.formula.id),
            ),
          )
          .toList(),
    );
  }
}
