import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import '../data/aging_repository.dart';

class EditAgingBatchSheet extends ConsumerStatefulWidget {
  final AgingBatche batch;
  const EditAgingBatchSheet({super.key, required this.batch});

  @override
  ConsumerState<EditAgingBatchSheet> createState() =>
      _EditAgingBatchSheetState();
}

class _EditAgingBatchSheetState extends ConsumerState<EditAgingBatchSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetDaysController;
  late final TextEditingController _weightController;
  late final TextEditingController _concentrationController;
  late String _stage;

  @override
  void initState() {
    super.initState();
    final b = widget.batch;
    _nameController = TextEditingController(text: b.name);
    _targetDaysController =
        TextEditingController(text: b.targetAgingDays.toString());
    _weightController =
        TextEditingController(text: b.totalWeightGrams.toStringAsFixed(1));
    _concentrationController =
        TextEditingController(text: b.concentrationPercent.toStringAsFixed(0));
    _stage = b.stage.toLowerCase();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetDaysController.dispose();
    _weightController.dispose();
    _concentrationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final targetDays = int.tryParse(_targetDaysController.text.trim()) ?? 30;
    final weight =
        double.tryParse(_weightController.text.trim()) ?? widget.batch.totalWeightGrams;
    final conc = double.tryParse(_concentrationController.text.trim()) ??
        widget.batch.concentrationPercent;

    final repo = ref.read(agingRepositoryProvider);
    await repo.updateAgingBatch(
      widget.batch.toCompanion(true).copyWith(
            name: drift.Value(name),
            stage: drift.Value(_stage),
            targetAgingDays: drift.Value(targetDays),
            totalWeightGrams: drift.Value(weight),
            concentrationPercent: drift.Value(conc),
          ),
    );

    await LabHaptics.stepCompleted();
    if (mounted) Navigator.pop(context);
  }

  void _confirmComplete() {
    final l10n = context.l10n;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.markBatchCompletedTitle),
        content: Text(l10n.markBatchCompletedMsg),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: Text(l10n.completeBatchBtn),
            onPressed: () async {
              Navigator.pop(ctx);
              final repo = ref.read(agingRepositoryProvider);
              await repo.completeAgingBatch(widget.batch.id);
              await LabHaptics.batchSuccess();
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    final l10n = context.l10n;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.deleteReadyOilTitle(widget.batch.name)),
        content: Text(l10n.deleteAgingBatchMsg),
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
              final repo = ref.read(agingRepositoryProvider);
              await repo.deleteAgingBatch(widget.batch.id);
              await LabHaptics.batchSuccess();
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CupertinoPageScaffold(
      backgroundColor: AppColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(l10n.editAgingBatch, style: AppTypography.headline(context)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(
            l10n.done,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            _buildSectionHeader(l10n.batchDetailsSection),
            _buildGroupedCard([
              _buildRow(l10n.batchNameReqLabel, _nameController,
                  placeholder: 'e.g. Alexandria 2 20% EdP'),
              _buildDivider(),
              _buildRow(l10n.batchCodeLabel, TextEditingController(text: widget.batch.batchNumber),
                  placeholder: '', enabled: false),
            ]),
            const SizedBox(height: 24),
            _buildSectionHeader(l10n.agingStageSection),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<String>(
                  groupValue: _stage,
                  thumbColor: AppColors.accent.resolveFrom(context),
                  backgroundColor: AppColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
                  children: {
                    'maturation': _buildSegmentLabel(
                        l10n.maturationOilStage, _stage == 'maturation'),
                    'maceration': _buildSegmentLabel(
                        l10n.macerationPerfumeStage, _stage == 'maceration'),
                  },
                  onValueChanged: (val) {
                    if (val != null) setState(() => _stage = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildSectionHeader(l10n.parametersSection),
            _buildGroupedCard([
              _buildRow(
                l10n.targetDaysLabel,
                _targetDaysController,
                placeholder: '30',
                keyboardType: TextInputType.number,
              ),
              _buildDivider(),
              _buildRow(
                l10n.totalBatchGramsLabel,
                _weightController,
                placeholder: '100.0',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
              _buildDivider(),
              _buildRow(
                l10n.concentrationPercentLabel,
                _concentrationController,
                placeholder: '20',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
            ]),
            const SizedBox(height: 32),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 14),
              color: CupertinoColors.systemGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              onPressed: _confirmComplete,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(CupertinoIcons.checkmark_seal_fill,
                      size: 18, color: CupertinoColors.systemGreen),
                  SizedBox(width: 8),
                  Text(
                    'Mark Batch as Completed',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.systemGreen,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: _confirmDelete,
              child: const Text(
                'Delete Aging Batch',
                style: TextStyle(
                  fontSize: 15,
                  color: CupertinoColors.systemRed,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentLabel(String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? AppColors.onAccent(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySystemGroupedBackground.resolveFrom(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildRow(
    String label,
    TextEditingController controller, {
    String? placeholder,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: enabled
                    ? AppColors.label.resolveFrom(context)
                    : AppColors.tertiaryLabel.resolveFrom(context),
              ),
            ),
          ),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: placeholder,
              enabled: enabled,
              placeholderStyle: TextStyle(
                color: AppColors.tertiaryLabel.resolveFrom(context),
                fontSize: 15,
              ),
              style: TextStyle(
                color: enabled
                    ? AppColors.label.resolveFrom(context)
                    : AppColors.secondaryLabel.resolveFrom(context),
                fontSize: 15,
              ),
              decoration: null,
              keyboardType: keyboardType,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      margin: const EdgeInsets.only(left: 16),
      height: 0.5,
      color: AppColors.separator.resolveFrom(context),
    );
  }
}
