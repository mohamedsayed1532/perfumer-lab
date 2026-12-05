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

class ReadyOilsScreen extends ConsumerWidget {
  const ReadyOilsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              trailing: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => _openSheet(context),
                child: Icon(
                  CupertinoIcons.add,
                  size: 26,
                  color: AppColors.accent.resolveFrom(context),
                ),
              ),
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

              return SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final oil = oils[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () => _openSheet(context, existing: oil),
                          child: LiquidGlass(
                            padding: const EdgeInsets.all(16),
                            borderRadius: BorderRadius.circular(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        oil.name,
                                        style: AppTypography.atelierCardTitle(
                                            context,
                                            fontSize: 18),
                                      ),
                                    ),
                                    Text(
                                      '\u200E${oil.stockGrams.toStringAsFixed(1)} g',
                                      style: AppTypography.precisionNumber(
                                          context,
                                          fontSize: 17),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.supplierLotLine(
                                    oil.supplier ?? '—',
                                    oil.lotNumber ?? 'N/A',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.secondaryLabel
                                        .resolveFrom(context),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    LiquidGlassButton(
                                      style: LiquidGlassButtonStyle.secondary,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      borderRadius: BorderRadius.circular(12),
                                      onPressed: () =>
                                          _openSheet(context, existing: oil),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            CupertinoIcons.pencil,
                                            size: 14,
                                            color: AppColors.accent
                                                .resolveFrom(context),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            l10n.edit,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.accent
                                                  .resolveFrom(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: LiquidGlassButton(
                                        style: LiquidGlassButtonStyle.primary,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 8),
                                        borderRadius: BorderRadius.circular(12),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            CupertinoPageRoute(
                                              builder: (ctx) =>
                                                  FoDilutionCalculatorSheet(
                                                      selectedOil: oil),
                                            ),
                                          );
                                        },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              CupertinoIcons.flame_fill,
                                              size: 14,
                                              color: AppColors.onAccent(context),
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                l10n.diluteAndBottle,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.onAccent(
                                                      context),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: oils.length,
                  ),
                ),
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
