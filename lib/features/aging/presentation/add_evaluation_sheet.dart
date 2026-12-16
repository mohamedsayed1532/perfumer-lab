import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/lab_photo_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import '../data/aging_repository.dart';

class AddEvaluationSheet extends ConsumerStatefulWidget {
  final AgingBatche batch;
  const AddEvaluationSheet({super.key, required this.batch});

  @override
  ConsumerState<AddEvaluationSheet> createState() => _AddEvaluationSheetState();
}

class _AddEvaluationSheetState extends ConsumerState<AddEvaluationSheet> {
  String _clarity = 'crystal_clear';
  late TextEditingController _colorController;
  late TextEditingController _notesController;
  int _alcoholSoftness = 3; // 1-5 scale
  int _harmonyScore = 3; // 1-5 scale
  bool _isChillFiltered = false;
  File? _attachedPhoto;

  @override
  void initState() {
    super.initState();
    _colorController = TextEditingController(text: 'Pale Straw Yellow');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _colorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(agingRepositoryProvider);
    final daysElapsed =
        DateTime.now().difference(widget.batch.startDate).inDays;

    await repo.logEvaluation(
      AgingEvaluationsCompanion.insert(
        id: const Uuid().v4(),
        batchId: widget.batch.id,
        evaluationDate: DateTime.now(),
        dayNumber: daysElapsed >= 0 ? daysElapsed : 0,
        clarity: _clarity,
        colorDescription: _colorController.text.trim().isEmpty
            ? 'Clear'
            : _colorController.text.trim(),
        alcoholSoftness: _alcoholSoftness,
        harmonyScore: _harmonyScore,
        perfumerNotes: drift.Value(_notesController.text.trim()),
        isChillFiltered: drift.Value(_isChillFiltered),
      ),
    );

    await LabHaptics.stepCompleted();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(
              l10n.evaluationDayTitle(
                  DateTime.now().difference(widget.batch.startDate).inDays),
              style: AppTypography.headline(context)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(l10n.save, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.visualClarity,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            LiquidGlassSegmentedControl<String>(
              groupValue: _clarity,
              children: {
                'crystal_clear': _buildClarityLabel(
                    l10n.crystalClear, _clarity == 'crystal_clear'),
                'slightly_hazy': _buildClarityLabel(
                    l10n.slightHaze, _clarity == 'slightly_hazy'),
                'sediment':
                    _buildClarityLabel(l10n.sediment, _clarity == 'sediment'),
              },
              onValueChanged: (val) {
                if (val != null) setState(() => _clarity = val);
              },
            ),
            const SizedBox(height: 20),
            Text(
              l10n.solutionColor,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _colorController,
              placeholder: l10n.colorPlaceholderHint,
              padding: const EdgeInsets.all(12),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.sensoryMaturityScores,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            LiquidGlass(
              padding: const EdgeInsets.all(14),
              borderRadius: BorderRadius.circular(14),
              child: Column(
                children: [
                  _buildRatingRow(
                    l10n.alcoholSoftness,
                    _alcoholSoftness,
                    (val) => setState(() => _alcoholSoftness = val),
                  ),
                  Container(
                    height: 0.5,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    color: AppColors.separator.resolveFrom(context),
                  ),
                  _buildRatingRow(
                    l10n.blendBalanceHarmony,
                    _harmonyScore,
                    (val) => setState(() => _harmonyScore = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.chillFilteredQuestion,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.label.resolveFrom(context),
                  ),
                ),
                CupertinoSwitch(
                  value: _isChillFiltered,
                  onChanged: (val) => setState(() => _isChillFiltered = val),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.perfumerSensoryLog,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              controller: _notesController,
              maxLines: 4,
              placeholder: l10n.sensoryLogPlaceholder,
              padding: const EdgeInsets.all(12),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                CupertinoButton(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  color: AppColors.secondarySystemBackground.resolveFrom(context),
                  borderRadius: BorderRadius.circular(10),
                  onPressed: () async {
                    final file = await LabPhotoService.instance.pickAndSavePhoto(
                      source: ImageSource.gallery,
                      folder: 'aging_blotters',
                      prefix: widget.batch.id,
                    );
                    if (file == null || !mounted) return;
                    setState(() => _attachedPhoto = file);
                    if (!_notesController.text.contains(file.path)) {
                      _notesController.text =
                          '${_notesController.text.trim()}\n[Photo: ${file.path}]'
                              .trim();
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CupertinoIcons.photo_camera,
                        size: 16,
                        color: AppColors.accent.resolveFrom(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.attachBlotterPhotoBtn,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.label.resolveFrom(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_attachedPhoto != null) ...[
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _attachedPhoto!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildClarityLabel(String text, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? LiquidGlassSegmentedControl.selectedTextColor(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildRatingRow(
      String title, int currentVal, ValueChanged<int> onSelect) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.label.resolveFrom(context),
            ),
          ),
        ),
        Row(
          children: List.generate(5, (index) {
            final active = index < currentVal;
            return GestureDetector(
              onTap: () => onSelect(index + 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  active ? CupertinoIcons.circle_fill : CupertinoIcons.circle,
                  size: 20,
                  color: active
                      ? AppColors.accent.resolveFrom(context)
                      : AppColors.tertiaryLabel.resolveFrom(context),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
