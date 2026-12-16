import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';

class GlassPopoverAction {
  final Key? key;
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool isDestructive;
  final bool isSelected;
  final bool dividerBefore;
  final VoidCallback onTap;

  const GlassPopoverAction({
    this.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.iconColor,
    this.isDestructive = false,
    this.isSelected = false,
    this.dividerBefore = false,
  });
}

/// Shows an iOS 26-style Liquid Glass floating popover menu anchored to [anchorContext].
Future<void> showGlassPopoverMenu({
  required BuildContext anchorContext,
  required List<GlassPopoverAction> actions,
  double width = 264,
}) async {
  final screen = MediaQuery.sizeOf(anchorContext);
  final pad = MediaQuery.paddingOf(anchorContext);
  final isDark = CupertinoTheme.brightnessOf(anchorContext) == Brightness.dark;

  Rect anchorRect = Rect.fromLTWH(screen.width - width - 16, pad.top + 48, 40, 40);
  final ro = anchorContext.findRenderObject();
  if (ro is RenderBox && ro.hasSize) {
    final topLeft = ro.localToGlobal(Offset.zero);
    anchorRect = topLeft & ro.size;
  }

  final maxMenuHeight = (screen.height - pad.top - pad.bottom - 32).clamp(180.0, 460.0);
  final isRtl = Directionality.of(anchorContext) == TextDirection.rtl;
  final double rawLeft = isRtl ? anchorRect.left : (anchorRect.right - width);
  final double left = rawLeft
      .clamp(12.0, (screen.width - width - 12.0).clamp(12.0, screen.width));
  final bool openBelow = anchorRect.bottom + 240 <= screen.height - pad.bottom;
  final double? top = openBelow
      ? (anchorRect.bottom + 8).clamp(pad.top + 8, screen.height - maxMenuHeight - 16)
      : null;
  final double? bottom = openBelow
      ? null
      : (screen.height - anchorRect.top + 8)
          .clamp(pad.bottom + 12, screen.height - pad.top - 64);

  await showGeneralDialog<void>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: 'Dismiss menu',
    barrierColor: CupertinoColors.black.withValues(alpha: 0.24),
    transitionDuration: const Duration(milliseconds: 190),
    pageBuilder: (ctx, anim, _) => Stack(
      children: [
        Positioned(
          left: left,
          top: top,
          bottom: bottom,
          width: width,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxMenuHeight),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
                child: Container(
                  decoration: BoxDecoration(
                    color: (isDark
                            ? const Color(0xFF121824)
                            : const Color(0xFFF7F8FA))
                        .withValues(alpha: isDark ? 0.84 : 0.88),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: CupertinoColors.white
                          .withValues(alpha: isDark ? 0.18 : 0.65),
                      width: 0.9,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: CupertinoColors.black.withValues(alpha: 0.34),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (int i = 0; i < actions.length; i++) ...[
                          if (actions[i].dividerBefore && i > 0)
                            Container(
                              height: 0.6,
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              color: AppColors.separator
                                  .resolveFrom(ctx)
                                  .withValues(alpha: 0.6),
                            ),
                          _GlassPopoverRow(
                            key: actions[i].key,
                            action: actions[i],
                            onPressed: () {
                              LabHaptics.selection();
                              Navigator.pop(ctx);
                              actions[i].onTap();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    transitionBuilder: (ctx, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          alignment: openBelow ? Alignment.topRight : Alignment.bottomRight,
          child: child,
        ),
      );
    },
  );
}

class _GlassPopoverRow extends StatelessWidget {
  final GlassPopoverAction action;
  final VoidCallback onPressed;

  const _GlassPopoverRow({super.key, required this.action, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent.resolveFrom(context);
    final labelColor = action.isDestructive
        ? CupertinoColors.systemRed
        : AppColors.label.resolveFrom(context);
    final iconColor = action.iconColor ??
        (action.isDestructive ? CupertinoColors.systemRed : labelColor);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            children: [
              if (action.icon != null) ...[
                Icon(action.icon, size: 18, color: iconColor),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        action.isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: labelColor,
                  ),
                ),
              ),
              if (action.isSelected)
                Icon(CupertinoIcons.checkmark_alt, size: 16, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
