import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:miawku/schedule_screen.dart';
import 'package:miawku/utils/calorie_calculator.dart';
import 'package:miawku/services/database_service.dart';
import 'package:miawku/services/notification_service.dart';
import 'package:miawku/models/user_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardScreen extends StatefulWidget {
  final String userId;

  const DashboardScreen({super.key, required this.userId});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseService _dbService = DatabaseService();
  double _previousWeightGrams = -1.0;
  bool _hasShownWeightDialog = false;
  bool _hasProcessedFeedingStop = false;
  double _lastProcessedDispensed = 0;

  @override
  void initState() {
    super.initState();
    // Store user ID in SharedPreferences for background task to access
    _storeUserIdForBackgroundTask();
  }

  Future<void> _storeUserIdForBackgroundTask() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', widget.userId);
  }

  // Tabel berat normal kitten berdasarkan usia
  static const Map<String, Map<String, double>> kittenWeightTable = {
    '1-2': {'min': 0.5, 'max': 1.5},
    '3': {'min': 1.5, 'max': 2.5},
    '4-6': {'min': 2.5, 'max': 3.5},
    '7-12': {'min': 3.5, 'max': 4.5},
  };

  // Tabel berat normal dewasa berdasarkan ras + jenis kelamin
  static const Map<String, Map<String, Map<String, double>>> adultWeightTable =
      {
        'Domestik': {
          'Jantan': {'min': 3.6, 'max': 4.5},
          'Betina': {'min': 3.6, 'max': 4.5},
        },
        'Himalaya': {
          'Jantan': {'min': 3.2, 'max': 5.4},
          'Betina': {'min': 3.2, 'max': 5.4},
        },
        'Maine Coon': {
          'Jantan': {'min': 6.8, 'max': 11.3},
          'Betina': {'min': 4.5, 'max': 6.8},
        },
        'Siam': {
          'Jantan': {'min': 3.2, 'max': 4.5},
          'Betina': {'min': 3.2, 'max': 4.5},
        },
        'Persia': {
          'Jantan': {'min': 3.2, 'max': 5.4},
          'Betina': {'min': 3.2, 'max': 5.4},
        },
      };

  void _feedNow(double grams) {
    _dbService.feedNow(widget.userId, grams.round());

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perintah makan terkirim!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _stopFeeding() {
    _dbService.stopFeeding(widget.userId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pemberian makan dihentikan'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _navigateToSchedule() {
    // This is to prevent navigating if the context is no longer valid
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleScreen(userId: widget.userId),
      ),
    );
  }

  /// Mendapatkan status BMI kucing berdasarkan berat badan
  /// Saat ini menggunakan logika sederhana
  String _getBMIStatus(Map<String, dynamic> catData) {
    // Logika sementara - bisa disesuaikan dengan kebutuhan
    // Bisa ditambahkan field 'bmiStatus' di database atau dihitung dari berat ideal
    final beratKg = (catData['berat_terakhir'] ?? 0) / 1000.0;

    // Default ke 'normal' jika belum ada data berat
    if (beratKg <= 0) return 'normal';

    // Logika sederhana berdasarkan berat
    // Bisa disesuaikan dengan ras kucing atau parameter lain
    if (beratKg < 3.0) return 'kurus';
    if (beratKg > 6.0) return 'obes';
    return 'normal';
  }

  Future<void> _saveFeedingHistory(
    double catWeightGrams,
    double actualGrams,
    double targetGrams,
  ) async {
    await _dbService.addFeedingHistory(
      widget.userId,
      catWeightG: catWeightGrams,
      actualGram: actualGrams,
      targetGram: targetGrams.round(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<UserData?>(
        stream: _dbService.getUserDataStream(widget.userId),
        builder: (context, AsyncSnapshot<UserData?> snapshot) {
          // Optimized loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat data...',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  const Text('Gagal memuat data pengguna.'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final userData = snapshot.data!;
          final catData = userData.kucing;
          final catName = catData.nama.isNotEmpty ? catData.nama : 'Kucing';
          final distanceReadingCm = userData.dispenserCapacityCm;
          final deviceCommand = userData.deviceCommand;
          final isFeeding = deviceCommand.isFeeding;

          // Check food level and trigger notifications if needed
          NotificationService.instance.checkFoodLevelNotification(distanceReadingCm);

          // Check food level and trigger notifications if needed
          NotificationService.instance.checkFoodLevelNotification(distanceReadingCm);

          // --- Calculation Logic ---
          final weightGrams = catData.beratTerakhir;
          final weightKg = catData.beratKg;
          final foodCaloriesPerKg =
              catData.foodCaloriesPerKg; // From user input or default 3500
          double recommendedKcal = 0;
          double gramsPerMeal = 0;
          final schedule = catData.jadwal;

          if (weightKg > 0) {
            // Ambil data untuk perhitungan MER
            final bmiStatus = _getBMIStatus(catData.toMap());
            final activityLevel = (catData.activityLevel ?? 'normal')
                .toLowerCase();
            final isSterilized =
                (catData.sterilizationStatus ?? 'belum').toLowerCase() ==
                'sudah';

            recommendedKcal = CalorieCalculator.calculateMER(
              weightKg: weightKg,
              bmiStatus: bmiStatus,
              activityLevel: activityLevel,
              isSterilized: isSterilized,
            );

            final dailyGrams = (recommendedKcal / foodCaloriesPerKg) * 1000;
            final numberOfMeals = schedule.isNotEmpty ? schedule.length : 1;
            gramsPerMeal = dailyGrams / numberOfMeals;
          }

          // --- Auto-stop and History Saving Logic ---
          final lastDispensed = deviceCommand.lastDispensed;
          final targetGram = deviceCommand.targetGrams.toDouble();

          if (isFeeding && targetGram > 0 && lastDispensed >= targetGram) {
            // Only process once per feeding session to prevent duplicate calls
            if (!_hasProcessedFeedingStop ||
                _lastProcessedDispensed != lastDispensed) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  // Save history before stopping and resetting
                  _saveFeedingHistory(weightGrams, lastDispensed, targetGram);
                  // Stop feeding and reset
                  _dbService.stopFeeding(widget.userId);
                  _hasProcessedFeedingStop = true;
                  _lastProcessedDispensed = lastDispensed;
                }
              });
            }
          } else {
            // Reset when not feeding
            _hasProcessedFeedingStop = false;
            _lastProcessedDispensed = 0;
          }

          // --- Weight Change & Schedule Update Dialog ---
          if (weightGrams > 0 && weightGrams != _previousWeightGrams) {
            if (_previousWeightGrams != -1.0 && !_hasShownWeightDialog) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _showUpdateScheduleDialog(gramsPerMeal).then((_) {
                    setState(() {
                      _hasShownWeightDialog = true;
                    });
                  });
                }
              });
            }
            _previousWeightGrams = weightGrams;
          }

          return CustomScrollView(
            cacheExtent: 200,
            slivers: [
              SliverAppBar(
                title: Text(
                  'Halo, $catName!',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                ),
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                foregroundColor: Colors.black,
                elevation: 0,
                automaticallyImplyLeading: false,
                floating: true,
                snap: true,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RepaintBoundary(
                        child: _buildFoodStockCard(distanceReadingCm),
                      ),
                      const SizedBox(height: 16),
                      RepaintBoundary(child: _buildWeightCard(userData)),
                      const SizedBox(height: 16),
                      RepaintBoundary(
                        child: _buildCalorieRecommendationCard(
                          recommendedKcal,
                          gramsPerMeal,
                        ),
                      ),
                      const SizedBox(height: 16),
                      RepaintBoundary(child: _buildNextFeedingCard(userData)),
                      const SizedBox(height: 24),
                      _buildFeedButton(isFeeding, gramsPerMeal),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showUpdateScheduleDialog(double newGramsPerMeal) async {
    if (newGramsPerMeal <= 0) return;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Ubah Target Pakan?'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Rekomendasi pakan telah diperbarui.'),
                Text(
                  'Ubah target pakan di semua jadwal menjadi ${newGramsPerMeal.toStringAsFixed(0)} gram?',
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Ubah'),
              onPressed: () {
                _updateAllSchedules(newGramsPerMeal.round());
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _updateAllSchedules(int targetGram) {
    _dbService
        .updateAllSchedulesTargetGram(widget.userId, targetGram)
        .then((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Target pakan di jadwal berhasil diubah!'),
              backgroundColor: Colors.green,
            ),
          );
        })
        .catchError((error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengubah jadwal: $error'),
              backgroundColor: Colors.red,
            ),
          );
        });
  }

  Widget _buildFoodStockCard(double distanceCm) {
    // 7cm from sensor = Empty (0%)
    // 2cm from sensor = Full (100%)
    const double emptyDistance = 7.0;
    const double fullDistance = 2.0;
    const double range = emptyDistance - fullDistance;

    // Clamp the reading to be within our expected range
    final clampedDistance = distanceCm.clamp(fullDistance, emptyDistance);

    // Calculate how full the dispenser is. A smaller distance means more food.
    final foodLevel = emptyDistance - clampedDistance;

    // Calculate percentage
    final double foodPercentage = (range > 0) ? (foodLevel / range) : 0.0;
    final percentageValue = foodPercentage * 100;

    // Determine color based on percentage thresholds
    late Color indicatorColor;
    late Color cardBackgroundColor;
    late Color textColor;

    if (percentageValue > 20) {
      // Green for good stock
      indicatorColor = Colors.green.shade700;
      cardBackgroundColor = Colors.green.shade50;
      textColor = Colors.green.shade900;
    } else if (percentageValue > 10) {
      // Yellow for warning (20-10%)
      indicatorColor = Colors.amber.shade600;
      cardBackgroundColor = Colors.amber.shade50;
      textColor = Colors.amber.shade900;
    } else {
      // Red for critical (10-0%)
      indicatorColor = Colors.red.shade700;
      cardBackgroundColor = Colors.red.shade50;
      textColor = Colors.red.shade900;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: cardBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stok Pakan',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${percentageValue.toStringAsFixed(0)}% Tersisa',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
            RepaintBoundary(
              child: SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: foodPercentage, // Use the calculated percentage
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    indicatorColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightCard(UserData userData) {
    final weightGrams = userData.kucing.beratTerakhir;
    final weightKg = userData.kucing.beratKg;
    final isWeightZero = weightGrams == 0;
    String latestWeight = isWeightZero
        ? '-'
        : '${weightKg.toStringAsFixed(2)} kg';
    String weightStatus = isWeightZero
        ? 'Belum Ditimbang'
        : _getWeightStatus(
            weightKg: weightKg,
            ageMonths: userData.kucing.ageInMonths,
            breed: userData.kucing.breed,
            gender: userData.kucing.gender,
          );

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: isWeightZero ? Colors.amber.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berat Badan',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (isWeightZero)
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.amber.shade700,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Berat belum tercatat',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.amber.shade800,
                          ),
                        ),
                        Text(
                          'Letakkan kucing di timbangan saat makan untuk memantau kesehatannya 🐱',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    latestWeight,
                    style: GoogleFonts.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getWeightStatusColor(weightStatus),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      weightStatus,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: _getWeightStatusTextColor(weightStatus),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieRecommendationCard(double kcal, double gramsPerMeal) {
    bool hasRecommendation = kcal > 0 && gramsPerMeal > 0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: hasRecommendation ? Colors.blue.shade50 : Colors.grey.shade200,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rekomendasi Pakan Harian',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: hasRecommendation
                    ? Colors.blue.shade800
                    : Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 12),
            if (hasRecommendation)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildRecommendationItem(
                    'Kalori',
                    '${kcal.toStringAsFixed(0)} kcal',
                    Icons.local_fire_department,
                    Colors.orange,
                  ),
                  _buildRecommendationItem(
                    'Porsi Makan',
                    '${gramsPerMeal.toStringAsFixed(0)} gr',
                    Icons.restaurant,
                    Colors.green,
                  ),
                ],
              )
            else
              Text(
                'Timbang berat badan kucingmu terlebih dahulu untuk mendapatkan rekomendasi pakan.',
                style: GoogleFonts.poppins(color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        Text(label, style: GoogleFonts.poppins(color: Colors.grey.shade600)),
      ],
    );
  }

  // Helper: Menentukan age range untuk kitten berdasarkan usia dalam bulan
  String _getKittenAgeRange(int ageMonths) {
    if (ageMonths <= 2) return '1-2';
    if (ageMonths == 3) return '3';
    if (ageMonths >= 4 && ageMonths <= 6) return '4-6';
    if (ageMonths >= 7 && ageMonths <= 12) return '7-12';
    return '7-12'; // fallback
  }

  // Fungsi utama: Menentukan status berat badan berdasarkan tabel referensi
  String _getWeightStatus({
    required double weightKg,
    required int ageMonths,
    String? breed,
    String? gender,
  }) {
    // Kitten (< 12 bulan): gunakan tabel kitten
    if (ageMonths < 12) {
      final ageRange = _getKittenAgeRange(ageMonths);
      final range = kittenWeightTable[ageRange];

      if (range != null) {
        final minNormal = range['min']!;
        final maxNormal = range['max']!;

        if (weightKg < minNormal) return 'Kurus';
        if (weightKg > maxNormal) return 'Obes';
        return 'Normal';
      }
    }

    // Dewasa (>= 12 bulan): gunakan tabel dewasa
    // Fallback ke Domestik jika breed tidak ditemukan
    final actualBreed = breed ?? 'Domestik';
    final breedData =
        adultWeightTable[actualBreed] ?? adultWeightTable['Domestik']!;

    // Fallback ke Jantan jika gender null
    final actualGender = gender ?? 'Jantan';
    final range = breedData[actualGender] ?? breedData['Jantan']!;

    final minNormal = range['min']!;
    final maxNormal = range['max']!;

    if (weightKg < minNormal) return 'Kurus';
    if (weightKg > maxNormal) return 'Obes';
    return 'Normal';
  }

  Color _getWeightStatusColor(String status) {
    switch (status) {
      case 'Kurus':
        return Colors.orange.shade100;
      case 'Obes':
        return Colors.red.shade100;
      default:
        return Colors.blue.shade100;
    }
  }

  Color _getWeightStatusTextColor(String status) {
    switch (status) {
      case 'Kurus':
        return Colors.orange.shade800;
      case 'Obes':
        return Colors.red.shade800;
      default:
        return Colors.blue.shade800;
    }
  }

  Widget _buildNextFeedingCard(UserData userData) {
    String nextFeedingTime = "Belum ada jadwal";

    final jadwal = userData.kucing.jadwal;
    if (jadwal.isNotEmpty) {
      final now = TimeOfDay.now();
      String? closestTime;
      int minDiff = 24 * 60; // Max difference is 24 hours in minutes

      jadwal.forEach((key, schedule) {
        final waktu = schedule.waktu;
        try {
          final parts = waktu.split(':');
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          final scheduleMinutes = hour * 60 + minute;
          final nowMinutes = now.hour * 60 + now.minute;

          int diff = scheduleMinutes - nowMinutes;
          if (diff < 0) diff += 24 * 60; // Schedule is for the next day

          if (diff < minDiff) {
            minDiff = diff;
            closestTime = waktu;
          }
        } catch (e) {
          // Ignore invalid time format
        }
      });

      if (closestTime != null) {
        nextFeedingTime = closestTime!;
      }
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.timer, color: Colors.orange, size: 40),
        title: Text(
          'Jadwal Makan Berikutnya',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          nextFeedingTime,
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: _navigateToSchedule,
      ),
    );
  }

  Widget _buildFeedButton(bool isFeeding, double gramsPerMeal) {
    if (isFeeding) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RepaintBoundary(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.orange.shade600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Sedang Memberi Makan...',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: Icon(Icons.stop_circle, color: Colors.red.shade600),
            label: Text(
              'Stop Beri Makan',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.red.shade600,
              ),
            ),
            onPressed: _stopFeeding,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.red.shade400, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      );
    } else {
      bool canFeed = gramsPerMeal > 0;
      String buttonText = canFeed
          ? 'Beri Makan Sekarang (${gramsPerMeal.toStringAsFixed(0)} gr)'
          : 'Beri Makan Sekarang';

      return ElevatedButton.icon(
        icon: const Icon(Icons.fastfood, color: Colors.white),
        label: Text(
          buttonText,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        onPressed: canFeed ? () => _feedNow(gramsPerMeal) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange.shade600,
          disabledBackgroundColor: Colors.grey.shade400,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    // StreamBuilder handles subscription cleanup automatically
    super.dispose();
  }
}
