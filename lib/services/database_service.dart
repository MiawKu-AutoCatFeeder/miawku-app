import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import '../models/user_data.dart';
import '../models/schedule.dart';
import '../models/feeding_history.dart';

class DatabaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  // Cache for reducing unnecessary reads
  final Map<String, UserData?> _userDataCache = {};

  // Hash cache for efficient distinct comparison
  int _lastUserDataHash = 0;
  int _lastSchedulesHash = 0;

  // Get database reference for a specific user
  DatabaseReference userRef(String userId) {
    return _database.child('users/$userId');
  }

  // Listen to user data stream with reduced rebuilds
  Stream<UserData?> getUserDataStream(String userId) {
    return userRef(userId).onValue
        .map((event) {
          if (event.snapshot.value == null) return null;
          try {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            final userData = UserData.fromMap(data);
            _userDataCache[userId] = userData; // Update cache
            return userData;
          } catch (e) {
            return null;
          }
        })
        .distinct((prev, next) {
          // Use hashCode for cheaper comparison than toString()
          final prevHash = prev?.hashCode ?? 0;
          final nextHash = next?.hashCode ?? 0;
          if (prevHash == _lastUserDataHash && nextHash == prevHash) {
            return true;
          }
          _lastUserDataHash = nextHash;
          return false;
        });
  }

  // Get user data once (with cache)
  Future<UserData?> getUserData(String userId) async {
    // Return cached data if available and recent
    if (_userDataCache.containsKey(userId)) {
      return _userDataCache[userId];
    }

    try {
      final snapshot = await userRef(userId).get();
      if (!snapshot.exists || snapshot.value == null) return null;

      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final userData = UserData.fromMap(data);
      _userDataCache[userId] = userData; // Cache the result
      return userData;
    } catch (e) {
      // Return null if getting data fails
      return null;
    }
  }

  // Update device command (feed now control)
  Future<void> updateDeviceCommand(
    String userId, {
    bool? feedNow,
    double? lastDispensed,
    int? targetGrams,
  }) async {
    final Map<String, dynamic> updates = {};
    if (feedNow != null) updates['feed_now'] = feedNow;
    if (lastDispensed != null) updates['last_dispensed'] = lastDispensed;
    if (targetGrams != null) updates['target_grams'] = targetGrams;

    await userRef(userId).child('device_command').update(updates);
  }

  // Feed now command
  Future<void> feedNow(String userId, int targetGrams) async {
    await updateDeviceCommand(
      userId,
      feedNow: true,
      targetGrams: targetGrams,
      lastDispensed: 0,
    );
  }

  // Stop feeding command
  Future<void> stopFeeding(String userId) async {
    await updateDeviceCommand(userId, feedNow: false, lastDispensed: 0);
  }

  // Update dispenser capacity
  Future<void> updateDispenserCapacity(String userId, double capacityCm) async {
    await userRef(userId).update({'dispenser_capacity_cm': capacityCm});
  }

  // Update cat weight
  Future<void> updateCatWeight(String userId, double weightGrams) async {
    await userRef(
      userId,
    ).child('kucing').update({'berat_terakhir': weightGrams});
  }

  // Update cat RFID
  Future<void> updateCatRfid(String userId, String rfidUid) async {
    await userRef(userId).child('kucing').update({'rfid_uid': rfidUid});
  }

  // Get all schedules with optimization
  Stream<Map<String, Schedule>> getSchedulesStream(String userId) {
    return userRef(userId)
        .child('kucing/jadwal')
        .onValue
        .map((event) {
          final Map<String, Schedule> schedules = {};
          if (event.snapshot.value != null && event.snapshot.value is Map) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            data.forEach((key, value) {
              if (value is Map) {
                schedules[key] = Schedule.fromMap(
                  Map<String, dynamic>.from(value),
                  key: key,
                );
              }
            });
          }
          return schedules;
        })
        .distinct((prev, next) {
          if (prev.length != next.length) return false;
          final nextHash = next.hashCode;
          if (nextHash == _lastSchedulesHash) return true;
          _lastSchedulesHash = nextHash;
          return false;
        });
  }

  // Add or update a schedule
  Future<void> setSchedule(
    String userId,
    String scheduleKey,
    Schedule schedule,
  ) async {
    await userRef(
      userId,
    ).child('kucing/jadwal/$scheduleKey').set(schedule.toMap());
  }

  // Delete a schedule
  Future<void> deleteSchedule(String userId, String scheduleKey) async {
    await userRef(userId).child('kucing/jadwal/$scheduleKey').remove();
  }

  // Update schedule target gram
  Future<void> updateScheduleTargetGram(
    String userId,
    String scheduleKey,
    int targetGram,
  ) async {
    await userRef(
      userId,
    ).child('kucing/jadwal/$scheduleKey').update({'target_gram': targetGram});
  }

  // Update all schedules target gram
  Future<void> updateAllSchedulesTargetGram(
    String userId,
    int targetGram,
  ) async {
    final snapshot = await userRef(userId).child('kucing/jadwal').get();
    if (!snapshot.exists || snapshot.value == null) return;

    final schedules = Map<String, dynamic>.from(snapshot.value as Map);
    final Map<String, dynamic> updates = {};

    schedules.forEach((key, value) {
      updates['$key/target_gram'] = targetGram;
    });

    await userRef(userId).child('kucing/jadwal').update(updates);
  }

  // Update schedule last executed date
  Future<void> updateScheduleLastExecuted(
    String userId,
    String scheduleKey,
    String date,
  ) async {
    await userRef(
      userId,
    ).child('kucing/jadwal/$scheduleKey').update({'last_executed_date': date});
  }

  // Get feeding history stream with optimization
  Stream<List<FeedingHistory>> getFeedingHistoryStream(String userId) {
    return userRef(userId)
        .child('riwayat_pakan')
        .onValue
        .map((event) {
          final List<FeedingHistory> history = [];
          if (event.snapshot.value != null && event.snapshot.value is Map) {
            final data = Map<String, dynamic>.from(event.snapshot.value as Map);
            data.forEach((key, value) {
              if (value is Map) {
                history.add(
                  FeedingHistory.fromMap(
                    Map<String, dynamic>.from(value),
                    key: key,
                  ),
                );
              }
            });
            // Sort by timestamp descending (newest first)
            history.sort((a, b) {
              final aTime = int.tryParse(a.timestampUnix) ?? 0;
              final bTime = int.tryParse(b.timestampUnix) ?? 0;
              return bTime.compareTo(aTime);
            });
          }
          return history;
        })
        .distinct((prev, next) {
          // Only emit if history actually changed
          if (prev.length != next.length) return false;
          for (int i = 0; i < prev.length; i++) {
            if (prev[i].timestampUnix != next[i].timestampUnix) return false;
          }
          return true;
        });
  }

  // Add feeding history entry
  Future<void> addFeedingHistory(
    String userId, {
    required double catWeightG,
    required double actualGram,
    required int targetGram,
  }) async {
    final now = DateTime.now();
    final timestampUnix = (now.millisecondsSinceEpoch ~/ 1000).toString();

    final history = FeedingHistory(
      actualGram: actualGram,
      catWeightG: catWeightG,
      targetGram: targetGram,
      timestampReadable: DateFormat('yyyy-MM-dd HH:mm:ss').format(now),
      timestampUnix: timestampUnix,
    );

    // Use timestamp as key for consistency with IoT device
    await userRef(
      userId,
    ).child('riwayat_pakan/$timestampUnix').set(history.toMap());
  }

  // Initialize user with default schedule
  Future<void> initializeUserWithDefaults(String userId) async {
    final defaultScheduleSnapshot = await _database
        .child('default_schedule')
        .get();

    if (!defaultScheduleSnapshot.exists ||
        defaultScheduleSnapshot.value == null) {
      // If no default schedule exists, create a basic one
      await userRef(userId).set({
        'device_command': {
          'feed_now': 'False',
          'last_dispensed': 0,
          'target_grams': 0,
        },
        'dispenser_capacity_cm': 65,
        'kucing': {
          'berat_terakhir': 0,
          'jadwal': {
            'jadwal_1': {
              'last_executed_date': null,
              'target_gram': 100,
              'waktu': '08:00',
            },
            'jadwal_2': {
              'last_executed_date': null,
              'target_gram': 120,
              'waktu': '12:00',
            },
            'jadwal_3': {
              'last_executed_date': null,
              'target_gram': 150,
              'waktu': '18:00',
            },
          },
          'rfid_uid': '',
        },
        'riwayat_pakan': {},
      });
    } else {
      // Use default schedule from database
      final defaultSchedule = Map<String, dynamic>.from(
        defaultScheduleSnapshot.value as Map,
      );

      await userRef(userId).set({
        'device_command': {
          'feed_now': 'False',
          'last_dispensed': 0,
          'target_grams': 0,
        },
        'dispenser_capacity_cm': 65,
        'kucing': {
          'berat_terakhir': 0,
          'jadwal': defaultSchedule,
          'rfid_uid': '',
        },
        'riwayat_pakan': {},
      });
    }
  }

  // Check if user exists
  Future<bool> userExists(String userId) async {
    final snapshot = await userRef(userId).get();
    return snapshot.exists && snapshot.value != null;
  }
}
