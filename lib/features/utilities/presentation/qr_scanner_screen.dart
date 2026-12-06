import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

/// Full-screen camera QR/Barcode scanner that pops with the first scanned code.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.scanBottleBatchQrTitle),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _controller.toggleTorch,
            child: Icon(
              CupertinoIcons.bolt_fill,
              color: AppColors.accent.resolveFrom(context),
            ),
          ),
        ),
        child: Stack(
          children: [
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                if (_handled) return;
                final value = capture.barcodes.firstOrNull?.rawValue;
                if (value == null || value.trim().isEmpty) return;
                _handled = true;
                Navigator.pop(context, value.trim());
              },
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Text(
                      l10n.pointCameraQrHint,
                      textAlign: TextAlign.center,
                      style: AppTypography.subheadline(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
