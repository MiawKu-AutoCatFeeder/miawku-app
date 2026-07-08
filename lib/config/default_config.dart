import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class DefaultConfig {
  static final DatabaseReference _database = FirebaseDatabase.instance.ref();

  /// Fallback default schedule if RTDB doesn't have one
  static const Map<String, dynamic> fallbackSchedule = {
    'jadwal_1': {
      'last_executed_date': null,
      'target_gram': 25,
      'waktu': '08:00',
    },
    'jadwal_2': {
      'last_executed_date': null,
      'target_gram': 25,
      'waktu': '12:00',
    },
    'jadwal_3': {
      'last_executed_date': null,
      'target_gram': 25,
      'waktu': '18:00',
    },
  };

  /// Fetch default schedule from RTDB (/default_schedule)
  /// Returns fallback if not found
  /// Ensures last_executed_date field is present in all schedules
  static Future<Map<String, dynamic>> getDefaultSchedule() async {
    Map<String, dynamic> scheduleData;

    try {
      debugPrint('Fetching default schedule from Firebase...');
      final snapshot = await _database
          .child('default_schedule')
          .get()
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              debugPrint('Timeout fetching default schedule, using fallback');
              throw Exception('Timeout');
            },
          );

      if (snapshot.exists && snapshot.value != null) {
        debugPrint('Default schedule found in Firebase');
        scheduleData = Map<String, dynamic>.from(snapshot.value as Map);
      } else {
        debugPrint('No default schedule in Firebase, using fallback');
        scheduleData = Map<String, dynamic>.from(fallbackSchedule);
      }
    } catch (e) {
      // Log error if needed, use fallback
      debugPrint('Error fetching default schedule: $e, using fallback');
      scheduleData = Map<String, dynamic>.from(fallbackSchedule);
    }

    // Ensure all schedules have last_executed_date field
    scheduleData.forEach((key, value) {
      if (value is Map) {
        final schedule = Map<String, dynamic>.from(value);
        // Add last_executed_date if missing
        if (!schedule.containsKey('last_executed_date')) {
          schedule['last_executed_date'] = null;
        }
        scheduleData[key] = schedule;
      }
    });

    return scheduleData;
  }

  /// Default device command for new users
  static const Map<String, dynamic> defaultDeviceCommand = {
    'feed_now': false,
    'last_dispensed': 0,
    'target_grams': 0,
  };

  /// Default dispenser capacity in cm
  static const int defaultDispenserCapacityCm = 7;

  /// Maximum number of feeding schedules allowed
  static const int maxScheduleSlots = 3;
}
