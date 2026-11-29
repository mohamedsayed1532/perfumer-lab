import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'odor_categories_manager_sheet.dart';

/// Modal picker allowing the perfumer to select primary odor families &
/// secondary sub-profiles from their active workspace list (`activeOdorFamiliesProvider`),
/// add custom profiles manually, or open the manager / JSON importer.
class OdorProfilePickerSheet extends ConsumerStatefulWidget {
  final List<MaterialOdorSelection> initialSelections;

  const OdorProfilePickerSheet({
    super.key,
    required this.initialSelections,
  });

  @override
  ConsumerState<OdorProfilePickerSheet> createState() =>
      _OdorProfilePickerSheetState();
}

class _OdorProfilePickerSheetState
    extends ConsumerState<OdorProfilePickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late Map<String, MaterialOdorSelection> _selectedByFamily;
  final Set<String> _expandedFamilies = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedByFamily = {
      for (final s in widget.initialSelections)
        s.family: MaterialOdorSelection(
          family: s.family,
          colorHex: s.colorHex,
          profiles: [...s.profiles],
        ),
    };
    _expandedFamilies.addAll(_selectedByFamily.keys);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFamily(OdorFamily family) {
    setState(() {
      if (_selectedByFamily.containsKey(family.name)) {
        _selectedByFamily.remove(family.name);
      } else {
        _selectedByFamily[family.name] = MaterialOdorSelection(
          family: family.name,
          colorHex: family.colorHex,
          profiles: const [],
        );
        _expandedFamilies.add(family.name);
      }
    });
  }

  void _toggleFacet(OdorFamily family, OdorFacet facet) {
    setState(() {
      final current = _selectedByFamily[family.name];
      if (current == null) {
        _selectedByFamily[family.name] = MaterialOdorSelection(
          family: family.name,
          colorHex: family.colorHex,
          profiles: [facet.name],
        );
        return;
      }
      final list = [...current.profiles];
      if (list.contains(facet.name)) {
        list.remove(facet.name);
      } else {
        list.add(facet.name);
      }
      _selectedByFamily[family.name] = MaterialOdorSelection(
        family: family.name,
        colorHex: family.colorHex,
        profiles: list,
      );
    });
  }

  Future<void> _openAddCustomModal(List<OdorFamily> families) async {
    final created = await showCupertinoModalPopup<OdorProfileEditResult>(
      context: context,
      builder: (_) => OdorProfileEditorModal(existingFamilies: families),
    );
    if (created == null || !mounted) return;

    setState(() {
      if (created.parentFamilyName == null) {
        _selectedByFamily[created.name] = MaterialOdorSelection(
          family: created.name,
          colorHex: created.colorHex,
          profiles: const [],
        );
        _expandedFamilies.add(created.name);
      } else {
        final parent = created.parentFamilyName!;
        final existing = _selectedByFamily[parent];
        final list = [...(existing?.profiles ?? const <String>[])];
        if (!list.contains(created.name)) {
          list.add(created.name);
        }
        _selectedByFamily[parent] = MaterialOdorSelection(
          family: parent,
          colorHex: existing?.colorHex ?? created.parentColorHex,
          profiles: list,
        );
        _expandedFamilies.add(parent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final families = ref.watch(activeOdorFamiliesProvider);
    final filtered = families.where((f) {
      if (_query.isEmpty) return true;
      return f.name.toLowerCase().contains(_query) ||
          (f.nameAr?.toLowerCase().contains(_query) ?? false) ||
          f.odorProfiles.any(
            (p) =>
                p.name.toLowerCase().contains(_query) ||
                (p.nameAr?.toLowerCase().contains(_query) ?? false),
          );
    }).toList();

    return CupertinoPageScaffold(
      backgroundColor: AppColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(
          l10n.odorProfilesSection,
          style: AppTypography.headline(context),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () =>
              Navigator.pop(context, _selectedByFamily.values.toList()),
          child: Text(
            l10n.done,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoSearchTextField(
                      controller: _searchController,
                      placeholder: l10n.searchOdorsShort,
                      style: TextStyle(
                        color: AppColors.label.resolveFrom(context),
                        fontSize: 14,
                      ),
                      placeholderStyle: TextStyle(
                        color: AppColors.tertiaryLabel.resolveFrom(context),
                        fontSize: 13.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondarySystemGroupedBackground
                            .resolveFrom(context),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.cardBorder.resolveFrom(context),
                          width: 0.5,
                        ),
                      ),
                      onChanged: (v) =>
                          setState(() => _query = v.trim().toLowerCase()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CupertinoButton(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    color: AppColors.secondarySystemGroupedBackground
                        .resolveFrom(context),
                    borderRadius: BorderRadius.circular(10),
                    minimumSize: Size.zero,
                    onPressed: () => showCupertinoModalPopup<void>(
                      context: context,
                      builder: (_) => const OdorCategoriesManagerSheet(),
                    ),
                    child: Icon(
                      CupertinoIcons.slider_horizontal_3,
                      size: 16,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CupertinoButton(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                    color: AppColors.accent.resolveFrom(context),
                    borderRadius: BorderRadius.circular(10),
                    minimumSize: Size.zero,
                    onPressed: () => _openAddCustomModal(families),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.add,
                          size: 15,
                          color: AppColors.onAccent(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.addCustomOdorBtn,
                          style: TextStyle(
                            fontSize: 12.5,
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
            if (families.isNotEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.subProfilesHint,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: families.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: LiquidGlass(
                          padding: const EdgeInsets.all(22),
                          borderRadius: BorderRadius.circular(18),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.sparkles,
                                size: 38,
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
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: CupertinoButton.filled(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 14),
                                  borderRadius: BorderRadius.circular(12),
                                  onPressed: () =>
                                      _openAddCustomModal(families),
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
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 14),
                                  color: AppColors.recessedWell
                                      .resolveFrom(context),
                                  borderRadius: BorderRadius.circular(12),
                                  onPressed: () => showCupertinoModalPopup<void>(
                                    context: context,
                                    builder: (_) =>
                                        const ImportOdorCategoriesSheet(),
                                  ),
                                  child: Text(
                                    l10n.importJsonOrPresetBtn,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          AppColors.accent.resolveFrom(context),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final fam = filtered[index];
                        final familyColor = parseOdorColor(fam.colorHex);
                        final sel = _selectedByFamily[fam.name];
                        final isFamSelected = sel != null;
                        final isExpanded =
                            _expandedFamilies.contains(fam.name) ||
                                _query.isNotEmpty;

                        return LiquidGlass(
                          padding: const EdgeInsets.all(14),
                          borderRadius: BorderRadius.circular(14),
                          borderColor: isFamSelected
                              ? familyColor.withValues(alpha: 0.7)
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _toggleFamily(fam),
                                    child: Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isFamSelected
                                            ? familyColor
                                            : familyColor.withValues(
                                                alpha: 0.2),
                                        border: Border.all(
                                          color: familyColor,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: isFamSelected
                                          ? const Icon(
                                              CupertinoIcons.check_mark,
                                              size: 13,
                                              color: CupertinoColors.white,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        setState(() {
                                          if (_expandedFamilies
                                              .contains(fam.name)) {
                                            _expandedFamilies.remove(fam.name);
                                          } else {
                                            _expandedFamilies.add(fam.name);
                                          }
                                        });
                                      },
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  fam.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.label
                                                        .resolveFrom(context),
                                                  ),
                                                ),
                                              ),
                                              if (sel != null &&
                                                  sel.profiles.isNotEmpty) ...[
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 6,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: familyColor
                                                        .withValues(alpha: 0.18),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: Text(
                                                    '${sel.profiles.length}',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: familyColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          if (fam.description.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              fam.description,
                                              maxLines: isExpanded ? 3 : 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.secondaryLabel
                                                    .resolveFrom(context),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        if (_expandedFamilies
                                            .contains(fam.name)) {
                                          _expandedFamilies.remove(fam.name);
                                        } else {
                                          _expandedFamilies.add(fam.name);
                                        }
                                      });
                                    },
                                    child: Icon(
                                      isExpanded
                                          ? CupertinoIcons.chevron_up
                                          : CupertinoIcons.chevron_down,
                                      size: 16,
                                      color: AppColors.tertiaryLabel
                                          .resolveFrom(context),
                                    ),
                                  ),
                                ],
                              ),
                              if (isExpanded &&
                                  fam.odorProfiles.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 7,
                                  children: fam.odorProfiles.map((facet) {
                                    final facetColor = facet.colorHex != null
                                        ? parseOdorColor(facet.colorHex,
                                            fallback: familyColor)
                                        : familyColor;
                                    final isPicked = sel?.profiles
                                            .contains(facet.name) ??
                                        false;
                                    return GestureDetector(
                                      onTap: () => _toggleFacet(fam, facet),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isPicked
                                              ? facetColor.withValues(
                                                  alpha: 0.22)
                                              : AppColors.recessedWell
                                                  .resolveFrom(context),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: isPicked
                                                ? facetColor
                                                : AppColors.cardBorder
                                                    .resolveFrom(context),
                                            width: isPicked ? 1.2 : 0.6,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: facetColor,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              facet.name,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: isPicked
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color: AppColors.label
                                                    .resolveFrom(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
