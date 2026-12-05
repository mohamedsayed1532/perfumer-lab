import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/services/accords_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import '../data/formulas_repository.dart';

class AccordsLibraryScreen extends ConsumerWidget {
  final String? targetFormulaId;
  const AccordsLibraryScreen({super.key, this.targetFormulaId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accords = ref.watch(accordsProvider);
    final accent = AppColors.accent.resolveFrom(context);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: const Text('Saved Accords'),
        ),
        child: SafeArea(
          child: accords.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No saved accords yet.\nOpen any formula -> "..." -> "Save as Accord".',
                      textAlign: TextAlign.center,
                      style: AppTypography.subheadline(context),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  itemCount: accords.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final accord = accords[index];
                    return LiquidGlass(
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  accord.name,
                                  style: AppTypography.headline(context),
                                ),
                              ),
                              Text(
                                '${accord.ingredients.length} mats · ${accord.totalPpt.toStringAsFixed(0)} ppt',
                                style: AppTypography.caption1(context)
                                    .copyWith(color: accent),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            accord.ingredients
                                .take(5)
                                .map((e) =>
                                    '${e.materialName} (${e.ppt.toStringAsFixed(0)})')
                                .join(' · '),
                            style: AppTypography.caption1(context),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (targetFormulaId != null) ...[
                                if (accord.linkedMaterialId != null)
                                  CupertinoButton(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 6),
                                    onPressed: () => _insertAsSingle(
                                      context,
                                      ref,
                                      accord,
                                      targetFormulaId!,
                                    ),
                                    child: const Text('Insert Accord'),
                                  ),
                                CupertinoButton.filled(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  onPressed: () => _insertExploded(
                                    context,
                                    ref,
                                    accord,
                                    targetFormulaId!,
                                  ),
                                  child: const Text('Insert & Explode'),
                                ),
                              ] else
                                CupertinoButton(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  onPressed: () => ref
                                      .read(accordsProvider.notifier)
                                      .deleteAccord(accord.id),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(
                                        color: CupertinoColors.systemRed),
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
      ),
    );
  }

  Future<void> _insertAsSingle(
    BuildContext context,
    WidgetRef ref,
    SavedAccord accord,
    String formulaId,
  ) async {
    final ppt = await _askTargetPpt(context, accord.totalPpt);
    if (ppt == null || !context.mounted) return;
    await ref.read(formulasRepositoryProvider).addFormulaItemsBatch(
      formulaId,
      [
        (
          materialId: accord.linkedMaterialId!,
          ppt: ppt,
          dilutionPercent: 100.0,
          notes: 'Accord:${accord.id}',
        ),
      ],
    );
    await LabHaptics.selection();
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _insertExploded(
    BuildContext context,
    WidgetRef ref,
    SavedAccord accord,
    String formulaId,
  ) async {
    final targetPpt = await _askTargetPpt(context, accord.totalPpt);
    if (targetPpt == null || accord.totalPpt <= 0 || !context.mounted) return;
    final factor = targetPpt / accord.totalPpt;
    await ref.read(formulasRepositoryProvider).addFormulaItemsBatch(
          formulaId,
          accord.ingredients
              .map(
                (i) => (
                  materialId: i.materialId,
                  ppt: double.parse((i.ppt * factor).toStringAsFixed(2)),
                  dilutionPercent: i.dilutionPercent,
                  notes: 'From ${accord.name}',
                ),
              )
              .toList(),
        );
    await LabHaptics.selection();
    if (context.mounted) Navigator.pop(context);
  }

  Future<double?> _askTargetPpt(BuildContext context, double initial) async {
    final ctrl = TextEditingController(text: initial.toStringAsFixed(0));
    return showCupertinoDialog<double>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Target PPT in Formula'),
        content: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: CupertinoTextField(
            controller: ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            suffix: const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Text('ppt'),
            ),
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Insert'),
            onPressed: () {
              final val = double.tryParse(ctrl.text);
              Navigator.pop(ctx, (val != null && val > 0) ? val : null);
            },
          ),
        ],
      ),
    );
  }
}
