import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool hasNotified20 = false;
  bool hasNotified10 = false;

  double maxDispenserHeightCm = 7.0;

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await iosPlugin?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> checkFoodLevelNotification(double currentCm) async {
    final percentage = _calculatePercentage(currentCm);

    // Reset flags when stock is above 25% (good stock level)
    if (percentage > 25) {
      hasNotified20 = false;
      hasNotified10 = false;
      return;
    }

    // Critical alert when stock hits 10% or below
    if (percentage <= 10 && !hasNotified10) {
      await _showLowStockNotification(
        id: 10,
        message:
            'Bahaya: Persediaan pakan Miawku kritis sisa 10%! Segera isi ulang sekarang!',
      );
      hasNotified10 = true;
      hasNotified20 = true; // Mark both as notified when critical threshold is hit
      return;
    }

    // Warning alert when stock hits 20% or below (but above 10%)
    if (percentage <= 20 && !hasNotified20) {
      await _showLowStockNotification(
        id: 20,
        message:
            'Peringatan: Persediaan pakan Miawku sisa 20%, yuk segera refill!',
      );
      hasNotified20 = true;
    }
  }

  double _calculatePercentage(double currentCm) {
    final max = maxDispenserHeightCm;
    if (max <= 0) return 0;
    final percentage = ((max - currentCm) / max) * 100;
    if (percentage < 0) return 0;
    if (percentage > 100) return 100;
    return percentage;
  }

  Future<void> _showLowStockNotification({
    required int id,
    required String message,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'food_level_alerts',
        'Food Level Alerts',
        channelDescription: 'Low food level alerts for Miawku dispenser',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      id: id,
      title: 'Miawku',
      body: message,
      notificationDetails: details,
    );
  }
}
