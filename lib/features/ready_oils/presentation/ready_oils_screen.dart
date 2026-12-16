import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import '../data/ready_oils_repository.dart';
import 'fo_dilution_calculator_sheet.dart';
import 'create_or_edit_ready_oil_sheet.dart';

class ReadyOilsScreen extends ConsumerStatefulWidget {
  const ReadyOilsScreen({super.key});

  @override
  ConsumerState<ReadyOilsScreen> createState() => _ReadyOilsScreenState();
}

class _ReadyOilsScreenState extends ConsumerState<ReadyOilsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final readyOilsAsync = ref.watch(readyOilsStreamProvider);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              largeTitle: Text(l10n.readyOilsTitle),
            ),
          readyOilsAsync.when(
            data: (oils) {
              if (oils.isEmpty) {
                return SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.drop,
                          size: 48,
                          color: AppColors.tertiaryLabel.resolveFrom(context),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.noReadyOilsYet,
                          style: AppTypography.headline(context),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.tapPlusReadyOil,
                          style: AppTypography.subheadline(context),
                        ),
                        const SizedBox(height: 16),
                        CupertinoButton.filled(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          borderRadius: BorderRadius.circular(12),
                          onPressed: () => _openSheet(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.add,
                                  size: 18, color: AppColors.onAccent(context)),
                              const SizedBox(width: 6),
                              Text(
                                l10n.addReadyOil,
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
                );
              }

              final q = _searchQuery.trim().toLowerCase();
              final filteredOils = q.isEmpty
                  ? oils
                  : oils
                      .where((o) =>
                          o.name.toLowerCase().contains(q) ||
                          (o.supplier?.toLowerCase().contains(q) ?? false))
                      .toList();

              return SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: LiquidGlassSearchField(
                        placeholder: '${l10n.readyOilsTitle}...',
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: LiquidGlass(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${oils.length}',
                                    style: AppTypography.precisionNumber(
                                        context,
                                        fontSize: 22),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.readyOilsTitle,
                                    maxLines: 1,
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
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: LiquidGlass(
                              padding: const EdgeInsets.all(14),
                              borderRadius: BorderRadius.circular(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '\u200E${oils.fold<double>(0, (s, o) => s + o.stockGrams).toStringAsFixed(1)} g',
                                    style: AppTypography.precisionNumber(
                                      context,
                                      fontSize: 22,
                                    ).copyWith(
                                        color: AppColors.accentInk
                                            .resolveFrom(context)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.inStock,
                                    maxLines: 1,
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
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                    sliver: SliverToBoxAdapter(
                      child: LiquidGlass(
                        isContentLayer: true,
                        padding: EdgeInsets.zero,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            if (filteredOils.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  l10n.noMatchingMaterials,
                                  style: AppTypography.subheadline(context),
                                ),
                              ),
                            for (var idx = 0; idx < filteredOils.length; idx++) ...[
                              if (idx > 0)
                                Container(
                                  height: 0.5,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 14),
                                  color: AppColors.separator
                                      .resolveFrom(context)
                                      .withValues(alpha: 0.35),
                                ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _openSheet(context,
                                    existing: filteredOils[idx]),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 13),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              filteredOils[idx].name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography
                                                  .atelierCardTitle(context,
                                                      fontSize: 16.5),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${filteredOils[idx].supplier ?? '—'} • \u200E${filteredOils[idx].stockGrams.toStringAsFixed(1)} g',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: AppColors.secondaryLabel
                                                    .resolveFrom(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      LiquidGlassButton(
                                        style: LiquidGlassButtonStyle.secondary,
                                        minHeight: 30,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 4),
                                        borderRadius: BorderRadius.circular(15),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            CupertinoPageRoute(
                                              builder: (ctx) =>
                                                  FoDilutionCalculatorSheet(
                                                      selectedOil:
                                                          filteredOils[idx]),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          l10n.diluteAndBottle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.accentInk
                                                .resolveFrom(context),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator()),
            ),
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

  void _openSheet(BuildContext context, {ReadyOil? existing}) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (ctx) => CreateOrEditReadyOilSheet(existing: existing),
      ),
    );
  }
}
