import 'schedule.dart';

class Cat {
  final String nama;
  final double beratTerakhir; // in grams
  final Map<String, Schedule> jadwal;
  final String rfidUid;
  final String? birthDate;
  final String? breed;
  final String? gender;
  final String? sterilizationStatus;
  final String? activityLevel;
  final double foodCaloriesPerKg; // kcal per kg of food

  Cat({
    required this.nama,
    required this.beratTerakhir,
    required this.jadwal,
    required this.rfidUid,
    this.birthDate,
    this.breed,
    this.gender,
    this.sterilizationStatus,
    this.activityLevel,
    this.foodCaloriesPerKg = 3500.0, // Default value
  });

  // Convert from Firebase Map to Cat object
  factory Cat.fromMap(Map<String, dynamic> map) {
    final Map<String, Schedule> schedules = {};

    if (map['jadwal'] != null && map['jadwal'] is Map) {
      final jadwalMap = Map<String, dynamic>.from(map['jadwal'] as Map);
      jadwalMap.forEach((key, value) {
        if (value is Map) {
          schedules[key] = Schedule.fromMap(
            Map<String, dynamic>.from(value),
            key: key,
          );
        }
      });
    }

    return Cat(
      nama: map['nama']?.toString() ?? '',
      beratTerakhir:
          double.tryParse(map['berat_terakhir']?.toString() ?? '0') ?? 0.0,
      jadwal: schedules,
      rfidUid: map['rfid_uid']?.toString() ?? '',
      birthDate: map['birthDate']?.toString(),
      breed: map['breed']?.toString(),
      gender: map['gender']?.toString(),
      sterilizationStatus: map['sterilizationStatus']?.toString(),
      activityLevel: map['activityLevel']?.toString(),
      foodCaloriesPerKg:
          double.tryParse(map['food_calories_per_kg']?.toString() ?? '3500') ??
          3500.0,
    );
  }

  // Convert Cat object to Map for Firebase
  Map<String, dynamic> toMap() {
    final Map<String, dynamic> jadwalMap = {};
    jadwal.forEach((key, schedule) {
      jadwalMap[key] = schedule.toMap();
    });

    return {
      'nama': nama,
      'berat_terakhir': beratTerakhir,
      'jadwal': jadwalMap,
      'rfid_uid': rfidUid,
      'food_calories_per_kg': foodCaloriesPerKg,
      if (birthDate != null) 'birthDate': birthDate,
      if (breed != null) 'breed': breed,
      if (gender != null) 'gender': gender,
      if (sterilizationStatus != null)
        'sterilizationStatus': sterilizationStatus,
      if (activityLevel != null) 'activityLevel': activityLevel,
    };
  }

  // Helper getter for weight in kg
  double get beratKg => beratTerakhir / 1000;

  // Helper getter for age in months
  int get ageInMonths {
    if (birthDate == null) return 12; // default dewasa
    try {
      final birth = DateTime.parse(birthDate!);
      final now = DateTime.now();
      return (now.year - birth.year) * 12 + (now.month - birth.month);
    } catch (e) {
      return 12; // default dewasa
    }
  }

  // Copy with method for easy updates
  Cat copyWith({
    String? nama,
    double? beratTerakhir,
    Map<String, Schedule>? jadwal,
    String? rfidUid,
    String? birthDate,
    String? breed,
    String? gender,
    String? sterilizationStatus,
    String? activityLevel,
    double? foodCaloriesPerKg,
  }) {
    return Cat(
      nama: nama ?? this.nama,
      beratTerakhir: beratTerakhir ?? this.beratTerakhir,
      jadwal: jadwal ?? this.jadwal,
      rfidUid: rfidUid ?? this.rfidUid,
      birthDate: birthDate ?? this.birthDate,
      breed: breed ?? this.breed,
      gender: gender ?? this.gender,
      sterilizationStatus: sterilizationStatus ?? this.sterilizationStatus,
      activityLevel: activityLevel ?? this.activityLevel,
      foodCaloriesPerKg: foodCaloriesPerKg ?? this.foodCaloriesPerKg,
    );
  }
}
