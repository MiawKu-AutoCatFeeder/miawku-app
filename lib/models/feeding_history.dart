class FeedingHistory {
  final String? key; // Firebase push key
  final double actualGram;
  final double catWeightG;
  final int targetGram;
  final String timestampReadable;
  final String timestampUnix;

  FeedingHistory({
    this.key,
    required this.actualGram,
    required this.catWeightG,
    required this.targetGram,
    required this.timestampReadable,
    required this.timestampUnix,
  });

  // Convert from Firebase Map to FeedingHistory object
  factory FeedingHistory.fromMap(Map<String, dynamic> map, {String? key}) {
    return FeedingHistory(
      key: key ?? map['key'],
      actualGram: double.tryParse(map['actual_gram']?.toString() ?? '0') ?? 0.0,
      catWeightG: double.tryParse(map['cat_weight_g']?.toString() ?? '0') ?? 0.0,
      targetGram: int.tryParse(map['target_gram']?.toString() ?? '0') ?? 0,
      timestampReadable: map['timestamp_readable']?.toString() ?? '',
      timestampUnix: map['timestamp_unix']?.toString() ?? '',
    );
  }

  // Convert FeedingHistory object to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'actual_gram': actualGram,
      'cat_weight_g': catWeightG,
      'target_gram': targetGram,
      'timestamp_readable': timestampReadable,
      'timestamp_unix': timestampUnix,
    };
  }

  // Helper getter for cat weight in kg
  double get catWeightKg => catWeightG / 1000;

  // Helper getter to parse DateTime from timestampReadable
  DateTime? get dateTime {
    try {
      return DateTime.parse(timestampReadable.replaceAll(' ', 'T'));
    } catch (e) {
      return null;
    }
  }
}

