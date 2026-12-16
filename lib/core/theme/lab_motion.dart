import 'package:cupertino_ui/cupertino_ui.dart';

/// Centralized purposeful motion tokens and reduced-motion helper for Perfumer's Lab.
class LabMotion {
  LabMotion._();

  static const Duration press = Duration(milliseconds: 110);
  static const Duration state = Duration(milliseconds: 200);
  static const Duration dial = Duration(milliseconds: 320);
  static const Duration tab = Duration(milliseconds: 160);
  static const Curve curve = Curves.easeOutCubic;

  /// Resolves [base] to [Duration.zero] when platform reduced-motion is active.
  static Duration duration(BuildContext context, Duration base) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : base;
}

/// Immediate same-frame tactile scale feedback without intercepting child gestures.
class GlassPressScale extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double pressedScale;

  const GlassPressScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.975,
  });

  @override
  State<GlassPressScale> createState() => _GlassPressScaleState();
}

class _GlassPressScaleState extends State<GlassPressScale> {
  bool _pressed = false;

  void _setPressed(bool next) {
    if (!mounted || _pressed == next) return;
    setState(() => _pressed = next);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final active = widget.enabled && !reduceMotion;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: active ? (_) => _setPressed(true) : null,
      onPointerUp: active ? (_) => _setPressed(false) : null,
      onPointerCancel: active ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: (active && _pressed) ? widget.pressedScale : 1.0,
        duration: LabMotion.duration(context, LabMotion.press),
        curve: LabMotion.curve,
        child: widget.child,
      ),
    );
  }
}
