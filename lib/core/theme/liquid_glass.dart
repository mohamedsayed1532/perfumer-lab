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
  final bool isContentLayer;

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
    this.isContentLayer = false,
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
      final content =
          padding != null ? Padding(padding: padding!, child: child) : child;

      if (isContentLayer) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ??
                (isDark
                    ? const Color(0x52121B2E)
                    : const Color(0xBDFFFFFF)),
            borderRadius: radius,
            border: Border.all(
              color: borderColor ??
                  AppColors.cardBorder
                      .resolveFrom(context)
                      .withValues(alpha: isDark ? 0.55 : 0.75),
              width: 0.55,
            ),
            boxShadow: shadows,
          ),
          child: content,
        );
      }

      return DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          gradient: backgroundColor == null
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0x70111D33),
                          Color(0x4709111F),
                        ]
                      : const [
                          Color(0xB8FFFFFF),
                          Color(0x82F7F3EA),
                        ],
                )
              : null,
          borderRadius: radius,
          boxShadow: shadows,
        ),
        child: hasSpecularBorder
            ? CustomPaint(
                foregroundPainter: _SpecularRimPainter(
                  radius: resolvedRadius,
                  borderWidth: borderWidth,
                  borderColor: borderColor,
                  isDark: isDark,
                ),
                child: content,
              )
            : content,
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

class _SpecularRimPainter extends CustomPainter {
  final double radius;
  final double borderWidth;
  final Color? borderColor;
  final bool isDark;

  const _SpecularRimPainter({
    required this.radius,
    required this.borderWidth,
    required this.borderColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(borderWidth / 2),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    if (borderColor != null) {
      paint.color = borderColor!;
    } else {
      paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0x73FFFFFF),
                Color(0x22FFFFFF),
                Color(0x3DFFFFFF),
              ]
            : const [
                Color(0xFFFFFFFF),
                Color(0x99FFFFFF),
                Color(0xCCFFFFFF),
              ],
      ).createShader(rect);
    }
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _SpecularRimPainter old) =>
      old.radius != radius ||
      old.borderWidth != borderWidth ||
      old.borderColor != borderColor ||
      old.isDark != isDark;
}

/// Static sculptural ambient canvas giving `LiquidGlass`, `GlassContainer`, and
/// `GlassTabBar` rich amber, sapphire, and emerald light curves to refract.
class LiquidGlassBackground extends StatelessWidget {
  final Widget child;
  const LiquidGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LiquidGlassBackdropPainter(isDark: isDark),
              isComplex: true,
              willChange: false,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _LiquidGlassBackdropPainter extends CustomPainter {
  final bool isDark;
  const _LiquidGlassBackdropPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Warm Obsidian-Amber (dark) or Champagne-Mist (light) studio base.
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
                Color(0xFF06070B),
                Color(0xFF120D08),
                Color(0xFF0A0D15),
              ]
            : const [
                Color(0xFFF6F2EA),
                Color(0xFFFAF7F2),
                Color(0xFFEDF2F8),
              ],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    // 2. Warm studio radial amber centerpiece & subtle cool balance orbs.
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.24, size.height * 0.16),
      radius: size.width * 0.68,
      color: isDark ? const Color(0x47D97706) : const Color(0x40F59E0B),
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.85, size.height * 0.48),
      radius: size.width * 0.52,
      color: isDark ? const Color(0x1F38BDF8) : const Color(0x2B38BDF8),
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.18, size.height * 0.84),
      radius: size.width * 0.56,
      color: isDark ? const Color(0x29B45309) : const Color(0x28FBBF24),
    );

    // 3. Subtle curved amber-dusk glass-refraction ribbons.
    final upperRibbon = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.26)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.14,
        size.width * 0.64,
        size.height * 0.40,
        size.width * 1.12,
        size.height * 0.22,
      )
      ..lineTo(size.width * 1.12, size.height * 0.44)
      ..cubicTo(
        size.width * 0.62,
        size.height * 0.60,
        size.width * 0.26,
        size.height * 0.34,
        -size.width * 0.1,
        size.height * 0.46,
      )
      ..close();
    canvas.drawPath(
      upperRibbon,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0x29F59E0B),
                  Color(0x1438BDF8),
                  Color(0x0D10B981),
                ]
              : const [
                  Color(0x38FBBF24),
                  Color(0x2460A5FA),
                  Color(0x1A34D399),
                ],
        ).createShader(rect),
    );

    final lowerRibbon = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.66)
      ..cubicTo(
        size.width * 0.32,
        size.height * 0.54,
        size.width * 0.70,
        size.height * 0.82,
        size.width * 1.12,
        size.height * 0.64,
      )
      ..lineTo(size.width * 1.12, size.height * 0.88)
      ..cubicTo(
        size.width * 0.68,
        size.height * 1.02,
        size.width * 0.30,
        size.height * 0.74,
        -size.width * 0.1,
        size.height * 0.86,
      )
      ..close();
    canvas.drawPath(
      lowerRibbon,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: isDark
              ? const [
                  Color(0x1F92400E),
                  Color(0x140EA5E9),
                  Color(0x24D97706),
                ]
              : const [
                  Color(0x22A78BFA),
                  Color(0x2438BDF8),
                  Color(0x2AF59E0B),
                ],
        ).createShader(rect),
    );
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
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
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  accent.withValues(alpha: 0.84),
                  accent.withValues(alpha: 0.62),
                ]
              : [
                  accentInk.withValues(alpha: 0.92),
                  accent.withValues(alpha: 0.80),
                ],
        );
        borderColor = const Color(0x88FFFFFF);
        shadows = [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.34 : 0.22),
            blurRadius: 14,
            offset: const Offset(0, 4),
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

  /// High-contrast label color matching the translucent amber active thumb.
  static Color selectedTextColor(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return isDark ? const Color(0xFFFDE68A) : const Color(0xFF78350F);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final resolvedThumb = thumbColor ??
        (isDark ? const Color(0x42F59E0B) : const Color(0x2EB45309));
    final resolvedPadding = padding.resolve(Directionality.of(context));
    final segmentMinHeight =
        (44.0 - resolvedPadding.vertical).clamp(0.0, 44.0);
    final selectedColor = selectedTextColor(context);
    final unselectedColor = AppColors.label.resolveFrom(context);

    final constrainedChildren = {
      for (final entry in children.entries)
        entry.key: ConstrainedBox(
          constraints: BoxConstraints(minHeight: segmentMinHeight),
          child: Center(
            widthFactor: 1,
            child: DefaultTextStyle.merge(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: entry.key == groupValue ? selectedColor : unselectedColor,
                fontWeight: entry.key == groupValue
                    ? FontWeight.w600
                    : FontWeight.w500,
              ),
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

/// Tactile Liquid Glass slide-to-confirm capsule preventing accidental taps at the lab bench.
class LiquidGlassSlideAction extends StatefulWidget {
  final String label;
  final Future<void> Function() onSlideComplete;

  const LiquidGlassSlideAction({
    super.key,
    required this.label,
    required this.onSlideComplete,
  });

  @override
  State<LiquidGlassSlideAction> createState() => _LiquidGlassSlideActionState();
}

class _LiquidGlassSlideActionState extends State<LiquidGlassSlideAction> {
  double _progress = 0.0;
  bool _busy = false;

  Future<void> _complete() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onSlideComplete();
    } finally {
      if (mounted) {
        setState(() {
          _progress = 0.0;
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final accent = AppColors.accent.resolveFrom(context);
    const height = 54.0;
    const thumbSize = 44.0;
    const pad = 5.0;

    return Semantics(
      button: true,
      label: widget.label,
      onTap: _busy ? null : _complete,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxTravel =
              (constraints.maxWidth - thumbSize - pad * 2).clamp(1.0, 1000.0);
          final thumbOffset = pad + _progress * maxTravel;

          return Container(
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: LinearGradient(
                colors: isDark
                    ? [
                        accent.withValues(alpha: 0.28),
                        const Color(0x55132036),
                      ]
                    : [
                        accent.withValues(alpha: 0.20),
                        const Color(0xCCFFFFFF),
                      ],
              ),
              border: Border.all(
                color: accent.withValues(alpha: isDark ? 0.65 : 0.45),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 56),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.label.resolveFrom(context),
                    ),
                  ),
                ),
                Positioned(
                  left: isRtl ? null : thumbOffset,
                  right: isRtl ? thumbOffset : null,
                  child: GestureDetector(
                    key: const ValueKey('liquid_glass_slide_thumb'),
                    onHorizontalDragUpdate: _busy
                        ? null
                        : (details) {
                            final delta = isRtl
                                ? -details.delta.dx
                                : details.delta.dx;
                            setState(() {
                              _progress =
                                  (_progress + delta / maxTravel).clamp(0.0, 1.0);
                            });
                          },
                    onHorizontalDragEnd: _busy
                        ? null
                        : (_) {
                            if (_progress >= 0.80) {
                              _complete();
                            } else {
                              setState(() => _progress = 0.0);
                            }
                          },
                    child: Container(
                      width: thumbSize,
                      height: thumbSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.45),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: _busy
                          ? CupertinoActivityIndicator(
                              color: AppColors.onAccent(context),
                            )
                          : Icon(
                              isRtl
                                  ? CupertinoIcons.chevron_left_2
                                  : CupertinoIcons.chevron_right_2,
                              size: 18,
                              color: AppColors.onAccent(context),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
