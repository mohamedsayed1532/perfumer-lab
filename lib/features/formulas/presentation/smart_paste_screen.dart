import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/formula_text_parser.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/core/utils/ocr_picker_helper.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import '../data/formulas_repository.dart';

class SmartPasteScreen extends ConsumerStatefulWidget {
  final String formulaId;
  const SmartPasteScreen({super.key, required this.formulaId});

  @override
  ConsumerState<SmartPasteScreen> createState() => _SmartPasteScreenState();
}

class _SmartPasteScreenState extends ConsumerState<SmartPasteScreen> {
  final _textController = TextEditingController();
  bool _importing = false;
  bool _scanning = false;

  Future<void> _scanFormulaPhoto() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    try {
      final text = await showOcrSourcePickerAndScan(context, ref);
      if (text == null || !mounted) return;
      final existing = _textController.text.trim();
      _textController.text = existing.isEmpty ? text : '$existing\n$text';
      setState(() {});
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final materialsAsync = ref.watch(materialsStreamProvider);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.smartFormulaPasteTitle),
        ),
        child: SafeArea(
          child: materialsAsync.when(
            loading: () => const GlassListSkeletonPage(),
            error: (e, _) => Center(child: Text('$e')),
            data: (catalog) {
              final parsed =
                  FormulaTextParser.parseLines(_textController.text, catalog);
              final matched =
                  parsed.where((e) => e.matchedMaterial != null).toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: LiquidGlass(
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.smartPasteInstructions,
                                  style: AppTypography.caption1(context),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CupertinoButton(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                color: AppColors.accent
                                    .resolveFrom(context)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                onPressed: _scanning ? null : _scanFormulaPhoto,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (_scanning)
                                      const CupertinoActivityIndicator(radius: 7)
                                    else
                                      Icon(
                                        CupertinoIcons.viewfinder,
                                        size: 15,
                                        color: AppColors.accent
                                            .resolveFrom(context),
                                      ),
                                    const SizedBox(width: 5),
                                    Text(
                                      l10n.scanFormulaPhotoBtn,
                                      style: AppTypography.caption1(context)
                                          .copyWith(
                                        color: AppColors.accent
                                            .resolveFrom(context),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          CupertinoTextField(
                            controller: _textController,
                            maxLines: 6,
                            placeholder:
                                'Bergamot Oil 120\nIso E Super 300\nAmbroxan 10% 45\nEthyl Vanillin 25',
                            padding: const EdgeInsets.all(10),
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: parsed.isEmpty
                        ? Center(
                            child: Text(
                              l10n.parsedMatchesEmpty,
                              style: AppTypography.subheadline(context),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: parsed.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final row = parsed[index];
                              final ok = row.matchedMaterial != null;
                              return LiquidGlass(
                                borderRadius: BorderRadius.circular(12),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                child: Row(
                                  children: [
                                    Icon(
                                      ok
                                          ? CupertinoIcons.checkmark_circle_fill
                                          : CupertinoIcons.question_circle,
                                      size: 18,
                                      color: ok
                                          ? CupertinoColors.systemGreen
                                          : CupertinoColors.systemOrange,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            row.matchedMaterial?.name ??
                                                l10n.unmatchedMaterialName(
                                                    row.rawName),
                                            style:
                                                AppTypography.headline(context),
                                          ),
                                          Text(
                                            l10n.smartPasteInputMeta(
                                              row.rawName,
                                              row.dilutionPercent
                                                  .toStringAsFixed(0),
                                            ),
                                            style:
                                                AppTypography.caption1(context),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${row.amount.toStringAsFixed(1)} ppt',
                                      style: AppTypography.monoData(context,
                                          fontSize: 12.5),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: CupertinoButton.filled(
                        borderRadius: BorderRadius.circular(14),
                        onPressed: matched.isEmpty || _importing
                            ? null
                            : () async {
                                setState(() => _importing = true);
                                await ref
                                    .read(formulasRepositoryProvider)
                                    .addFormulaItemsBatch(
                                      widget.formulaId,
                                      matched
                                          .map(
                                            (m) => (
                                              materialId: m.matchedMaterial!.id,
                                              ppt: m.amount,
                                              dilutionPercent:
                                                  m.dilutionPercent,
                                              notes: null,
                                            ),
                                          )
                                          .toList(),
                                    );
                                await LabHaptics.batchSuccess();
                                if (context.mounted) Navigator.pop(context);
                              },
                        child: Text(
                          l10n.addMatchedIngredientsBtn('${matched.length}'),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
