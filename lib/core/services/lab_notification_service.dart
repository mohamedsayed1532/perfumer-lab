import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local notification engine for aging batch completion & low-stock alerts.
class LabNotificationService {
  LabNotificationService._();
  static final LabNotificationService instance = LabNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const AndroidNotificationDetails _agingAndroidDetails =
      AndroidNotificationDetails(
    'aging_batches',
    'Aging & Maceration',
    channelDescription: 'Alerts when perfume maceration or maturation completes',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const AndroidNotificationDetails _stockAndroidDetails =
      AndroidNotificationDetails(
    'low_stock',
    'Low Stock Alerts',
    channelDescription: 'Alerts when raw material stock drops below threshold',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz_data.initializeTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in headless unit/widget test environments.
    }
  }

  Future<void> scheduleAgingReadyNotification({
    required String batchId,
    required String batchTitle,
    required DateTime readyAt,
  }) async {
    if (!_initialized) return;
    if (!readyAt.isAfter(DateTime.now())) return;
    try {
      final scheduled = tz.TZDateTime.from(readyAt, tz.local);
      await _plugin.zonedSchedule(
        id: batchId.hashCode & 0x7FFFFFFF,
        title: 'Perfume Batch Ready',
        body: '$batchTitle has completed its target aging period.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: _agingAndroidDetails,
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'aging:$batchId',
      );
    } catch (_) {}
  }

  Future<void> cancelAgingNotification(String batchId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: batchId.hashCode & 0x7FFFFFFF);
    } catch (_) {}
  }

  Future<void> showLowStockAlert({
    required String materialId,
    required String materialName,
    required double remainingGrams,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: ('stock:$materialId').hashCode & 0x7FFFFFFF,
        title: 'Low Material Stock',
        body:
            '$materialName is down to ${remainingGrams.toStringAsFixed(1)} g.',
        notificationDetails: const NotificationDetails(
          android: _stockAndroidDetails,
          iOS: DarwinNotificationDetails(),
        ),
        payload: 'material:$materialId',
      );
    } catch (_) {}
  }
}
