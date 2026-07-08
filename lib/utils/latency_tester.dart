import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';

void startLatencyTest() {
  debugPrint('=== CEK 1: FUNGSI LATENSI BERHASIL DIPANGGIL ===');
  final DatabaseReference ref = FirebaseDatabase.instance.ref(
    'users/AE2OelnIXeYN8UXALkMmpox1fwa2/pengujian_latensi',
  );

  ref.onValue.listen((event) {
    if (!event.snapshot.exists) {
      debugPrint('Latency test: snapshot not found');
      return;
    }

    final Object? data = event.snapshot.value;
    int? timestamp;

    if (data is Map) {
      final Object? rawTimestamp = data['timestamp'];
      if (rawTimestamp is int) {
        timestamp = rawTimestamp;
      } else if (rawTimestamp is double) {
        timestamp = rawTimestamp.toInt();
      } else if (rawTimestamp is String) {
        timestamp = int.tryParse(rawTimestamp);
      }
    }

    if (timestamp == null) {
      debugPrint('Latency test: missing or invalid timestamp');
      return;
    }

    final int deviceTime = DateTime.now().millisecondsSinceEpoch;
    final int latency = deviceTime - timestamp;

    debugPrint('Firebase timestamp: $timestamp ms');
    debugPrint('Device timestamp: $deviceTime ms');
    debugPrint('Latensi: $latency ms');
  }).onError((error) {
    debugPrint('Latency listener error: $error');
  });
}

/// Isolated latency testing utility for Firebase Realtime Database
/// This function does NOT modify any existing data models or app state
/// It's purely for debugging End-to-End latency measurements

class LatencyTester {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static StreamSubscription? _subscription;

  /// Start listening to Firebase latency test node and measure E2E latency
  ///
  /// This function:
  /// - Listens to: users/{userId}/pengujian_latensi
  /// - Expects incoming JSON with: { "timestamp": milliseconds }
  /// - Measures device-side timestamp using DateTime.now().millisecondsSinceEpoch
  /// - Calculates: latency = device_time - firebase_timestamp
  /// - Prints formatted debug output to console
  ///
  /// Safe to call from initState() of any temporary test screen
  /// Does not interfere with main app functionality
  ///
  /// Example usage in a test widget:
  /// ```dart
  /// @override
  /// void initState() {
  ///   super.initState();
  ///   LatencyTester.startLatencyTest(
  ///     userId: 'AE2OelnIXeYN8UXALkMmpox1fwa2',
  ///     onLatencyUpdate: (result) {
  ///       // Optional: handle the result programmatically
  ///     },
  ///   );
  /// }
  /// ```
  static void startLatencyTest({
    required String userId,
    Function(LatencyResult)? onLatencyUpdate,
  }) {
    debugPrint('🔴 [LATENCY TEST] Starting E2E latency measurement...');
    debugPrint(
      '🔴 [LATENCY TEST] Listening to: users/$userId/pengujian_latensi',
    );

    final testNodeRef = _database.ref().child(
      'users/$userId/pengujian_latensi',
    );

    // Cancel any previous subscription to avoid memory leaks
    _subscription?.cancel();

    _subscription = testNodeRef.onValue.listen(
      (DatabaseEvent event) {
        if (event.snapshot.value == null) {
          debugPrint('⚠️  [LATENCY TEST] No data found at test node (null)');
          return;
        }

        try {
          // Parse the incoming data
          final data = Map<String, dynamic>.from(event.snapshot.value as Map);

          // Extract Firebase timestamp (expected in milliseconds)
          final firebaseTimestamp = _parseTimestamp(data['timestamp']);

          if (firebaseTimestamp == null) {
            debugPrint(
              '⚠️  [LATENCY TEST] Missing or invalid "timestamp" field in incoming data',
            );
            debugPrint('📦 Received data: $data');
            return;
          }

          // Capture device time at the exact moment we receive the data
          final deviceTime = DateTime.now().millisecondsSinceEpoch;

          // Calculate end-to-end latency
          final latencyMs = deviceTime - firebaseTimestamp;

          // Create result object
          final result = LatencyResult(
            firebaseTimestamp: firebaseTimestamp,
            deviceTimestamp: deviceTime,
            latencyMs: latencyMs,
            receivedAt: DateTime.now(),
          );

          // Print formatted output to debug console
          _printLatencyReport(result);

          // Call optional callback
          onLatencyUpdate?.call(result);
        } catch (e, stackTrace) {
          debugPrint('❌ [LATENCY TEST] Error processing latency data:');
          debugPrint('Error: $e');
          debugPrint('StackTrace: $stackTrace');
        }
      },
      onError: (error, stackTrace) {
        debugPrint('❌ [LATENCY TEST] Database listener error:');
        debugPrint('Error: $error');
        debugPrint('StackTrace: $stackTrace');
      },
    );

    debugPrint('✅ [LATENCY TEST] Listener attached. Waiting for data...');
  }

  /// Stop listening to the latency test node (cleanup)
  static Future<void> stopLatencyTest() async {
    debugPrint('🛑 [LATENCY TEST] Stopping latency test...');
    await _subscription?.cancel();
    _subscription = null;
    debugPrint('✅ [LATENCY TEST] Listener cancelled');
  }

  /// Parse timestamp from various formats (int, double, string)
  static int? _parseTimestamp(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      return value;
    } else if (value is double) {
      return value.toInt();
    } else if (value is String) {
      return int.tryParse(value);
    }

    return null;
  }

  /// Print formatted latency report to debug console
  static void _printLatencyReport(LatencyResult result) {
    final separator = '═' * 80;

    debugPrint('');
    debugPrint(separator);
    debugPrint('📊 [LATENCY TEST RESULT]');
    debugPrint(separator);
    debugPrint(
      '🕐 Firebase Timestamp (server):  ${result.firebaseTimestamp} ms',
    );
    debugPrint(
      '⏱️  Device Timestamp (local):     ${result.deviceTimestamp} ms',
    );
    debugPrint(separator);
    debugPrint('📈 END-TO-END LATENCY:           ${result.latencyMs} ms');
    debugPrint(separator);
    debugPrint('Received at (device): ${result.receivedAt}');
    debugPrint(separator);
    debugPrint('');

    // Additional analysis
    if (result.latencyMs < 100) {
      debugPrint('✅ [LATENCY TEST] Excellent latency (< 100ms)');
    } else if (result.latencyMs < 300) {
      debugPrint('⚠️  [LATENCY TEST] Good latency (100-300ms)');
    } else if (result.latencyMs < 1000) {
      debugPrint('⚠️  [LATENCY TEST] Moderate latency (300-1000ms)');
    } else {
      debugPrint('❌ [LATENCY TEST] High latency (> 1000ms) - Check network');
    }

    debugPrint('');
  }
}

/// Result object for latency measurement
class LatencyResult {
  final int firebaseTimestamp;
  final int deviceTimestamp;
  final int latencyMs;
  final DateTime receivedAt;

  LatencyResult({
    required this.firebaseTimestamp,
    required this.deviceTimestamp,
    required this.latencyMs,
    required this.receivedAt,
  });

  @override
  String toString() =>
      'LatencyResult(firebase: $firebaseTimestamp, device: $deviceTimestamp, latency: ${latencyMs}ms)';
}
