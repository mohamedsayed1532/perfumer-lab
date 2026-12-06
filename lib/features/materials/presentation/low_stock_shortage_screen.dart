import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/glass_skeleton.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

class LowStockShortageScreen extends ConsumerStatefulWidget {
  const LowStockShortageScreen({super.key});

  @override
  ConsumerState<LowStockShortageScreen> createState() =>
      _LowStockShortageScreenState();
}

class _LowStockShortageScreenState
    extends ConsumerState<LowStockShortageScreen> {
  int _thresholdGrams = 10;

  @override
  Widget build(BuildContext context) {
    final materialsAsync = ref.watch(materialsStreamProvider);
    final accent = AppColors.accent.resolveFrom(context);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: const Text('Low-Stock Shopping List'),
          trailing: materialsAsync.maybeWhen(
            data: (materials) {
              final low = materials
                  .where((m) => m.stockGrams <= _thresholdGrams)
                  .toList()
                ..sort((a, b) => a.stockGrams.compareTo(b.stockGrams));
              if (low.isEmpty) return null;
              return CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  final lines = low
                      .map((m) =>
                          '- ${m.name} (${m.casNumber ?? "No CAS"}): ${m.stockGrams.toStringAsFixed(1)} g left')
                      .join('\n');
                  SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Perfumer Lab — Low Stock (<=${_thresholdGrams.toStringAsFixed(0)} g)\n\n$lines',
                      subject: 'Raw Materials Restock List',
                    ),
                  );
                },
                child: Icon(CupertinoIcons.share, color: accent),
              );
            },
            orElse: () => null,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: LiquidGlassSegmentedControl<int>(
                  groupValue: _thresholdGrams,
                  children: const {
                    5: Text('<= 5 g'),
                    10: Text('<= 10 g'),
                    25: Text('<= 25 g'),
                  },
                  onValueChanged: (v) {
                    if (v != null) setState(() => _thresholdGrams = v);
                  },
                ),
              ),
              Expanded(
                child: materialsAsync.when(
                  loading: () => const GlassListSkeletonPage(),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (materials) {
                    final low = materials
                        .where((m) => m.stockGrams <= _thresholdGrams)
                        .toList()
                      ..sort((a, b) => a.stockGrams.compareTo(b.stockGrams));
                    if (low.isEmpty) {
                      return Center(
                        child: Text(
                          'All materials are above ${_thresholdGrams.toStringAsFixed(0)} g.',
                          style: AppTypography.subheadline(context),
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                      itemCount: low.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final m = low[index];
                        final isEmpty = m.stockGrams <= 0.01;
                        return LiquidGlass(
                          borderRadius: BorderRadius.circular(12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.name,
                                      style: AppTypography.headline(context),
                                    ),
                                    if (m.casNumber != null &&
                                        m.casNumber!.isNotEmpty)
                                      Text(
                                        'CAS ${m.casNumber}',
                                        style: AppTypography.caption1(context),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                '${m.stockGrams.toStringAsFixed(1)} g',
                                style: AppTypography.monoData(
                                  context,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isEmpty
                                      ? CupertinoColors.systemRed
                                      : CupertinoColors.systemOrange,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
