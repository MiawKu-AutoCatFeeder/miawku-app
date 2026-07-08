import 'package:flutter/material.dart';
import 'package:miawku/utils/latency_tester.dart';

/// Simple isolated test screen for Firebase latency measurement
/// This widget is purely for debugging purposes
///
/// Safe to use because:
/// - Does NOT modify any existing app state
/// - Does NOT interfere with main app navigation
/// - Can be injected as a temporary route
/// - Self-contained and disposable
///
/// Usage:
/// 1. Add this route to your app temporarily (only for testing)
/// 2. Navigate to it from MaterialApp.onGenerateRoute or as a named route
/// 3. It will automatically start listening to Firebase latency node
/// 4. Watch the debug console for real-time latency measurements
/// 5. Remove when testing is complete

class LatencyTestScreen extends StatefulWidget {
  final String userId;

  const LatencyTestScreen({super.key, required this.userId});

  @override
  State<LatencyTestScreen> createState() => _LatencyTestScreenState();
}

class _LatencyTestScreenState extends State<LatencyTestScreen> {
  final List<LatencyResult> _measurements = [];
  late int _maxLatency;
  late int _minLatency;
  late double _avgLatency;

  @override
  void initState() {
    super.initState();

    // Initialize statistics
    _maxLatency = 0;
    _minLatency = 999999;
    _avgLatency = 0;

    // Start the isolated latency test
    LatencyTester.startLatencyTest(
      userId: widget.userId,
      onLatencyUpdate: _handleLatencyUpdate,
    );
  }

  @override
  void dispose() {
    // Clean up: stop listening to Firebase
    LatencyTester.stopLatencyTest();
    super.dispose();
  }

  /// Callback when latency measurement is received
  void _handleLatencyUpdate(LatencyResult result) {
    setState(() {
      _measurements.add(result);

      // Update statistics
      _maxLatency = result.latencyMs > _maxLatency
          ? result.latencyMs
          : _maxLatency;
      _minLatency = result.latencyMs < _minLatency
          ? result.latencyMs
          : _minLatency;
      _avgLatency =
          _measurements.fold<int>(0, (sum, m) => sum + m.latencyMs) /
          _measurements.length;

      // Keep only last 20 measurements to avoid memory bloat
      if (_measurements.length > 20) {
        _measurements.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Latency Test'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              Card(
                color: Colors.deepPurple.withValues(alpha: 0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Test Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('User ID: ${widget.userId}'),
                      Text('Measurements: ${_measurements.length}'),
                      const SizedBox(height: 12),
                      if (_measurements.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Min Latency: ${_minLatency}ms',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Max Latency: ${_maxLatency}ms',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Avg Latency: ${_avgLatency.toStringAsFixed(2)}ms',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Instructions
              const Text(
                'Instructions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '1. This screen is listening to Firebase at: users/{userId}/pengujian_latensi\n\n'
                  '2. Push data to that node with a "timestamp" field (milliseconds)\n\n'
                  '3. The app will measure E2E latency automatically\n\n'
                  '4. Watch the debug console for detailed measurements\n\n'
                  '5. Statistics are shown above (Min/Max/Avg)\n\n'
                  '6. Check debug console for each individual measurement',
                  style: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),

              // Measurements List
              if (_measurements.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Measurements',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._measurements
                        .asMap()
                        .entries
                        .map((entry) {
                          final index = entry.key;
                          final measurement = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: [
                                Text(
                                  '#${index + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 40),
                                Expanded(
                                  child: Text(
                                    '${measurement.latencyMs}ms',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getLatencyColor(measurement.latencyMs),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    _getLatencyLabel(measurement.latencyMs),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        })
                        ,
                  ],
                )
              else
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Center(
                    child: Column(
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Waiting for data from Firebase...'),
                        SizedBox(height: 8),
                        Text(
                          'Check Firebase console and push test data',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Get color based on latency level
  Color _getLatencyColor(int latencyMs) {
    if (latencyMs < 100) {
      return Colors.green;
    } else if (latencyMs < 300) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  /// Get label based on latency level
  String _getLatencyLabel(int latencyMs) {
    if (latencyMs < 100) {
      return 'Excellent';
    } else if (latencyMs < 300) {
      return 'Good';
    } else {
      return 'High';
    }
  }
}
