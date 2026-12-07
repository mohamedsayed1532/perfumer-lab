import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

/// Lightweight, reduce-motion-aware shimmer container for Liquid Glass skeletons.
class GlassSkeletonPulse extends StatefulWidget {
  final Widget Function(BuildContext context, Color fillColor) builder;

  const GlassSkeletonPulse({super.key, required this.builder});

  @override
  State<GlassSkeletonPulse> createState() => _GlassSkeletonPulseState();
}

class _GlassSkeletonPulseState extends State<GlassSkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_controller.isAnimating) {
        _controller.stop();
      }
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final baseColor = isDark ? CupertinoColors.white : CupertinoColors.black;

    if (reduceMotion) {
      return widget.builder(context, baseColor.withValues(alpha: 0.12));
    }

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final alpha = 0.07 + (_controller.value * 0.11);
          return widget.builder(context, baseColor.withValues(alpha: alpha));
        },
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final Color color;
  final double? width;
  final double height;
  final double radius;

  const _SkeletonBox({
    required this.color,
    required this.height,
    this.width,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton loading sliver matching [FormulasListScreen].
class FormulasSkeletonSliver extends StatelessWidget {
  const FormulasSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: GlassSkeletonPulse(
        builder: (context, fill) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              LiquidGlass(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(child: _SkeletonBox(color: fill, height: 54)),
                    const SizedBox(width: 8),
                    Expanded(child: _SkeletonBox(color: fill, height: 54)),
                    const SizedBox(width: 8),
                    Expanded(child: _SkeletonBox(color: fill, height: 54)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _SkeletonBox(color: fill, height: 38, radius: 12),
              const SizedBox(height: 12),
              for (int i = 0; i < 4; i++) ...[
                LiquidGlass(
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _SkeletonBox(color: fill, width: 150, height: 18),
                          _SkeletonBox(
                              color: fill, width: 78, height: 22, radius: 11),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _SkeletonBox(color: fill, width: 120, height: 12),
                      const SizedBox(height: 14),
                      _SkeletonBox(color: fill, height: 8, radius: 4),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _SkeletonBox(
                              color: fill, width: 88, height: 34, radius: 10),
                          const SizedBox(width: 8),
                          _SkeletonBox(
                              color: fill, width: 96, height: 34, radius: 10),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton loading sliver matching [MaterialsListScreen].
class MaterialsSkeletonSliver extends StatelessWidget {
  const MaterialsSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: GlassSkeletonPulse(
        builder: (context, fill) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              LiquidGlass(
                borderRadius: BorderRadius.circular(14),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(child: _SkeletonBox(color: fill, height: 48)),
                    const SizedBox(width: 8),
                    Expanded(child: _SkeletonBox(color: fill, height: 48)),
                    const SizedBox(width: 8),
                    Expanded(child: _SkeletonBox(color: fill, height: 48)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < 6; i++) ...[
                LiquidGlass(
                  borderRadius: BorderRadius.circular(16),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      _SkeletonBox(
                          color: fill, width: 40, height: 40, radius: 12),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SkeletonBox(color: fill, width: 145, height: 15),
                            const SizedBox(height: 8),
                            _SkeletonBox(color: fill, width: 105, height: 11),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _SkeletonBox(color: fill, width: 58, height: 15),
                          const SizedBox(height: 6),
                          _SkeletonBox(color: fill, width: 72, height: 11),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-page skeleton placeholder for FormulaDetail & secondary material/formula pages.
class GlassListSkeletonPage extends StatelessWidget {
  final bool withNavigationBar;
  const GlassListSkeletonPage({super.key, this.withNavigationBar = false});

  @override
  Widget build(BuildContext context) {
    final body = GlassSkeletonPulse(
      builder: (context, fill) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          LiquidGlass(
            borderRadius: BorderRadius.circular(14),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBox(color: fill, width: 130, height: 12),
                const SizedBox(height: 10),
                _SkeletonBox(color: fill, width: 200, height: 26),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SkeletonBox(color: fill, height: 64, radius: 14),
          const SizedBox(height: 16),
          for (int i = 0; i < 5; i++) ...[
            LiquidGlass(
              borderRadius: BorderRadius.circular(14),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _SkeletonBox(color: fill, width: 36, height: 36, radius: 10),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SkeletonBox(color: fill, width: 140, height: 14),
                        const SizedBox(height: 7),
                        _SkeletonBox(color: fill, width: 95, height: 11),
                      ],
                    ),
                  ),
                  _SkeletonBox(color: fill, width: 64, height: 16),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );

    if (!withNavigationBar) return body;
    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
        ),
        child: SafeArea(child: body),
      ),
    );
  }
}
