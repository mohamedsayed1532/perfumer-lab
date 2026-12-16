import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

/// Workspace screen to manage the user's active odor categories & sub-profiles:
/// - KPI overview cards (total categories, total sub-profiles, linked materials, latest category)
/// - Upload JSON or load optional preset lists via [ImportOdorCategoriesSheet]
/// - Add/Edit/Delete primary categories and nested secondary sub-profiles
class OdorCategoriesManagerSheet extends ConsumerStatefulWidget {
  const OdorCategoriesManagerSheet({super.key});

  @override
  ConsumerState<OdorCategoriesManagerSheet> createState() =>
      _OdorCategoriesManagerSheetState();
}

class _OdorCategoriesManagerSheetState
    extends ConsumerState<OdorCategoriesManagerSheet> {
  final Set<String> _expanded = {};

  void _openImportSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (_) => const ImportOdorCategoriesSheet(),
    );
  }

  Future<void> _openEditor(
    BuildContext context, {
    OdorFamily? editFamily,
    OdorFamily? parentForFacet,
    OdorFacet? editFacet,
  }) async {
    final families = ref.read(activeOdorFamiliesProvider);
    await showCupertinoModalPopup<OdorProfileEditResult>(
      context: context,
      builder: (_) => OdorProfileEditorModal(
        existingFamilies: families,
        editingFamily: editFamily,
        initialParentFamily: parentForFacet,
        editingFacet: editFacet,
      ),
    );
  }

  void _confirmDeleteFamily(BuildContext context, OdorFamily fam) {
    final l10n = context.l10n;
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.confirmDeleteOdorTitle(fam.name)),
        content: Text(l10n.confirmDeleteOdorMsg),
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
              await ref
                  .read(activeOdorFamiliesProvider.notifier)
                  .deletePrimaryFamily(fam.name);
            },
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFacet(
    BuildContext context,
    OdorFamily fam,
    OdorFacet facet,
  ) {
    final l10n = context.l10n;
    showCupertinoDialog<void>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.confirmDeleteOdorTitle(facet.name)),
        content: Text(l10n.confirmDeleteOdorMsg),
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
              await ref
                  .read(activeOdorFamiliesProvider.notifier)
                  .deleteSecondaryProfile(
                    parentFamilyName: fam.name,
                    name: facet.name,
                  );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final families = ref.watch(activeOdorFamiliesProvider);
    final materials = ref.watch(materialsStreamProvider).value ?? const [];
    final usage = computeOdorUsageCounts(materials);

    final totalSubProfiles =
        families.fold<int>(0, (sum, f) => sum + f.odorProfiles.length);
    final latestName = families.isNotEmpty ? families.last.name : '—';

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(
            l10n.odorManagerTitle,
            style: AppTypography.headline(context),
          ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: Size.zero,
              onPressed: () => _openImportSheet(context),
              child: Icon(
                CupertinoIcons.arrow_up_doc,
                size: 21,
                color: AppColors.accent.resolveFrom(context),
              ),
            ),
            CupertinoButton(
              padding: const EdgeInsetsDirectional.only(start: 6),
              minimumSize: Size.zero,
              onPressed: () => _openEditor(context),
              child: Icon(
                CupertinoIcons.add,
                size: 24,
                color: AppColors.accent.resolveFrom(context),
              ),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    // 2x2 Summary KPI Cards matching screenshot layout
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            label: l10n.totalCategoriesStat,
                            value: '${families.length}',
                            icon: CupertinoIcons.tag_fill,
                            color: CupertinoColors.systemPink,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            label: l10n.totalProfilesStat,
                            value: '$totalSubProfiles',
                            icon: CupertinoIcons.square_stack_3d_up_fill,
                            color: CupertinoColors.systemIndigo,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            label: l10n.linkedMaterialsStat,
                            value: '${usage.linkedMaterialsCount}',
                            icon: CupertinoIcons.lab_flask_solid,
                            color: AppColors.naturalGreen.resolveFrom(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            label: l10n.latestCategoryStat,
                            value: latestName,
                            icon: CupertinoIcons.sparkles,
                            color: AppColors.accent.resolveFrom(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            if (families.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(child: _buildEmptyState(context)),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: families.length,
                  itemBuilder: (context, index) {
                    final fam = families[index];
                    return _buildFamilyRowCard(
                      context,
                      fam: fam,
                      usageCount:
                          usage.usageByFamily[fam.name.toLowerCase()] ?? 0,
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 36)),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return LiquidGlass(
      padding: const EdgeInsets.all(13),
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.label.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = context.l10n;
    return LiquidGlass(
      padding: const EdgeInsets.all(22),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Icon(
            CupertinoIcons.sparkles,
            size: 40,
            color: AppColors.accent.resolveFrom(context),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.emptyOdorWorkspaceTitle,
            textAlign: TextAlign.center,
            style: AppTypography.headline(context),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.emptyOdorWorkspaceSub,
            textAlign: TextAlign.center,
            style: AppTypography.subheadline(context),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              borderRadius: BorderRadius.circular(12),
              onPressed: () => _openEditor(context),
              child: Text(
                '+ ${l10n.addCategoryBtn}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onAccent(context),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              color: AppColors.recessedWell.resolveFrom(context),
              borderRadius: BorderRadius.circular(12),
              onPressed: () => _openImportSheet(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.arrow_up_doc,
                    size: 16,
                    color: AppColors.accent.resolveFrom(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.importJsonOrPresetBtn,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFamilyRowCard(
    BuildContext context, {
    required OdorFamily fam,
    required int usageCount,
  }) {
    final l10n = context.l10n;
    final c = parseOdorColor(fam.colorHex);
    final isExpanded = _expanded.contains(fam.name);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LiquidGlass(
        padding: const EdgeInsets.all(14),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() {
                        if (isExpanded) {
                          _expanded.remove(fam.name);
                        } else {
                          _expanded.add(fam.name);
                        }
                      });
                    },
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: c.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: c.withValues(alpha: 0.55),
                              width: 0.75,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c,
                                ),
                              ),
                              const SizedBox(width: 6),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 130),
                                child: Text(
                                  fam.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.label.resolveFrom(context),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          isExpanded
                              ? CupertinoIcons.chevron_up
                              : CupertinoIcons.chevron_down,
                          size: 14,
                          color: AppColors.tertiaryLabel.resolveFrom(context),
                        ),
                      ],
                    ),
                  ),
                ),
                // 3 action buttons matching screenshot 2 (+ add sub, edit, delete)
                _buildActionIconBtn(
                  icon: CupertinoIcons.add,
                  color: AppColors.naturalGreen.resolveFrom(context),
                  onTap: () => _openEditor(context, parentForFacet: fam),
                ),
                const SizedBox(width: 6),
                _buildActionIconBtn(
                  icon: CupertinoIcons.pencil,
                  color: AppColors.accent.resolveFrom(context),
                  onTap: () => _openEditor(context, editFamily: fam),
                ),
                const SizedBox(width: 6),
                _buildActionIconBtn(
                  icon: CupertinoIcons.xmark,
                  color: CupertinoColors.systemRed,
                  onTap: () => _confirmDeleteFamily(context, fam),
                ),
              ],
            ),
            if (fam.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: Text(
                  fam.description,
                  maxLines: isExpanded ? 4 : 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: RegExp(r'[\u0600-\u06FF]')
                          .hasMatch(fam.description)
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  textAlign: RegExp(r'[\u0600-\u06FF]')
                          .hasMatch(fam.description)
                      ? TextAlign.start
                      : TextAlign.left,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildMiniMetric(
                  context,
                  '${l10n.profilesCountLabel}: ${fam.odorProfiles.length}',
                ),
                _buildMiniMetric(
                  context,
                  '${l10n.usageLabel}: $usageCount',
                ),
                _buildMiniMetric(
                  context,
                  '${l10n.orderLabel}: ${fam.orderValue}',
                ),
              ],
            ),
            if (isExpanded && fam.odorProfiles.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                height: 0.5,
                color: AppColors.separator.resolveFrom(context),
              ),
              const SizedBox(height: 10),
              ...fam.odorProfiles.map((facet) {
                final fc = facet.colorHex != null
                    ? parseOdorColor(facet.colorHex, fallback: c)
                    : c;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: fc,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              facet.name,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.label.resolveFrom(context),
                              ),
                            ),
                            if (facet.description.isNotEmpty)
                              Text(
                                facet.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.secondaryLabel
                                      .resolveFrom(context),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _buildActionIconBtn(
                        icon: CupertinoIcons.pencil,
                        color: AppColors.accent.resolveFrom(context),
                        onTap: () => _openEditor(
                          context,
                          parentForFacet: fam,
                          editFacet: facet,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildActionIconBtn(
                        icon: CupertinoIcons.xmark,
                        color: CupertinoColors.systemRed,
                        onTap: () => _confirmDeleteFacet(context, fam, facet),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionIconBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.6),
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }

  Widget _buildMiniMetric(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.recessedWell.resolveFrom(context),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }
}

/// Modal matching Screenshot 1:
/// - Upload custom JSON odor classification file from device
/// - Or load one of the 3 preset lists (Givaudan, Perfumers World, Scentree) in Arabic or English
/// - Disclaimer card at the bottom
class ImportOdorCategoriesSheet extends ConsumerStatefulWidget {
  const ImportOdorCategoriesSheet({super.key});

  @override
  ConsumerState<ImportOdorCategoriesSheet> createState() =>
      _ImportOdorCategoriesSheetState();
}

class _ImportOdorCategoriesSheetState
    extends ConsumerState<ImportOdorCategoriesSheet> {
  String _presetLang = 'en';
  bool _isBusy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localeCode = Localizations.localeOf(context).languageCode;
    _presetLang = localeCode == 'ar' ? 'ar' : 'en';
  }

  Future<void> _pickJsonFile() async {
    final l10n = context.l10n;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty || files.first.path == null) return;

      setState(() => _isBusy = true);
      final raw = await File(files.first.path!).readAsString();
      final result = await ref
          .read(activeOdorFamiliesProvider.notifier)
          .replaceFromJsonString(raw);
      await LabHaptics.batchSuccess();

      if (mounted) {
        Navigator.pop(context);
        showCupertinoDialog<void>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: Text(l10n.odorManagerTitle),
            content: Text(
              l10n.importSuccessMsg(result.categories, result.profiles),
            ),
            actions: [
              CupertinoDialogAction(
                child: Text(l10n.ok),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        showCupertinoDialog<void>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: Text(l10n.restoreFailedTitle),
            content: Text(l10n.importInvalidJsonMsg),
            actions: [
              CupertinoDialogAction(
                child: Text(l10n.ok),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _loadPreset(OdorTaxonomySource source) async {
    final l10n = context.l10n;
    setState(() => _isBusy = true);
    try {
      final result = await ref
          .read(activeOdorFamiliesProvider.notifier)
          .loadBundledPreset(source, _presetLang);
      await LabHaptics.batchSuccess();
      if (mounted) {
        Navigator.pop(context);
        showCupertinoDialog<void>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: Text(source.displayName),
            content: Text(
              l10n.importSuccessMsg(result.categories, result.profiles),
            ),
            actions: [
              CupertinoDialogAction(
                child: Text(l10n.ok),
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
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
            l10n.uploadOdorDataTitle,
            style: AppTypography.headline(context),
          ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
          children: [
            Text(
              l10n.uploadOdorDataSub,
              style: AppTypography.subheadline(context),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _isBusy ? null : _pickJsonFile,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                decoration: BoxDecoration(
                  color: AppColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.accent.resolveFrom(context)
                        .withValues(alpha: 0.5),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      CupertinoIcons.arrow_up_circle,
                      size: 30,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.tapPickJsonFile,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.label.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              l10n.orChoosePresetReplace,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                width: 240,
                child: LiquidGlassSegmentedControl<String>(
                  groupValue: _presetLang,
                  children: {
                    'en': Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'English',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _presetLang == 'en'
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: _presetLang == 'en'
                              ? LiquidGlassSegmentedControl.selectedTextColor(context)
                              : AppColors.label.resolveFrom(context),
                        ),
                      ),
                    ),
                    'ar': Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        'العربية',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: _presetLang == 'ar'
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: _presetLang == 'ar'
                              ? LiquidGlassSegmentedControl.selectedTextColor(context)
                              : AppColors.label.resolveFrom(context),
                        ),
                      ),
                    ),
                  },
                  onValueChanged: (val) {
                    if (val != null) setState(() => _presetLang = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            ...OdorTaxonomySource.values.map((src) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: LiquidGlass(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.accent
                              .resolveFrom(context)
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          switch (src) {
                            OdorTaxonomySource.givudan =>
                              CupertinoIcons.rosette,
                            OdorTaxonomySource.perfumersWorld =>
                              CupertinoIcons.globe,
                            OdorTaxonomySource.scentree =>
                              CupertinoIcons.sparkles,
                          },
                          size: 18,
                          color: AppColors.accent.resolveFrom(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          src.displayName,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.label.resolveFrom(context),
                          ),
                        ),
                      ),
                      CupertinoButton(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        color: AppColors.recessedWell.resolveFrom(context),
                        borderRadius: BorderRadius.circular(10),
                        minimumSize: Size.zero,
                        onPressed: _isBusy ? null : () => _loadPreset(src),
                        child: Text(
                          l10n.loadPresetBtn,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent.resolveFrom(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CupertinoColors.systemOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: CupertinoColors.systemOrange.withValues(alpha: 0.35),
                  width: 0.75,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.disclaimerTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: CupertinoColors.systemOrange,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.disclaimerBody,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: AppColors.secondaryLabel.resolveFrom(context),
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
}

class OdorProfileEditResult {
  final String name;
  final String colorHex;
  final String? parentFamilyName;
  final String parentColorHex;

  const OdorProfileEditResult({
    required this.name,
    required this.colorHex,
    this.parentFamilyName,
    required this.parentColorHex,
  });
}

/// Shared editor modal for creating or editing a primary odor family OR a
/// secondary sub-profile attached to an existing primary family.
class OdorProfileEditorModal extends ConsumerStatefulWidget {
  final List<OdorFamily> existingFamilies;
  final OdorFamily? editingFamily;
  final OdorFamily? initialParentFamily;
  final OdorFacet? editingFacet;

  const OdorProfileEditorModal({
    super.key,
    required this.existingFamilies,
    this.editingFamily,
    this.initialParentFamily,
    this.editingFacet,
  });

  @override
  ConsumerState<OdorProfileEditorModal> createState() =>
      _OdorProfileEditorModalState();
}

class _OdorProfileEditorModalState
    extends ConsumerState<OdorProfileEditorModal> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late bool _isSecondary;
  late String _selectedColorHex;
  int _selectedParentIndex = 0;

  @override
  void initState() {
    super.initState();
    final editFam = widget.editingFamily;
    final editFacet = widget.editingFacet;
    final parentFam = widget.initialParentFamily;

    _isSecondary = editFacet != null || parentFam != null;

    if (editFam != null) {
      _nameController = TextEditingController(text: editFam.name);
      _descController = TextEditingController(text: editFam.description);
      _selectedColorHex = editFam.colorHex;
    } else if (editFacet != null && parentFam != null) {
      _nameController = TextEditingController(text: editFacet.name);
      _descController = TextEditingController(text: editFacet.description);
      _selectedColorHex = editFacet.colorHex ?? parentFam.colorHex;
      final idx = widget.existingFamilies.indexWhere(
        (f) => f.name.toLowerCase() == parentFam.name.toLowerCase(),
      );
      if (idx >= 0) _selectedParentIndex = idx;
    } else if (parentFam != null) {
      _nameController = TextEditingController();
      _descController = TextEditingController();
      _selectedColorHex = parentFam.colorHex;
      final idx = widget.existingFamilies.indexWhere(
        (f) => f.name.toLowerCase() == parentFam.name.toLowerCase(),
      );
      if (idx >= 0) _selectedParentIndex = idx;
    } else {
      _nameController = TextEditingController();
      _descController = TextEditingController();
      _selectedColorHex = widget.existingFamilies.isNotEmpty
          ? widget.existingFamilies.first.colorHex
          : kOdorColorPalette.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final store = ref.read(activeOdorFamiliesProvider.notifier);

    if (widget.editingFamily != null) {
      await store.updatePrimaryFamily(
        originalName: widget.editingFamily!.name,
        newName: name,
        colorHex: _selectedColorHex,
        description: _descController.text,
      );
      if (mounted) {
        Navigator.pop(
          context,
          OdorProfileEditResult(
            name: name,
            colorHex: _selectedColorHex,
            parentColorHex: _selectedColorHex,
          ),
        );
      }
      return;
    }

    if (widget.editingFacet != null && widget.initialParentFamily != null) {
      final parent = widget.initialParentFamily!;
      await store.updateSecondaryProfile(
        parentFamilyName: parent.name,
        originalName: widget.editingFacet!.name,
        newName: name,
        colorHex: _selectedColorHex,
        description: _descController.text,
      );
      if (mounted) {
        Navigator.pop(
          context,
          OdorProfileEditResult(
            name: name,
            colorHex: _selectedColorHex,
            parentFamilyName: parent.name,
            parentColorHex: parent.colorHex,
          ),
        );
      }
      return;
    }

    if (_isSecondary && widget.existingFamilies.isNotEmpty) {
      final parent = widget.existingFamilies[_selectedParentIndex];
      await store.addSecondaryProfile(
        parentFamilyName: parent.name,
        parentColorHex: parent.colorHex,
        name: name,
        colorHex: _selectedColorHex,
        description: _descController.text,
      );
      if (mounted) {
        Navigator.pop(
          context,
          OdorProfileEditResult(
            name: name,
            colorHex: _selectedColorHex,
            parentFamilyName: parent.name,
            parentColorHex: parent.colorHex,
          ),
        );
      }
    } else {
      await store.addPrimaryFamily(
        name: name,
        colorHex: _selectedColorHex,
        description: _descController.text,
      );
      if (mounted) {
        Navigator.pop(
          context,
          OdorProfileEditResult(
            name: name,
            colorHex: _selectedColorHex,
            parentColorHex: _selectedColorHex,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing =
        widget.editingFamily != null || widget.editingFacet != null;
    final canToggleType =
        !isEditing && widget.existingFamilies.isNotEmpty;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(
            isEditing ? l10n.editOdorProfileTitle : l10n.addCustomOdorTitle,
            style: AppTypography.headline(context),
          ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _save,
          child: Text(
            l10n.save,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.viewInsetsOf(context).bottom + 36,
          ),
          children: [
            LiquidGlass(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.odorProfileNameLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: _nameController,
                    autofocus: !isEditing,
                    placeholder: 'e.g. Oud Smoldering / بخوري مدخن',
                    padding: const EdgeInsets.all(12),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.odorProfileDescLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: _descController,
                    maxLines: 2,
                    padding: const EdgeInsets.all(12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.chooseColorLabel,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(height: 10),
            LiquidGlass(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: kOdorColorPalette.map((hex) {
                  final color = parseOdorColor(hex);
                  final isPicked =
                      _selectedColorHex.toUpperCase() == hex.toUpperCase();
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorHex = hex),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(
                          color: isPicked
                              ? AppColors.label.resolveFrom(context)
                              : CupertinoColors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: isPicked
                          ? const Icon(
                              CupertinoIcons.check_mark,
                              size: 16,
                              color: CupertinoColors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),
            if (canToggleType) ...[
              const SizedBox(height: 18),
              Text(
                l10n.odorTypeLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryLabel.resolveFrom(context),
                ),
              ),
              const SizedBox(height: 8),
              LiquidGlassSegmentedControl<bool>(
                groupValue: _isSecondary,
                children: {
                  false: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.primaryOdorFamily,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            !_isSecondary ? FontWeight.w600 : FontWeight.w500,
                        color: !_isSecondary
                            ? LiquidGlassSegmentedControl.selectedTextColor(context)
                            : AppColors.label.resolveFrom(context),
                      ),
                    ),
                  ),
                  true: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.secondarySubProfile,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            _isSecondary ? FontWeight.w600 : FontWeight.w500,
                        color: _isSecondary
                            ? LiquidGlassSegmentedControl.selectedTextColor(context)
                            : AppColors.label.resolveFrom(context),
                      ),
                    ),
                  ),
                },
                onValueChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _isSecondary = val;
                      if (val) {
                        _selectedColorHex = widget
                            .existingFamilies[_selectedParentIndex].colorHex;
                      }
                    });
                  }
                },
              ),
              if (_isSecondary) ...[
                const SizedBox(height: 14),
                Text(
                  l10n.parentFamilyLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySystemGroupedBackground
                        .resolveFrom(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.separator.resolveFrom(context),
                      width: 0.5,
                    ),
                  ),
                  child: CupertinoPicker(
                    itemExtent: 38,
                    scrollController: FixedExtentScrollController(
                      initialItem: _selectedParentIndex,
                    ),
                    onSelectedItemChanged: (idx) {
                      setState(() {
                        _selectedParentIndex = idx;
                        _selectedColorHex =
                            widget.existingFamilies[idx].colorHex;
                      });
                    },
                    children: widget.existingFamilies.map((f) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: parseOdorColor(f.colorHex),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              f.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.label.resolveFrom(context),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    ),
    );
  }
}
