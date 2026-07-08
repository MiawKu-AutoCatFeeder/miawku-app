import 'device_command.dart';
import 'cat.dart';
import 'feeding_history.dart';

class UserData {
  final DeviceCommand deviceCommand;
  final double dispenserCapacityCm;
  final Cat kucing;
  final Map<String, FeedingHistory> riwayatPakan;

  UserData({
    required this.deviceCommand,
    required this.dispenserCapacityCm,
    required this.kucing,
    required this.riwayatPakan,
  });

  // Convert from Firebase Map to UserData object
  factory UserData.fromMap(Map<String, dynamic> map) {
    final Map<String, FeedingHistory> history = {};

    if (map['riwayat_pakan'] != null && map['riwayat_pakan'] is Map) {
      final historyMap = Map<String, dynamic>.from(map['riwayat_pakan'] as Map);
      historyMap.forEach((key, value) {
        if (value is Map) {
          history[key] = FeedingHistory.fromMap(
            Map<String, dynamic>.from(value),
            key: key,
          );
        }
      });
    }

    return UserData(
      deviceCommand: map['device_command'] != null
          ? DeviceCommand.fromMap(Map<String, dynamic>.from(map['device_command'] as Map))
          : DeviceCommand(feedNow: false, lastDispensed: 0, targetGrams: 0),
      dispenserCapacityCm: double.tryParse(map['dispenser_capacity_cm']?.toString() ?? '65') ?? 65.0,
      kucing: map['kucing'] != null
          ? Cat.fromMap(Map<String, dynamic>.from(map['kucing'] as Map))
          : Cat(nama: '', beratTerakhir: 0, jadwal: {}, rfidUid: ''),
      riwayatPakan: history,
    );
  }

  // Convert UserData object to Map for Firebase
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> historyMap = {};
    riwayatPakan.forEach((key, history) {
      historyMap[key] = history.toMap();
    });

    return {
      'device_command': deviceCommand.toMap(),
      'dispenser_capacity_cm': dispenserCapacityCm,
      'kucing': kucing.toMap(),
      'riwayat_pakan': historyMap,
    };
  }

  // Copy with method for easy updates
  UserData copyWith({
    DeviceCommand? deviceCommand,
    double? dispenserCapacityCm,
    Cat? kucing,
    Map<String, FeedingHistory>? riwayatPakan,
  }) {
    return UserData(
      deviceCommand: deviceCommand ?? this.deviceCommand,
      dispenserCapacityCm: dispenserCapacityCm ?? this.dispenserCapacityCm,
      kucing: kucing ?? this.kucing,
      riwayatPakan: riwayatPakan ?? this.riwayatPakan,
    );
  }
}

