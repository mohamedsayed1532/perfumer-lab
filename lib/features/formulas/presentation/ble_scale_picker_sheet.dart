import 'dart:async';
import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:universal_ble/universal_ble.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';

/// Scans and connects to a nearby Bluetooth Low Energy (BLE) lab scale.
class BleScalePickerScreen extends StatefulWidget {
  const BleScalePickerScreen({super.key});

  @override
  State<BleScalePickerScreen> createState() => _BleScalePickerScreenState();
}

class _BleScalePickerScreenState extends State<BleScalePickerScreen> {
  final Map<String, BleDevice> _devices = {};
  bool _scanning = false;
  String? _connectedId;
  double? _latestGrams;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    UniversalBle.onScanResult = (device) {
      if (!mounted) return;
      setState(() => _devices[device.deviceId] = device);
    };
    UniversalBle.onValueChange = (characteristicValue) {
      if (!mounted || characteristicValue.deviceId != _connectedId) return;
      final parsed = _parseWeightBytes(characteristicValue.value);
      if (parsed != null) {
        setState(() => _latestGrams = parsed);
      }
    };
    unawaited(_startScan());
  }

  @override
  void dispose() {
    UniversalBle.onScanResult = null;
    UniversalBle.onValueChange = null;
    unawaited(UniversalBle.stopScan().catchError((_) {}));
    super.dispose();
  }

  double? _parseWeightBytes(List<int> bytes) {
    // 1) ASCII scale frames like "ST,GS,+  12.34 g" or "12.34"
    final ascii = utf8.decode(bytes, allowMalformed: true);
    final match = RegExp(r'(-?\d+(?:\.\d+)?)').firstMatch(ascii);
    if (match != null) {
      return double.tryParse(match.group(1)!);
    }
    return null;
  }

  Future<void> _startScan() async {
    setState(() {
      _scanning = true;
      _statusMessage = null;
    });
    try {
      await UniversalBle.startScan();
    } catch (e) {
      if (mounted) {
        final msg = context.l10n.bluetoothUnavailableError('$e');
        setState(() {
          _scanning = false;
          _statusMessage = msg;
        });
      }
    }
  }

  Future<void> _connectDevice(BleDevice device) async {
    final l10n = context.l10n;
    final deviceLabel = device.name ?? device.deviceId;
    await UniversalBle.stopScan().catchError((_) {});
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _statusMessage = l10n.connectingToDevice(deviceLabel);
    });
    try {
      await UniversalBle.connect(device.deviceId);
      final services = await UniversalBle.discoverServices(device.deviceId);
      for (final svc in services) {
        for (final ch in svc.characteristics) {
          if (ch.properties.contains(CharacteristicProperty.notify)) {
            await UniversalBle.subscribeNotifications(
              device.deviceId,
              svc.uuid,
              ch.uuid,
            );
          }
        }
      }
      if (mounted) {
        final msg = context.l10n.connectedPlaceWeight(deviceLabel);
        setState(() {
          _connectedId = device.deviceId;
          _statusMessage = msg;
        });
      }
    } catch (e) {
      if (mounted) {
        final msg = context.l10n.connectionFailedError('$e');
        setState(() => _statusMessage = msg);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = AppColors.accent.resolveFrom(context);
    final list = _devices.values.toList();

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.bleLabScaleTitle),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _scanning
                ? () {
                    UniversalBle.stopScan();
                    setState(() => _scanning = false);
                  }
                : _startScan,
            child: Text(_scanning ? l10n.stopBtn : l10n.scanBtn),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (_connectedId != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _latestGrams != null
                                ? '${_latestGrams!.toStringAsFixed(3)} ${l10n.gramUnitShort}'
                                : l10n.waitingForReading,
                            style: AppTypography.precisionNumber(
                              context,
                              fontSize: 22,
                            ),
                          ),
                        ),
                        if (_latestGrams != null)
                          CupertinoButton.filled(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            onPressed: () =>
                                Navigator.pop(context, _latestGrams),
                            child: Text(l10n.useWeightBtn),
                          ),
                      ],
                    ),
                  ),
                ),
              if (_statusMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: Text(
                    _statusMessage!,
                    style: AppTypography.caption1(context),
                  ),
                ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(
                          _scanning
                              ? l10n.scanningForBleScales
                              : l10n.noBleDevicesFound,
                          style: AppTypography.subheadline(context),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final d = list[idx];
                          final isConn = d.deviceId == _connectedId;
                          return GestureDetector(
                            onTap: () => _connectDevice(d),
                            child: LiquidGlass(
                              borderRadius: BorderRadius.circular(12),
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Icon(
                                    CupertinoIcons.bluetooth,
                                    color: isConn
                                        ? CupertinoColors.systemGreen
                                        : accent,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          d.name ?? l10n.unnamedBleDevice,
                                          style:
                                              AppTypography.headline(context),
                                        ),
                                        Text(
                                          d.deviceId,
                                          style:
                                              AppTypography.caption1(context),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isConn)
                                    const Icon(
                                      CupertinoIcons.checkmark_alt,
                                      color: CupertinoColors.systemGreen,
                                    ),
                                ],
                              ),
                            ),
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
