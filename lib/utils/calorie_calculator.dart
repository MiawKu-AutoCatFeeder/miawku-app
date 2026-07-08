import 'dart:math';

/// Tabel faktor pengali MER berdasarkan BMI, aktivitas, dan status steril
/// Sumber: Tabel Faktor Pengali MER
class CalorieCalculator {
  /// Tabel faktor pengali MER
  /// Structure: {bmiStatus: {activityLevel: {isSterilized: factor}}}
  /// Activity levels: 'low' (pasif), 'normal', 'high' (aktif)
  static const Map<String, Map<String, Map<bool, double>>> _merFactorTable = {
    'kurus': {
      'high': {false: 1.6, true: 1.6}, // Aktif
      'normal': {false: 1.6, true: 1.6}, // Normal
      'low': {false: 1.6, true: 1.6}, // Pasif
    },
    'normal': {
      'high': {false: 1.4, true: 1.2}, // Aktif
      'normal': {false: 1.2, true: 1.2}, // Normal
      'low': {false: 1.0, true: 1.0}, // Pasif
    },
    'obes': {
      'high': {false: 0.8, true: 0.8}, // Aktif
      'normal': {false: 0.8, true: 0.8}, // Normal
      'low': {false: 0.8, true: 0.8}, // Pasif
    },
  };

  /// Menghitung MER (Maintenance Energy Requirement) kucing
  /// Formula: MER = RER * Faktor
  /// RER = 70 * (Berat Badan dalam kg)^0.75
  /// Parameters:
  /// - [weightKg]: Berat badan kucing dalam kilogram
  /// - [bmiStatus]: Status BMI kucing ('kurus', 'normal', 'obes')
  /// - [activityLevel]: Tingkat aktivitas ('low'=pasif, 'normal', 'high'=aktif)
  /// - [isSterilized]: Status sterilisasi (true = sudah steril, false = belum)
  ///
  /// Returns: MER dalam kalori per hari
  static double calculateMER({
    required double weightKg,
    required String bmiStatus,
    required String activityLevel,
    required bool isSterilized,
  }) {
    // Hitung RER (Resting Energy Requirement)
    final double rer = 70 * pow(weightKg, 0.75).toDouble();

    // Ambil faktor pengali dari tabel
    final double factor = getMERFactor(
      bmiStatus: bmiStatus,
      activityLevel: activityLevel,
      isSterilized: isSterilized,
    );

    // Hitung MER
    final double mer = rer * factor;

    return mer;
  }

  /// Mendapatkan faktor pengali MER dari tabel
  ///
  /// Parameters:
  /// - [bmiStatus]: Status BMI kucing ('kurus', 'normal', 'obes')
  /// - [activityLevel]: Tingkat aktivitas ('low'=pasif, 'normal', 'high'=aktif)
  /// - [isSterilized]: Status sterilisasi
  ///
  /// Returns: Faktor pengali MER (default: 1.2 jika input tidak valid)
  static double getMERFactor({
    required String bmiStatus,
    required String activityLevel,
    required bool isSterilized,
  }) {
    // Normalisasi input (lowercase dan trim)
    final String normalizedBMI = bmiStatus.toLowerCase().trim();
    final String normalizedActivity = activityLevel.toLowerCase().trim();

    // Validasi dan ambil faktor dari tabel
    final bmiData = _merFactorTable[normalizedBMI];
    if (bmiData == null) {
      // BMI tidak valid, gunakan default 'normal'
      return _merFactorTable['normal']?['normal']?[isSterilized] ?? 1.2;
    }

    final activityData = bmiData[normalizedActivity];
    if (activityData == null) {
      // Activity level tidak valid, gunakan default 'normal'
      return bmiData['normal']?[isSterilized] ?? 1.2;
    }

    final factor = activityData[isSterilized];
    if (factor == null) {
      // Fallback jika ada error (seharusnya tidak terjadi)
      return 1.2;
    }

    return factor;
  }

  /// Menghitung RER (Resting Energy Requirement)
  ///
  /// Formula: RER = 70 * (Berat Badan dalam kg)^0.75
  ///
  /// Parameters:
  /// - [weightKg]: Berat badan kucing dalam kilogram
  ///
  /// Returns: RER dalam kalori per hari
  static double calculateRER(double weightKg) {
    return 70 * pow(weightKg, 0.75).toDouble();
  }
}
