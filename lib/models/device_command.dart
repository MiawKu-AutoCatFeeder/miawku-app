class DeviceCommand {
  final bool feedNow; // Boolean value for feeding status
  final double lastDispensed;
  final int targetGrams;

  DeviceCommand({
    required this.feedNow,
    required this.lastDispensed,
    required this.targetGrams,
  });

  // Convert from Firebase Map to DeviceCommand object
  factory DeviceCommand.fromMap(Map<String, dynamic> map) {
    // Handle both boolean and string values for backward compatibility
    bool feedNowValue = false;
    final feedNowData = map['feed_now'];

    if (feedNowData is bool) {
      feedNowValue = feedNowData;
    } else if (feedNowData is String) {
      feedNowValue = feedNowData.toLowerCase() == 'true';
    }

    return DeviceCommand(
      feedNow: feedNowValue,
      lastDispensed: double.tryParse(map['last_dispensed']?.toString() ?? '0') ?? 0.0,
      targetGrams: int.tryParse(map['target_grams']?.toString() ?? '0') ?? 0,
    );
  }

  // Convert DeviceCommand object to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'feed_now': feedNow,
      'last_dispensed': lastDispensed,
      'target_grams': targetGrams,
    };
  }

  // Helper getter to check if feeding (now just returns the boolean value)
  bool get isFeeding => feedNow;

  // Copy with method for easy updates
  DeviceCommand copyWith({
    bool? feedNow,
    double? lastDispensed,
    int? targetGrams,
  }) {
    return DeviceCommand(
      feedNow: feedNow ?? this.feedNow,
      lastDispensed: lastDispensed ?? this.lastDispensed,
      targetGrams: targetGrams ?? this.targetGrams,
    );
  }
}
