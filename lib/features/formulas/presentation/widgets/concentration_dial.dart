import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/lab_motion.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';

/// Tactile Liquid Glass radial concentration dial (1% - 40%) with EdC/EdT/EdP/Extrait presets.
class ConcentrationDial extends StatelessWidget {
  final double valuePercent;
  final ValueChanged<double> onChanged;

  const ConcentrationDial({
    super.key,
    required this.valuePercent,
    required this.onChanged,
  });

  static const _presets = <(String, double)>[
    ('EdC 5%', 5),
    ('EdT 12%', 12),
    ('EdP 20%', 20),
    ('Extrait 30%', 30),
  ];

  String _tierLabel(double pct) {
    if (pct <= 7) return 'Eau de Cologne';
    if (pct <= 15) return 'Eau de Toilette';
    if (pct <= 24) return 'Eau de Parfum';
    return 'Extrait de Parfum';
  }

  @override
  Widget build(BuildContext context) {
    final clamped = valuePercent.clamp(1.0, 40.0);
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final accent = AppColors.accent.resolveFrom(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 184,
          height: 184,
          child: LiquidGlass(
            borderRadius: BorderRadius.circular(92),
            padding: const EdgeInsets.all(14),
            child: CustomPaint(
              painter: _DialArcPainter(
                fraction: (clamped - 1.0) / 39.0,
                accent: accent,
                trackColor: isDark
                    ? const Color(0x2EFFFFFF)
                    : const Color(0x240F172A),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${clamped.round()}%',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.label.resolveFrom(context),
                      ),
                    ),
                    Text(
                      _tierLabel(clamped),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: CupertinoSlider(
            min: 1,
            max: 40,
            divisions: 39,
            value: clamped,
            activeColor: accent,
            onChanged: (v) {
              LabHaptics.selection();
              onChanged(v.roundToDouble());
            },
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: _presets.map((preset) {
            final selected = (clamped.round() - preset.$2).abs() < 0.5;
            return GestureDetector(
              onTap: () {
                LabHaptics.selection();
                onChanged(preset.$2);
              },
              child: LiquidGlass(
                borderRadius: BorderRadius.circular(18),
                backgroundColor: selected
                    ? accent.withValues(alpha: isDark ? 0.28 : 0.16)
                    : null,
                borderColor: selected ? accent : null,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Text(
                  preset.$1,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? accent
                        : AppColors.label.resolveFrom(context),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _DialArcPainter extends CustomPainter {
  final double fraction;
  final Color accent;
  final Color trackColor;

  const _DialArcPainter({
    required this.fraction,
    required this.accent,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    const startAngle = math.pi * 0.75;
    const sweepTotal = math.pi * 1.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal,
      false,
      trackPaint,
    );

    final activePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepTotal * fraction.clamp(0.0, 1.0),
      false,
      activePaint,
    );

    // Subtle radial tick marks around the dial.
    final tickPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 1.2;
    const tickCount = 24;
    for (var i = 0; i <= tickCount; i++) {
      final angle = startAngle + sweepTotal * (i / tickCount);
      final inner = Offset(
        center.dx + (radius - 12) * math.cos(angle),
        center.dy + (radius - 12) * math.sin(angle),
      );
      final outer = Offset(
        center.dx + (radius - 7) * math.cos(angle),
        center.dy + (radius - 7) * math.sin(angle),
      );
      canvas.drawLine(inner, outer, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DialArcPainter old) =>
      old.fraction != fraction ||
      old.accent != accent ||
      old.trackColor != trackColor;
}

/// Concentric Liquid Glass hero concentration ring matching the Apple HIG showcase dial.
class ConcentrationDialRing extends StatelessWidget {
  final double valuePercent;
  const ConcentrationDialRing({super.key, required this.valuePercent});

  String _shortTier(double pct) {
    if (pct <= 7) return 'EdC';
    if (pct <= 15) return 'EdT';
    if (pct <= 24) return 'EdP';
    return 'Extrait';
  }

  @override
  Widget build(BuildContext context) {
    final clamped = valuePercent.clamp(1.0, 40.0);
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    final accent = AppColors.accent.resolveFrom(context);

    final targetFraction = (clamped - 1.0) / 39.0;
    final trackColor =
        isDark ? const Color(0x33FFFFFF) : const Color(0x240F172A);

    return SizedBox(
      width: 172,
      height: 172,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(86),
        padding: const EdgeInsets.all(10),
        customShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.16 : 0.10),
            blurRadius: 28,
            spreadRadius: 2,
          ),
        ],
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: targetFraction),
          duration: LabMotion.duration(context, LabMotion.dial),
          curve: LabMotion.curve,
          builder: (context, animatedFraction, child) => CustomPaint(
            painter: _DialArcPainter(
              fraction: animatedFraction,
              accent: accent,
              trackColor: trackColor,
            ),
            child: child,
          ),
          child: Center(
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(56),
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: 102,
                height: 102,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${clamped.round()}%',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.label.resolveFrom(context),
                        ),
                      ),
                      Text(
                        _shortTier(clamped),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
