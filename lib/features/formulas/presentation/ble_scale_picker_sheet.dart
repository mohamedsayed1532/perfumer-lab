import 'dart:async';
import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:universal_ble/universal_ble.dart';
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
        setState(() {
          _scanning = false;
          _statusMessage = 'Bluetooth unavailable: $e';
        });
      }
    }
  }

  Future<void> _connectDevice(BleDevice device) async {
    await UniversalBle.stopScan().catchError((_) {});
    setState(() {
      _scanning = false;
      _statusMessage = 'Connecting to ${device.name ?? device.deviceId}...';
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
        setState(() {
          _connectedId = device.deviceId;
          _statusMessage =
              'Connected to ${device.name ?? device.deviceId}. Place weight on scale.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'Connection failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.accent.resolveFrom(context);
    final list = _devices.values.toList();

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: const Text('BLE Lab Scale'),
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _scanning
                ? () {
                    UniversalBle.stopScan();
                    setState(() => _scanning = false);
                  }
                : _startScan,
            child: Text(_scanning ? 'Stop' : 'Scan'),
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
                                ? '${_latestGrams!.toStringAsFixed(3)} g'
                                : 'Waiting for reading...',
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
                            child: const Text('Use Weight'),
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
                              ? 'Scanning for BLE scales...'
                              : 'No BLE devices found.',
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
                                          d.name ?? 'Unnamed BLE Device',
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
