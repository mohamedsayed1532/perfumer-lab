import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/lab_ocr_service.dart';
import 'package:perfumery_lab/core/services/materials_catalog_service.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_popover_menu.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/core/utils/ocr_picker_helper.dart';

import '../data/materials_repository.dart';
import 'widgets/ghs_picker.dart';
import 'widgets/odor_profile_picker_sheet.dart';
import 'widgets/pyramid_note_selector.dart';

class CreateMaterialSheet extends ConsumerStatefulWidget {
  final Material? existing;
  const CreateMaterialSheet({super.key, this.existing});

  @override
  ConsumerState<CreateMaterialSheet> createState() =>
      _CreateMaterialSheetState();
}

class _CreateMaterialSheetState extends ConsumerState<CreateMaterialSheet> {
  bool _isDirty = false;
  bool _userEditedIdealMax = false;
  bool _userEditedSafety = false;
  bool _userEditedIdentity = false;
  bool _scanningLabel = false;

  Future<void> _scanMaterialLabel() async {
    if (_scanningLabel) return;
    setState(() => _scanningLabel = true);
    try {
      final text = await showOcrSourcePickerAndScan(context, ref);
      if (text == null || !mounted) return;
      final parsed = MaterialLabelParser.parse(text);
      _markDirty();
      if (parsed.name != null) _nameController.text = parsed.name!;
      if (parsed.dilutionPercent != null) {
        final d = parsed.dilutionPercent!;
        _dilutionController.text = d == d.roundToDouble()
            ? d.toInt().toString()
            : d.toString();
      }
      if (parsed.casNumber != null) {
        _casController.text = parsed.casNumber!;
        _onCasChanged();
      }
      setState(() {});
    } finally {
      if (mounted) setState(() => _scanningLabel = false);
    }
  }

  bool _suppressFieldCallbacks = false;
  String? _lastAutoAppliedCas;
  String? _autoFilledName;
  String? _autoFilledBotanical;
  String? _autoFilledIupac;

  late TextEditingController _nameController;
  late TextEditingController _casController;
  late TextEditingController _botanicalController;
  late TextEditingController _iupacController;
  late TextEditingController _dilutionController;
  late TextEditingController _densityController;
  late TextEditingController _odorLifeController;
  late TextEditingController _idealMaxController;
  late TextEditingController _stockGramsController;
  late TextEditingController _costPerGramController;
  late TextEditingController _tgscUrlController;
  late TextEditingController _descriptionController;

  String _pyramidNote = 'heart';
  String _defaultSolvent = 'Neat (100%)';
  int _intensity = 3;
  List<String> _categories = ['Synthetic'];
  List<String> _ghsPictograms = [];
  List<MaterialOdorSelection> _odorSelections = [];

  static const List<String> solventOptions = [
    'Neat (100%)',
    'DPG (Dipropylene Glycol)',
    'TEC (Triethyl Citrate)',
    'IPM (Isopropyl Myristate)',
    'Ethanol 96°',
    'Fractionated Coconut Oil',
  ];

  static const List<String> categoryOptions = [
    'Natural',
    'Synthetic',
    'Essential Oil',
    'Absolute',
    'Isolate',
    'Mix',
    'Solvent',
  ];

  @override
  void initState() {
    super.initState();
    final mat = widget.existing;
    _nameController = TextEditingController(text: mat?.name ?? '');
    _casController = TextEditingController(text: mat?.casNumber ?? '');
    _botanicalController = TextEditingController(
      text: mat?.botanicalName ?? '',
    );
    _iupacController = TextEditingController(text: mat?.iupacName ?? '');
    _dilutionController = TextEditingController(
      text: mat != null ? '${mat.dilutionPercent}' : '100',
    );
    _densityController = TextEditingController(
      text: mat?.density != null ? '${mat!.density}' : '',
    );
    _odorLifeController = TextEditingController(text: mat?.odorLife ?? '');
    _idealMaxController = TextEditingController(
      text: mat?.idealMaxPercent != null ? '${mat!.idealMaxPercent}' : '',
    );
    _stockGramsController = TextEditingController(
      text: mat != null ? '${mat.stockGrams}' : '0.0',
    );
    _costPerGramController = TextEditingController(
      text: mat != null ? '${mat.costPerGram}' : '0.0',
    );
    _tgscUrlController = TextEditingController(text: mat?.tgscUrl ?? '');
    _descriptionController = TextEditingController(
      text: mat?.description ?? '',
    );

    if (mat != null) {
      _pyramidNote = mat.pyramidNote;
      _defaultSolvent = mat.defaultSolvent ?? 'Neat (100%)';
      _intensity = mat.intensity;
      try {
        _categories = List<String>.from(jsonDecode(mat.categoriesJson));
        _ghsPictograms = List<String>.from(
          jsonDecode(mat.hazardPictogramsJson),
        );
        _odorSelections = MaterialOdorSelection.decodeList(
          mat.odorProfilesJson,
        );
      } catch (_) {}
      _userEditedIdentity = true;
      _userEditedIdealMax = mat.idealMaxPercent != null;
      _userEditedSafety = _ghsPictograms.isNotEmpty;
    }

    _casController.addListener(_onCasChanged);
    _nameController.addListener(_onNameChanged);
    _idealMaxController.addListener(_onIdealMaxChanged);
  }

  void _onCasChanged() {
    if (_suppressFieldCallbacks) return;
    final clean = MaterialsCatalogData.cleanCas(_casController.text);
    final matCatalog = ref.read(materialsCatalogProvider).value;
    final ifraCatalog = ref.read(ifraCatalogProvider).value;
    final catMatch = matCatalog?.findByCas(clean);
    final ifraMatch = clean.isEmpty
        ? null
        : ifraCatalog?.findStandardForMaterial(casNumber: clean);

    if (widget.existing == null &&
        clean.isNotEmpty &&
        clean != _lastAutoAppliedCas &&
        (catMatch != null || ifraMatch != null)) {
      _applyDatabaseMatch(catMatch, ifraMatch, forceOverwrite: false);
    } else if (mounted) {
      setState(() {});
    }
  }

  void _onNameChanged() {
    if (_suppressFieldCallbacks) return;
    if (_nameController.text != _autoFilledName) {
      _userEditedIdentity = _nameController.text.trim().isNotEmpty;
    }
    if (mounted) setState(() {});
  }

  void _onIdealMaxChanged() {
    if (_suppressFieldCallbacks) return;
    _userEditedIdealMax = _idealMaxController.text.trim().isNotEmpty;
  }

  List<String> _hazardsFromIfra(IfraStandard std) {
    final ep = std.endpoint.toUpperCase();
    final out = <String>{};
    if (ep.contains('DERMAL SENSITIZATION') ||
        ep.contains('SKIN') ||
        ep.contains('DEPIGMENTATION') ||
        ep.contains('PHOTOTOXICITY') ||
        ep.contains('PHOTOSENSITIZATION')) {
      out.add('irritant');
    }
    if (ep.contains('CARCINOGEN') ||
        ep.contains('GENOTOXIC') ||
        ep.contains('MUTAGEN') ||
        ep.contains('REPRODUCTIVE') ||
        ep.contains('TERATOGEN') ||
        ep.contains('SYSTEMIC') ||
        ep.contains('NEUROTOXIC') ||
        ep.contains('NITROSAMINE')) {
      out.add('health_hazard');
    }
    if (ep.contains('ACUTE TOXICITY') || ep.contains('CYANIDE')) {
      out.add('acute_toxic');
    }
    if (ep.contains('VPVB')) {
      out.add('environmental');
    }
    return kValidHazardIds.where(out.contains).toList();
  }

  void _applyDatabaseMatch(
    CatalogMaterialEntry? cat,
    IfraStandard? ifra, {
    required bool forceOverwrite,
  }) {
    if (cat == null && ifra == null) return;
    _suppressFieldCallbacks = true;
    try {
      final resolvedCas =
          cat?.cas ?? MaterialsCatalogData.cleanCas(_casController.text);
      _lastAutoAppliedCas = resolvedCas;

      final double? suggestedMax =
          ifra?.numericLimitFor('Cat 4') ?? cat?.idealMaxPercent;
      if (forceOverwrite || !_userEditedIdealMax) {
        _idealMaxController.text = suggestedMax != null
            ? suggestedMax.toString()
            : '';
      }

      final List<String> suggestedHazards = cat != null
          ? cat.hazards
          : _hazardsFromIfra(ifra!);
      if (forceOverwrite || !_userEditedSafety) {
        _ghsPictograms = List<String>.from(suggestedHazards);
      }

      if (cat != null) {
        final canUpdateName =
            forceOverwrite ||
            (!_userEditedIdentity &&
                (_nameController.text.trim().isEmpty ||
                    _nameController.text == _autoFilledName));
        if (canUpdateName && cat.name.isNotEmpty) {
          _nameController.text = cat.name;
          _autoFilledName = cat.name;
        }
        final canUpdateBot =
            forceOverwrite ||
            _botanicalController.text.trim().isEmpty ||
            _botanicalController.text == _autoFilledBotanical;
        if (canUpdateBot && (cat.botanicalName ?? '').isNotEmpty) {
          _botanicalController.text = cat.botanicalName!;
          _autoFilledBotanical = cat.botanicalName;
        }
        final canUpdateIupac =
            forceOverwrite ||
            _iupacController.text.trim().isEmpty ||
            _iupacController.text == _autoFilledIupac;
        if (canUpdateIupac && (cat.iupacName ?? '').isNotEmpty) {
          _iupacController.text = cat.iupacName!;
          _autoFilledIupac = cat.iupacName;
        }
        if (forceOverwrite || !_userEditedIdentity) {
          if (cat.pyramidNote != null &&
              const ['top', 'heart', 'base'].contains(cat.pyramidNote)) {
            _pyramidNote = cat.pyramidNote!;
          }
          if (cat.categories.isNotEmpty) {
            _categories = List<String>.from(cat.categories);
          }
        }
      }
      _isDirty = true;
    } finally {
      _suppressFieldCallbacks = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _casController.removeListener(_onCasChanged);
    _nameController.removeListener(_onNameChanged);
    _idealMaxController.removeListener(_onIdealMaxChanged);
    _nameController.dispose();
    _casController.dispose();
    _botanicalController.dispose();
    _iupacController.dispose();
    _dilutionController.dispose();
    _densityController.dispose();
    _odorLifeController.dispose();
    _idealMaxController.dispose();
    _stockGramsController.dispose();
    _costPerGramController.dispose();
    _tgscUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_isDirty) setState(() => _isDirty = true);
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;
    final l10n = context.l10n;
    final shouldDiscard = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.discardChangesTitle),
        message: Text(l10n.discardChangesMsg),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.discardChanges),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.keepEditing),
        ),
      ),
    );
    return shouldDiscard ?? false;
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      LabHaptics.warning();
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text(l10n.materialNameRequired),
          content: Text(l10n.materialNameRequiredMsg),
          actions: [
            CupertinoDialogAction(
              child: Text(l10n.ok),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      );
      return;
    }

    final id = widget.existing?.id ?? const Uuid().v4();
    final repo = ref.read(materialsRepositoryProvider);

    final companion = MaterialsCompanion(
      id: drift.Value(id),
      name: drift.Value(name),
      casNumber: drift.Value(
        _casController.text.trim().isEmpty ? null : _casController.text.trim(),
      ),
      botanicalName: drift.Value(
        _botanicalController.text.trim().isEmpty
            ? null
            : _botanicalController.text.trim(),
      ),
      iupacName: drift.Value(
        _iupacController.text.trim().isEmpty
            ? null
            : _iupacController.text.trim(),
      ),
      pyramidNote: drift.Value(_pyramidNote),
      categoriesJson: drift.Value(jsonEncode(_categories)),
      odorProfilesJson: drift.Value(
        MaterialOdorSelection.encodeList(_odorSelections),
      ),
      hazardPictogramsJson: drift.Value(jsonEncode(_ghsPictograms)),
      dilutionPercent: drift.Value(
        double.tryParse(_dilutionController.text) ?? 100.0,
      ),
      density: drift.Value(double.tryParse(_densityController.text)),
      defaultSolvent: drift.Value(_defaultSolvent),
      intensity: drift.Value(_intensity),
      odorLife: drift.Value(
        _odorLifeController.text.trim().isEmpty
            ? null
            : _odorLifeController.text.trim(),
      ),
      idealMaxPercent: drift.Value(double.tryParse(_idealMaxController.text)),
      stockGrams: drift.Value(
        double.tryParse(_stockGramsController.text) ?? 0.0,
      ),
      costPerGram: drift.Value(
        double.tryParse(_costPerGramController.text) ?? 0.0,
      ),
      tgscUrl: drift.Value(
        _tgscUrlController.text.trim().isEmpty
            ? null
            : _tgscUrlController.text.trim(),
      ),
      description: drift.Value(
        _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      ),
      updatedAt: drift.Value(DateTime.now()),
    );

    await repo.createOrUpdateMaterial(companion);
    await LabHaptics.stepCompleted();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults.currencyCode),
    );
    final currencySymbol = const PricingService()
        .currencySymbolFor(currencyCode)
        .trim();
    ref.listen<AsyncValue<MaterialsCatalogData>>(materialsCatalogProvider, (
      _,
      next,
    ) {
      if (next.hasValue) _onCasChanged();
    });
    ref.listen<AsyncValue<IfraCatalogData>>(ifraCatalogProvider, (_, next) {
      if (next.hasValue) _onCasChanged();
    });

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) Navigator.pop(context);
      },
      child: LiquidGlassBackground(
        child: CupertinoPageScaffold(
          backgroundColor: CupertinoColors.transparent,
          navigationBar: CupertinoNavigationBar(
            backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
            middle: Text(
              widget.existing == null
                  ? context.l10n.newMaterial
                  : context.l10n.editMaterial,
              style: AppTypography.headline(context),
            ),
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                final shouldPop = await _onWillPop();
                if (shouldPop && context.mounted) Navigator.pop(context);
              },
              child: Text(context.l10n.cancel),
            ),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _save,
              child: Text(
                context.l10n.save,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader(context.l10n.materialIdentity),
                    CupertinoButton(
                      padding: const EdgeInsets.only(bottom: 8),
                      minimumSize: Size.zero,
                      onPressed: _scanningLabel ? null : _scanMaterialLabel,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_scanningLabel)
                            const CupertinoActivityIndicator(radius: 7)
                          else
                            Icon(
                              CupertinoIcons.viewfinder,
                              size: 15,
                              color: AppColors.accent.resolveFrom(context),
                            ),
                          const SizedBox(width: 4),
                          Text(
                            context.l10n.scanMaterialLabelBtn,
                            style: AppTypography.caption1(context).copyWith(
                              color: AppColors.accent.resolveFrom(context),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                _buildCard([
                  _buildTextField(
                    context.l10n.materialNameLabel,
                    _nameController,
                    placeholder: 'e.g. Iso E Super, Bergamot Oil',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.casNumberLabel,
                    _casController,
                    placeholder: 'e.g. 54464-57-2',
                  ),
                  _buildDivider(),
                  _buildCasLookupRow(),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.botanicalNameLabel,
                    _botanicalController,
                    placeholder: 'e.g. Citrus bergamia',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.iupacNameLabel,
                    _iupacController,
                    placeholder: 'Chemical systematic name',
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.olfactoryPyramidNote),
                PyramidNoteSelector(
                  selectedNote: _pyramidNote,
                  onChanged: (val) {
                    _markDirty();
                    setState(() => _pyramidNote = val);
                  },
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.categoriesSection),
                _buildCategoriesWrap(),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.odorProfilesSection),
                _buildOdorProfilesSection(),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.dilutionBenchStock),
                _buildCard([
                  _buildTextField(
                    context.l10n.stockDilution,
                    _dilutionController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    placeholder: '100 for neat, 10 for 10%',
                  ),
                  _buildDivider(),
                  _buildSolventPicker(),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.stockAvailable,
                    _stockGramsController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    placeholder: 'e.g. 250.00',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.costPerGramWithCurrency(currencySymbol),
                    _costPerGramController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    placeholder: '0.15',
                  ),
                ]),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.materialProfile),
                _buildCard([
                  _buildTextField(
                    context.l10n.densityLabel,
                    _densityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    placeholder: 'e.g. 0.965',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.odorLifeLabel,
                    _odorLifeController,
                    placeholder: 'e.g. 400 hours',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.idealMaxIfra,
                    _idealMaxController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    placeholder: 'e.g. 21.4%',
                  ),
                  _buildDivider(),
                  _buildIfraLookupRow(),
                  _buildDivider(),
                  _buildIntensitySlider(),
                ]),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.safetyClassification),
                GhsPicker(
                  selected: _ghsPictograms,
                  onChanged: (list) {
                    _markDirty();
                    _userEditedSafety = true;
                    setState(() => _ghsPictograms = list);
                  },
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(context.l10n.referencesNotes),
                _buildCard([
                  _buildTextField(
                    context.l10n.tgscLink,
                    _tgscUrlController,
                    placeholder: 'http://www.thegoodscentscompany.com/...',
                  ),
                  _buildDivider(),
                  _buildTextField(
                    context.l10n.perfumerNotes,
                    _descriptionController,
                    maxLines: 4,
                    placeholder: 'Sensory characteristics, pairings...',
                  ),
                ]),
                const SizedBox(height: 40),
              ],
            ),
          ),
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
          color: AppColors.accent.resolveFrom(context).withValues(alpha: 0.85),
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return LiquidGlass(
      borderRadius: BorderRadius.circular(16),
      child: Column(children: children),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    String? placeholder,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.label.resolveFrom(context),
              ),
            ),
          ),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: placeholder,
              placeholderStyle: TextStyle(
                color: AppColors.tertiaryLabel.resolveFrom(context),
                fontSize: 15,
              ),
              maxLines: maxLines,
              keyboardType: keyboardType,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.label.resolveFrom(context),
              ),
              decoration: const BoxDecoration(),
              onChanged: (_) => _markDirty(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 0.5,
      margin: const EdgeInsetsDirectional.only(start: 16),
      color: AppColors.separator.resolveFrom(context),
    );
  }

  Widget _buildSolventPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            context.l10n.defaultSolvent,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.label.resolveFrom(context),
            ),
          ),
          Builder(
            builder: (btnCtx) => CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                showGlassPopoverMenu(
                  anchorContext: btnCtx,
                  width: 240,
                  actions: solventOptions
                      .map(
                        (solv) => GlassPopoverAction(
                          label: solv,
                          isSelected: _defaultSolvent == solv,
                          onTap: () {
                            _markDirty();
                            setState(() => _defaultSolvent = solv);
                          },
                        ),
                      )
                      .toList(),
                );
              },
              child: Row(
                children: [
                  Text(
                    _defaultSolvent.split(' ')[0],
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.chevron_up_chevron_down,
                    size: 14,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntensitySlider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            context.l10n.intensityWithScore(_intensity.toString()),
            style: TextStyle(
              fontSize: 15,
              color: AppColors.label.resolveFrom(context),
            ),
          ),
          Row(
            children: List.generate(5, (index) {
              final active = index < _intensity;
              return GestureDetector(
                onTap: () {
                  _markDirty();
                  setState(() => _intensity = index + 1);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    active ? CupertinoIcons.circle_fill : CupertinoIcons.circle,
                    size: 20,
                    color: active
                        ? AppColors.amberRose.resolveFrom(context)
                        : AppColors.tertiaryLabel.resolveFrom(context),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesWrap() {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categoryOptions.map((cat) {
        final isSelected = _categories.contains(cat);
        final displayLabel = switch (cat) {
          'Natural' => l10n.catNatural,
          'Synthetic' => l10n.catSynthetic,
          'Essential Oil' => l10n.catEssentialOil,
          'Absolute' => l10n.catAbsolute,
          'Isolate' => l10n.catIsolate,
          'Mix' => l10n.catMix,
          'Solvent' => l10n.catSolvent,
          _ => cat,
        };
        return GestureDetector(
          onTap: () {
            _markDirty();
            setState(() {
              if (isSelected) {
                _categories.remove(cat);
              } else {
                _categories.add(cat);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.accent
                        .resolveFrom(context)
                        .withValues(alpha: 0.18)
                  : AppColors.secondarySystemGroupedBackground.resolveFrom(
                      context,
                    ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? AppColors.accent.resolveFrom(context)
                    : AppColors.separator.resolveFrom(context),
                width: isSelected ? 1.5 : 0.5,
              ),
            ),
            child: Text(
              displayLabel,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? AppColors.accent.resolveFrom(context)
                    : AppColors.label.resolveFrom(context),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOdorProfilesSection() {
    final l10n = context.l10n;
    return _buildCard([
      if (_odorSelections.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _odorSelections.map((sel) {
              final c = parseOdorColor(sel.colorHex);
              final label = sel.profiles.isEmpty
                  ? sel.family
                  : '${sel.family}: ${sel.profiles.join(', ')}';
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: c.withValues(alpha: 0.55),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.label.resolveFrom(context),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        _buildDivider(),
      ],
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final picked =
              await showCupertinoModalPopup<List<MaterialOdorSelection>>(
                context: context,
                builder: (_) =>
                    OdorProfilePickerSheet(initialSelections: _odorSelections),
              );
          if (picked != null && mounted) {
            _markDirty();
            setState(() => _odorSelections = picked);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.sparkles,
                    size: 16,
                    color: AppColors.accent.resolveFrom(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.selectOdorProfilesBtn,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                ],
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 16,
                color: AppColors.tertiaryLabel.resolveFrom(context),
              ),
            ],
          ),
        ),
      ),
    ]);
  }

  static String _formatHazardLabel(BuildContext context, String id) {
    final l10n = context.l10n;
    return switch (id) {
      'flammable' => l10n.hazardFlammable,
      'irritant' => l10n.hazardIrritant,
      'health_hazard' => l10n.hazardHealth,
      'environmental' => l10n.hazardEnvironmental,
      'corrosive' => l10n.hazardCorrosive,
      'acute_toxic' => l10n.hazardAcuteToxic,
      _ => id,
    };
  }

  Widget _buildCasLookupRow() {
    final matCatalog = ref.watch(materialsCatalogProvider).value;
    final ifraCatalog = ref.watch(ifraCatalogProvider).value;
    final cleanCas = MaterialsCatalogData.cleanCas(_casController.text);
    final catMatch = cleanCas.isEmpty ? null : matCatalog?.findByCas(cleanCas);
    final ifraMatch = cleanCas.isEmpty
        ? null
        : ifraCatalog?.findStandardForMaterial(casNumber: cleanCas);

    final hasMatch = catMatch != null || ifraMatch != null;
    final hazards =
        catMatch?.hazards ??
        (ifraMatch != null ? _hazardsFromIfra(ifraMatch) : const <String>[]);
    final double? maxLimit =
        ifraMatch?.numericLimitFor('Cat 4') ?? catMatch?.idealMaxPercent;
    final maxText = ifraMatch != null
        ? 'IFRA Cat 4: ${ifraMatch.displayLimitFor('Cat 4')}'
        : (maxLimit != null ? 'Guide Max: $maxLimit%' : 'No IFRA limit');
    final safetyText = hazards.isEmpty
        ? 'No GHS hazards'
        : hazards.map((h) => _formatHazardLabel(context, h)).join(', ');
    final countText = matCatalog != null
        ? '${matCatalog.entries.length} CAS'
        : 'DB';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            hasMatch
                ? CupertinoIcons.checkmark_seal_fill
                : CupertinoIcons.search,
            size: 16,
            color: hasMatch
                ? (ifraMatch?.isProhibited == true
                      ? CupertinoColors.systemRed
                      : AppColors.naturalGreen.resolveFrom(context))
                : AppColors.tertiaryLabel.resolveFrom(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasMatch
                      ? 'DB Match · ${catMatch?.name ?? ifraMatch!.name}'
                      : context.l10n.hiddenCasReference(countText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: hasMatch
                        ? AppColors.label.resolveFrom(context)
                        : AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasMatch
                      ? '$maxText · $safetyText'
                      : (cleanCas.isEmpty
                            ? context.l10n.typeCasAutoFillHint
                            : context.l10n.noEntryFoundForCas(cleanCas)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: hasMatch
                        ? AppColors.secondaryLabel.resolveFrom(context)
                        : AppColors.tertiaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
          if (hasMatch) ...[
            const SizedBox(width: 8),
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              color: AppColors.accent.resolveFrom(context),
              borderRadius: BorderRadius.circular(8),
              onPressed: () => _applyDatabaseMatch(
                catMatch,
                ifraMatch,
                forceOverwrite: true,
              ),
              child: Text(
                context.l10n.applyLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onAccent(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIfraLookupRow() {
    final catalog = ref.watch(ifraCatalogProvider).value;
    final matCatalog = ref.watch(materialsCatalogProvider).value;
    final match = catalog?.findStandardForMaterial(
      casNumber: _casController.text,
      name: _nameController.text,
    );
    final catMatch = matCatalog?.findByCas(_casController.text);
    final double? limit =
        match?.numericLimitFor('Cat 4') ?? catMatch?.idealMaxPercent;
    final labelText = match != null
        ? '${match.name} · Cat 4: ${match.displayLimitFor('Cat 4')}'
        : (catMatch != null
              ? '${catMatch.name} · ${limit != null ? 'TGSC Guide: $limit%' : 'No IFRA restriction'}'
              : context.l10n.typeNameOrCasHint);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.ifraGuideMaxMatchTitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  labelText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: (match == null && catMatch == null)
                        ? AppColors.tertiaryLabel.resolveFrom(context)
                        : (match?.type == 'PROHIBITION'
                              ? CupertinoColors.systemRed
                              : AppColors.naturalGreen.resolveFrom(context)),
                  ),
                ),
              ],
            ),
          ),
          if (limit != null)
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              minimumSize: Size.zero,
              color: AppColors.accent.resolveFrom(context),
              borderRadius: BorderRadius.circular(8),
              onPressed: () {
                _markDirty();
                setState(() {
                  _suppressFieldCallbacks = true;
                  _idealMaxController.text = limit.toString();
                  _suppressFieldCallbacks = false;
                });
              },
              child: Text(
                context.l10n.applyLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onAccent(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
