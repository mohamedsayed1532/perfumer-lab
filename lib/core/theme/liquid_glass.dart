import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';

/// Optical Liquid Glass surface powered by `liquid_glass_widgets` (`GlassContainer`).
class LiquidGlass extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool hasSpecularBorder;
  final double borderWidth;
  final List<BoxShadow>? customShadow;
  final double? tintAmount;
  final bool useShader;

  const LiquidGlass({
    super.key,
    required this.child,
    this.blurSigma = 24.0,
    this.borderRadius,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.hasSpecularBorder = true,
    this.borderWidth = 0.75,
    this.customShadow,
    this.tintAmount,
    this.useShader = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(20);
    final resolvedRadius = radius.resolve(Directionality.of(context)).topLeft.x;
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    final shadows = customShadow ??
        (isDark
            ? const [
                BoxShadow(
                  color: Color(0x40000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x140F172A),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]);

    if (!useShader) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          gradient: backgroundColor == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0x8A182436),
                          Color(0x6B121B2B),
                        ]
                      : const [
                          Color(0xCCFFFFFF),
                          Color(0x9EFFFFFF),
                        ],
                )
              : null,
          borderRadius: radius,
          border: hasSpecularBorder
              ? Border.all(
                  color: borderColor ??
                      (isDark
                          ? const Color(0x33FFFFFF)
                          : const Color(0xCCFFFFFF)),
                  width: borderWidth,
                )
              : null,
          boxShadow: shadows,
        ),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      );
    }

    final glassColor = backgroundColor ??
        (isDark ? const Color(0x28182436) : const Color(0x4DFFFFFF));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows,
      ),
      child: GlassContainer(
        useOwnLayer: true,
        quality: GlassQuality.minimal,
        padding: padding ?? EdgeInsets.zero,
        shape: LiquidRoundedSuperellipse(borderRadius: resolvedRadius),
        settings: LiquidGlassSettings(
          blur: (blurSigma * 0.45).clamp(4.0, 20.0),
          glassColor: glassColor,
          specularSharpness: GlassSpecularSharpness.medium,
        ),
        child: child,
      ),
    );
  }
}

/// Atmospheric ambient canvas giving `GlassContainer` and `GlassTabBar`
/// rich color & depth gradients to refract behind cards and navigation pills.
class LiquidGlassBackground extends StatelessWidget {
  final Widget child;
  const LiquidGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF070D18),
                  Color(0xFF0B1424),
                  Color(0xFF08111D),
                ]
              : const [
                  Color(0xFFE7F0FA),
                  Color(0xFFF2F7FC),
                  Color(0xFFE8F4F2),
                ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: IgnorePointer(
              child: Stack(
                children: [
                  Positioned(
                    top: -90,
                    left: -70,
                    child: _AmbientGlowOrb(
                      size: 320,
                      color: isDark
                          ? const Color(0x3D0EA5E9)
                          : const Color(0x3838BDF8),
                    ),
                  ),
                  Positioned(
                    top: 210,
                    right: -100,
                    child: _AmbientGlowOrb(
                      size: 300,
                      color: isDark
                          ? const Color(0x2E10B981)
                          : const Color(0x2B34D399),
                    ),
                  ),
                  Positioned(
                    bottom: -80,
                    left: -40,
                    child: _AmbientGlowOrb(
                      size: 310,
                      color: isDark
                          ? const Color(0x2E6366F1)
                          : const Color(0x2460A5FA),
                    ),
                  ),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientGlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}

enum LiquidGlassButtonStyle { primary, secondary, destructive }

/// Frosted/tinted Liquid Glass capsule button for primary, secondary, and destructive actions.
class LiquidGlassButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final LiquidGlassButtonStyle style;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final double minHeight;

  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style = LiquidGlassButtonStyle.secondary,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.borderRadius,
    this.minHeight = 44.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(14);
    final accent = AppColors.accent.resolveFrom(context);
    final accentInk = AppColors.accentInk.resolveFrom(context);
    final resolvedRed = CupertinoColors.systemRed.resolveFrom(context);

    final Gradient gradient;
    final Color borderColor;
    final List<BoxShadow> shadows;
    final Color foregroundColor;

    switch (style) {
      case LiquidGlassButtonStyle.primary:
        gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  accent.withValues(alpha: 0.94),
                  accent.withValues(alpha: 0.80),
                ]
              : [
                  accentInk,
                  accent,
                ],
        );
        borderColor = const Color(0x66FFFFFF);
        shadows = [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.28 : 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ];
        foregroundColor = AppColors.onAccent(context);
      case LiquidGlassButtonStyle.secondary:
        gradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0x7A223047), Color(0x52172133)]
              : const [Color(0xD9FFFFFF), Color(0xA6FFFFFF)],
        );
        borderColor =
            isDark ? const Color(0x38FFFFFF) : const Color(0xCCFFFFFF);
        shadows = isDark
            ? const [
                BoxShadow(
                  color: Color(0x28000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x100F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ];
        foregroundColor = isDark ? accent : accentInk;
      case LiquidGlassButtonStyle.destructive:
        gradient = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            resolvedRed.withValues(alpha: isDark ? 0.22 : 0.14),
            resolvedRed.withValues(alpha: isDark ? 0.14 : 0.09),
          ],
        );
        borderColor =
            resolvedRed.withValues(alpha: isDark ? 0.45 : 0.35);
        shadows = const [];
        foregroundColor =
            isDark ? const Color(0xFFFF6961) : const Color(0xFFB91C1C);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        borderRadius: radius,
        onPressed: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.45 : 1.0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: radius,
              border: Border.all(color: borderColor, width: 0.75),
              boxShadow: shadows,
            ),
            child: Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foregroundColor),
                  child: Center(widthFactor: 1, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Frosted Liquid Glass search capsule wrapping [CupertinoSearchTextField].
class LiquidGlassSearchField extends StatefulWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const LiquidGlassSearchField({
    super.key,
    this.controller,
    this.focusNode,
    required this.placeholder,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  State<LiquidGlassSearchField> createState() => _LiquidGlassSearchFieldState();
}

class _LiquidGlassSearchFieldState extends State<LiquidGlassSearchField> {
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final accent = AppColors.accent.resolveFrom(context);
    final node = _effectiveFocusNode;

    return ListenableBuilder(
      listenable: node,
      builder: (context, _) {
        final hasFocus = node.hasFocus;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0x731C273A), Color(0x52131C2B)]
                  : const [Color(0xCCFFFFFF), Color(0x99FFFFFF)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasFocus
                  ? accent.withValues(alpha: 0.85)
                  : (isDark
                      ? const Color(0x33FFFFFF)
                      : const Color(0xCCFFFFFF)),
              width: hasFocus ? 1.2 : 0.75,
            ),
            boxShadow: isDark
                ? const [
                    BoxShadow(
                      color: Color(0x28000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x0E0F172A),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
          ),
          child: CupertinoSearchTextField(
            controller: widget.controller,
            focusNode: node,
            placeholder: widget.placeholder,
            placeholderStyle: TextStyle(
              color: AppColors.tertiaryLabel.resolveFrom(context),
              fontSize: 14.5,
            ),
            style: TextStyle(
              color: AppColors.label.resolveFrom(context),
              fontSize: 14.5,
            ),
            itemColor: accent,
            decoration: const BoxDecoration(color: CupertinoColors.transparent),
            padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 8, 10),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
          ),
        );
      },
    );
  }
}

/// Frosted Liquid Glass track for [CupertinoSlidingSegmentedControl].
class LiquidGlassSegmentedControl<T extends Object> extends StatelessWidget {
  final T? groupValue;
  final Map<T, Widget> children;
  final ValueChanged<T?> onValueChanged;
  final Color? thumbColor;
  final EdgeInsetsGeometry padding;

  const LiquidGlassSegmentedControl({
    super.key,
    required this.groupValue,
    required this.children,
    required this.onValueChanged,
    this.thumbColor,
    this.padding = const EdgeInsets.all(3),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final resolvedThumb = thumbColor ??
        (isDark
            ? AppColors.accent.resolveFrom(context)
            : AppColors.accentInk.resolveFrom(context));
    final resolvedPadding = padding.resolve(Directionality.of(context));
    final segmentMinHeight =
        (44.0 - resolvedPadding.vertical).clamp(0.0, 44.0);

    final constrainedChildren = {
      for (final entry in children.entries)
        entry.key: ConstrainedBox(
          constraints: BoxConstraints(minHeight: segmentMinHeight),
          child: Center(
            widthFactor: 1,
            child: DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: entry.value,
            ),
          ),
        ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0x66162133), Color(0x47101827)]
              : const [Color(0xB8EEF4FA), Color(0x8CE2ECF5)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0x2EFFFFFF) : const Color(0x260F172A),
          width: 0.75,
        ),
        boxShadow: isDark
            ? const [
                BoxShadow(
                  color: Color(0x24000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x0C0F172A),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<T>(
          groupValue: groupValue,
          thumbColor: resolvedThumb,
          backgroundColor: CupertinoColors.transparent,
          padding: resolvedPadding,
          children: constrainedChildren,
          onValueChanged: onValueChanged,
        ),
      ),
    );
  }
}
