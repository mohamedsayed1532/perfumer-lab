import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/fuzzy_search.dart';
import 'package:perfumery_lab/features/utilities/presentation/qr_scanner_screen.dart';

import '../data/materials_repository.dart';
import 'material_detail_sheet.dart';

class MaterialsListScreen extends StatefulWidget {
  const MaterialsListScreen({super.key});

  @override
  State<MaterialsListScreen> createState() => _MaterialsListScreenState();
}

class _MaterialsListScreenState extends State<MaterialsListScreen> {
  final ValueNotifier<String> _searchQuery = ValueNotifier<String>('');
  String _selectedFilter = 'all';
  late final FocusNode _searchFocusNode;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchQuery.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _applySearchImmediate(String val) {
    _searchDebounce?.cancel();
    _searchQuery.value = val.toLowerCase();
  }

  void _onSearchChanged(String val) {
    _searchDebounce?.cancel();
    final normalized = val.toLowerCase();
    if (normalized.isEmpty) {
      _searchQuery.value = '';
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      _searchQuery.value = normalized;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              largeTitle: Text(l10n.rawMaterialsTitle),
              trailing: Semantics(
                button: true,
                label: l10n.scanBottleBatchQrTitle,
                child: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () async {
                    final code = await Navigator.push<String>(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const QrScannerScreen(),
                      ),
                    );
                    if (code == null || !mounted) return;
                    final clean = code.startsWith('perflab:material:')
                        ? code.replaceFirst('perflab:material:', '')
                        : code;
                    _applySearchImmediate(clean);
                  },
                  child: Icon(
                    CupertinoIcons.qrcode_viewfinder,
                    size: 24,
                    color: AppColors.accent.resolveFrom(context),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: LiquidGlassSearchField(
                  focusNode: _searchFocusNode,
                  placeholder: l10n.searchRawMaterials,
                  onChanged: _onSearchChanged,
                  onSubmitted: _applySearchImmediate,
                ),
              ),
            ),
            _MaterialsSliverBody(
              searchQueryListenable: _searchQuery,
              selectedFilter: _selectedFilter,
              filterBar: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: LiquidGlassSegmentedControl<String>(
                  groupValue: _selectedFilter,
                  children: {
                    'all': _buildSegmentLabel(
                      l10n.all,
                      _selectedFilter == 'all',
                    ),
                    'top': _buildSegmentLabel(
                      l10n.topShort,
                      _selectedFilter == 'top',
                    ),
                    'heart': _buildSegmentLabel(
                      l10n.heartShort,
                      _selectedFilter == 'heart',
                    ),
                    'base': _buildSegmentLabel(
                      l10n.baseShort,
                      _selectedFilter == 'base',
                    ),
                  },
                  onValueChanged: (val) {
                    if (val != null) setState(() => _selectedFilter = val);
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentLabel(String text, bool isSelected) {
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
}

class _MaterialsSliverBody extends ConsumerWidget {
  final ValueListenable<String> searchQueryListenable;
  final String selectedFilter;
  final Widget filterBar;

  const _MaterialsSliverBody({
    required this.searchQueryListenable,
    required this.selectedFilter,
    required this.filterBar,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final materialsAsync = ref.watch(materialsStreamProvider);

    return materialsAsync.when(
      data: (materials) {
        final lowStockCount = materials
            .where((m) => m.stockGrams <= 0.5)
            .length;
        final inStockCount = materials.length - lowStockCount;
        final byNote = selectedFilter == 'all'
            ? materials
            : materials
                  .where((m) => m.pyramidNote.toLowerCase() == selectedFilter)
                  .toList();

        return ValueListenableBuilder<String>(
          valueListenable: searchQueryListenable,
          builder: (context, searchQuery, _) {
            final filtered = fuzzyFilter<Material>(
              items: byNote,
              query: searchQuery,
              getters: [
                (m) => m.name,
                (m) => m.casNumber ?? '',
                (m) => m.botanicalName ?? '',
                (m) => m.odorProfilesJson,
              ],
            );

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: LiquidGlass(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: _buildOrganStatTile(
                              context,
                              label: l10n.vessels,
                              value: '${materials.length}',
                              color: AppColors.label.resolveFrom(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LiquidGlass(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: _buildOrganStatTile(
                              context,
                              label: l10n.inStock,
                              value: '$inStockCount',
                              color: AppColors.naturalGreen.resolveFrom(
                                context,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LiquidGlass(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            child: _buildOrganStatTile(
                              context,
                              label: l10n.lowStock,
                              value: '$lowStockCount',
                              showDot: lowStockCount > 0,
                              color: lowStockCount > 0
                                  ? AppColors.accent.resolveFrom(context)
                                  : AppColors.secondaryLabel.resolveFrom(
                                      context,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: filterBar),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CupertinoIcons.square_stack_3d_up_slash,
                            size: 48,
                            color: AppColors.tertiaryLabel.resolveFrom(context),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            materials.isEmpty
                                ? l10n.noRawMaterialsYet
                                : l10n.noMatchingMaterials,
                            style: AppTypography.headline(context),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            materials.isEmpty
                                ? l10n.tapPlusMaterial
                                : l10n.tryAdjustingSearch,
                            style: AppTypography.subheadline(context),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                    sliver: SliverToBoxAdapter(
                      child: LiquidGlass(
                        isContentLayer: true,
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            for (var idx = 0; idx < filtered.length; idx++) ...[
                              if (idx > 0)
                                Container(
                                  height: 0.5,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  color: AppColors.separator
                                      .resolveFrom(context)
                                      .withValues(alpha: 0.35),
                                ),
                              _buildMaterialCard(context, filtered[idx]),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
      loading: () => const MaterialsSkeletonSliver(),
      error: (err, _) =>
          SliverFillRemaining(child: Center(child: Text('Error: $err'))),
    );
  }

  Widget _buildOrganStatTile(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
    bool showDot = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: AppTypography.precisionNumber(
                context,
                fontSize: 19,
              ).copyWith(color: color),
            ),
            if (showDot)
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: AppColors.accent.resolveFrom(context),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: AppColors.secondaryLabel.resolveFrom(context),
          ),
        ),
      ],
    );
  }

  Widget _buildMaterialCard(BuildContext context, Material item) {
    final l10n = context.l10n;
    Color noteColor;
    String noteTitle;
    switch (item.pyramidNote.toLowerCase()) {
      case 'top':
        noteColor = AppColors.accent.resolveFrom(context);
        noteTitle = l10n.topNote;
        break;
      case 'heart':
        noteColor = AppColors.naturalGreen.resolveFrom(context);
        noteTitle = l10n.heartNote;
        break;
      case 'base':
      default:
        noteColor = AppColors.secondaryLabel.resolveFrom(context);
        noteTitle = l10n.baseNote;
        break;
    }

    final solventName = item.defaultSolvent?.split(' ')[0] ?? 'Neat';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (ctx) => MaterialDetailSheet(material: item),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.atelierCardTitle(
                            context,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: Text(
                      '$noteTitle • ${item.dilutionPercent.toStringAsFixed(0)}% in $solventName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item.stockGrams.toStringAsFixed(1)} g',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: item.stockGrams <= 0.5
                          ? AppColors.accentInk.resolveFrom(context)
                          : AppColors.label.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.casNumber != null && item.casNumber!.isNotEmpty
                        ? item.casNumber!
                        : '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: AppColors.tertiaryLabel.resolveFrom(context),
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
}
