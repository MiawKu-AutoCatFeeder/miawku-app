import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

const String foodLevelCheckTask = 'check_food_level_background';

class BackgroundTaskService {
  static final FlutterLocalNotificationsPlugin _notificationPlugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize background tasks and notifications
  static Future<void> initialize() async {
    // Initialize notifications for background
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

    await _notificationPlugin.initialize(settings: initSettings);

    // Initialize WorkManager for background tasks
    await Workmanager().initialize(callbackDispatcher);

    // Schedule periodic background task to check food level every 15 minutes
    await Workmanager().registerPeriodicTask(
      foodLevelCheckTask,
      foodLevelCheckTask,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Cancel all background tasks
  static Future<void> cancelAllTasks() async {
    await Workmanager().cancelAll();
  }
}

/// Callback dispatcher - called by WorkManager in background
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      if (taskName == foodLevelCheckTask) {
        await _checkFoodLevelInBackground();
      }
      return true;
    } catch (e) {
      debugPrint('Background task error: $e');
      return false;
    }
  });
}

/// Check food level in background and trigger notification if needed
Future<void> _checkFoodLevelInBackground() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user_id');

    if (userId == null) return;

    // Get current food level from Firebase
    final dbRef = FirebaseDatabase.instance.ref(
      'users/$userId/dispenser/distanceCm',
    );
    final snapshot = await dbRef.get();

    if (!snapshot.exists) return;

    final distanceCm = (snapshot.value as num).toDouble();
    final percentage = _calculatePercentage(distanceCm);

    // Get notification flags from preferences
    final hasNotified20 = prefs.getBool('food_notified_20') ?? false;
    final hasNotified10 = prefs.getBool('food_notified_10') ?? false;

    // Reset flags when stock is above 25%
    if (percentage > 25) {
      await prefs.setBool('food_notified_20', false);
      await prefs.setBool('food_notified_10', false);
      return;
    }

    // Critical alert when stock hits 10% or below
    if (percentage <= 10 && !hasNotified10) {
      await _showNotification(
        id: 10,
        title: 'Miawku',
        message:
            'Bahaya: Persediaan pakan Miawku kritis sisa 10%! Segera isi ulang sekarang!',
      );
      await prefs.setBool('food_notified_10', true);
      await prefs.setBool('food_notified_20', true);
      return;
    }

    // Warning alert when stock hits 20% or below (but above 10%)
    if (percentage <= 20 && !hasNotified20) {
      await _showNotification(
        id: 20,
        title: 'Miawku',
        message:
            'Peringatan: Persediaan pakan Miawku sisa 20%, yuk segera refill!',
      );
      await prefs.setBool('food_notified_20', true);
    }
  } catch (e) {
    debugPrint('Error checking food level in background: $e');
  }
}

/// Show notification
Future<void> _showNotification({
  required int id,
  required String title,
  required String message,
}) async {
  const details = NotificationDetails(
    android: AndroidNotificationDetails(
      'food_level_alerts_bg',
      'Food Level Alerts Background',
      channelDescription: 'Low food level alerts for Miawku dispenser',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  await BackgroundTaskService._notificationPlugin.show(
    id: id,
    title: title,
    body: message,
    notificationDetails: details,
  );
}

/// Calculate percentage from distance
double _calculatePercentage(double currentCm) {
  const double maxDispenserHeightCm = 7.0;
  if (maxDispenserHeightCm <= 0) return 0;
  final percentage =
      ((maxDispenserHeightCm - currentCm) / maxDispenserHeightCm) * 100;
  if (percentage < 0) return 0;
  if (percentage > 100) return 100;
  return percentage;
}
