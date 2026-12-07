import 'dart:math' as math;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';

class OdorRadarAxis {
  final String label;
  final double value; // 0..1 normalized
  const OdorRadarAxis({required this.label, required this.value});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OdorRadarAxis &&
        other.label == label &&
        other.value == value;
  }

  @override
  int get hashCode => Object.hash(label, value);
}

/// Lightweight custom-painted Radar Chart for a formula's dominant odor families.
class OdorRadarChart extends StatelessWidget {
  final List<OdorRadarAxis> axes;
  final double size;

  const OdorRadarChart({
    super.key,
    required this.axes,
    this.size = 210,
  });

  /// Exposes [_OdorRadarPainter] creation to unit tests verifying `shouldRepaint`.
  @visibleForTesting
  static CustomPainter createPainter({
    required List<OdorRadarAxis> axes,
    required Color accent,
    required Color gridColor,
    required TextStyle labelStyle,
    TextDirection textDirection = TextDirection.ltr,
  }) =>
      _OdorRadarPainter(
        axes: axes,
        accent: accent,
        gridColor: gridColor,
        labelStyle: labelStyle,
        textDirection: textDirection,
      );

  @override
  Widget build(BuildContext context) {
    if (axes.length < 3) return const SizedBox.shrink();
    final accent = AppColors.accent.resolveFrom(context);
    final gridColor =
        AppColors.secondaryLabel.resolveFrom(context).withValues(alpha: 0.25);
    final labelStyle = AppTypography.caption1(context).copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.label.resolveFrom(context),
    );

    return SizedBox(
      width: double.infinity,
      height: size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OdorRadarPainter(
            axes: axes,
            accent: accent,
            gridColor: gridColor,
            labelStyle: labelStyle,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _OdorRadarPainter extends CustomPainter {
  final List<OdorRadarAxis> axes;
  final Color accent;
  final Color gridColor;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final Paint _gridPaint;
  final Paint _fillPaint;
  final Paint _strokePaint;

  _OdorRadarPainter({
    required this.axes,
    required this.accent,
    required this.gridColor,
    required this.labelStyle,
    this.textDirection = TextDirection.ltr,
  })  : _gridPaint = Paint()
          ..color = gridColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
        _fillPaint = Paint()
          ..color = accent.withValues(alpha: 0.28)
          ..style = PaintingStyle.fill,
        _strokePaint = Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.28;
    final n = axes.length;

    // 3 concentric rings
    for (int ring = 1; ring <= 3; ring++) {
      final r = radius * (ring / 3);
      final path = Path();
      for (int i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final pt = Offset(
          center.dx + r * math.cos(angle),
          center.dy + r * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, _gridPaint);
    }

    // Spokes & labels
    final dataPath = Path();
    for (int i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final outer = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, outer, _gridPaint);

      final v = axes[i].value.clamp(0.08, 1.0);
      final dataPt = Offset(
        center.dx + radius * v * math.cos(angle),
        center.dy + radius * v * math.sin(angle),
      );
      if (i == 0) {
        dataPath.moveTo(dataPt.dx, dataPt.dy);
      } else {
        dataPath.lineTo(dataPt.dx, dataPt.dy);
      }

      final tp = TextPainter(
        text: TextSpan(text: axes[i].label, style: labelStyle),
        textAlign: TextAlign.center,
        textDirection: textDirection,
      )..layout(maxWidth: 78);
      final labelPt = Offset(
        center.dx +
            (radius + 14 + tp.width * 0.45) * math.cos(angle) -
            tp.width / 2,
        center.dy +
            (radius + 12 + tp.height * 0.35) * math.sin(angle) -
            tp.height / 2,
      );
      tp.paint(canvas, labelPt);
    }
    dataPath.close();

    canvas.drawPath(dataPath, _fillPaint);
    canvas.drawPath(dataPath, _strokePaint);
  }

  @override
  bool shouldRepaint(covariant _OdorRadarPainter oldDelegate) =>
      !listEquals(oldDelegate.axes, axes) ||
      oldDelegate.accent != accent ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textDirection != textDirection;
}
