import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/lab_web_bridge_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Hosts the local Wi-Fi Lab Web Bridge server and displays its pairing QR + PIN.
class LabWebBridgeScreen extends ConsumerStatefulWidget {
  const LabWebBridgeScreen({super.key});

  @override
  ConsumerState<LabWebBridgeScreen> createState() => _LabWebBridgeScreenState();
}

class _LabWebBridgeScreenState extends ConsumerState<LabWebBridgeScreen> {
  bool _busy = false;
  bool _copied = false;
  LabWebBridgeNotifier? _bridgeNotifier;

  @override
  void initState() {
    super.initState();
    _bridgeNotifier = ref.read(labWebBridgeProvider.notifier);
  }

  @override
  void dispose() {
    final notifier = _bridgeNotifier;
    if (notifier != null) {
      unawaited(notifier.stop());
    }
    unawaited(_setWakelock(false));
    super.dispose();
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (_) {
      // Headless tests and unsupported platforms ignore missing wakelock channels.
    }
  }

  Future<void> _toggleBridge(LabWebBridgeState state) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _copied = false;
    });
    unawaited(LabHaptics.selection());
    try {
      final notifier = ref.read(labWebBridgeProvider.notifier);
      if (state.isRunning) {
        await notifier.stop();
        unawaited(_setWakelock(false));
      } else {
        await notifier.start();
        unawaited(_setWakelock(true));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _copyUrl(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    await LabHaptics.selection();
    if (!mounted) return;
    setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bridge = ref.watch(labWebBridgeProvider);
    final primaryUrl = bridge.urls.isNotEmpty ? bridge.urls.first : null;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          middle: Text(l10n.wifiBridgeTitle),
        ),
        child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LiquidGlass(
              padding: const EdgeInsets.all(16),
              borderRadius: BorderRadius.circular(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.wifi,
                        color: bridge.isRunning
                            ? CupertinoColors.activeGreen
                            : AppColors.accent.resolveFrom(context),
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.wifiBridgeTitle,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.wifiBridgeSub,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.secondaryLabel
                                    .resolveFrom(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.wifiBridgeOfflineNote,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                  if (bridge.error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      bridge.error!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: CupertinoColors.destructiveRed,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  CupertinoButton.filled(
                    onPressed: _busy ? null : () => _toggleBridge(bridge),
                    child: _busy
                        ? const CupertinoActivityIndicator()
                        : Text(
                            bridge.isRunning
                                ? l10n.wifiBridgeStopBtn
                                : l10n.wifiBridgeStartBtn,
                          ),
                  ),
                ],
              ),
            ),
            if (bridge.isRunning && primaryUrl != null && bridge.pin != null) ...[
              const SizedBox(height: 14),
              LiquidGlass(
                padding: const EdgeInsets.all(18),
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: CupertinoColors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: SizedBox(
                        width: 180,
                        height: 180,
                        child: PrettyQrView.data(
                          data: primaryUrl,
                          decoration: const PrettyQrDecoration(
                            shape: PrettyQrSmoothSymbol(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.wifiBridgePinLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bridge.pin!,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 8,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.wifiBridgeUrlLabel,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      primaryUrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CupertinoButton(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          onPressed: () => _copyUrl(primaryUrl),
                          child: Text(
                            _copied
                                ? l10n.wifiBridgeUrlCopied
                                : l10n.wifiBridgeCopyUrlBtn,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.wifiBridgeClientsConnected(bridge.connectedClients),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryLabel.resolveFrom(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
    );
  }
}
