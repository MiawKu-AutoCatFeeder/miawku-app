class Schedule {
  final String? key; // Firebase key (jadwal_1, jadwal_2, etc.)
  final String? lastExecutedDate;
  final int targetGram;
  final String waktu;

  Schedule({
    this.key,
    this.lastExecutedDate,
    required this.targetGram,
    required this.waktu,
  });

  // Convert from Firebase Map to Schedule object
  factory Schedule.fromMap(Map<String, dynamic> map, {String? key}) {
    return Schedule(
      key: key ?? map['key'],
      lastExecutedDate: map['last_executed_date']?.toString(),
      targetGram: int.tryParse(map['target_gram']?.toString() ?? '0') ?? 0,
      waktu: map['waktu']?.toString() ?? '00:00',
    );
  }

  // Convert Schedule object to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'last_executed_date': lastExecutedDate,
      'target_gram': targetGram,
      'waktu': waktu,
    };
  }

  // Copy with method for easy updates
  Schedule copyWith({
    String? key,
    String? lastExecutedDate,
    int? targetGram,
    String? waktu,
  }) {
    return Schedule(
      key: key ?? this.key,
      lastExecutedDate: lastExecutedDate ?? this.lastExecutedDate,
      targetGram: targetGram ?? this.targetGram,
      waktu: waktu ?? this.waktu,
    );
  }
}

