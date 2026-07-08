import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:miawku/home_screen.dart';
import 'package:miawku/login_screen.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:miawku/config/default_config.dart';
import 'package:intl/intl.dart';

class CatOnboardingScreen extends StatefulWidget {
  const CatOnboardingScreen({super.key});

  @override
  State<CatOnboardingScreen> createState() => _CatOnboardingScreenState();
}

enum SterilizationStatus { belum, sudah }

enum ActivityLevel { low, normal, high }

class _CatOnboardingScreenState extends State<CatOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _foodCaloriesController = TextEditingController(text: '3500');
  DateTime? _selectedDate;
  SterilizationStatus? _sterilizationStatus;
  ActivityLevel? _activityLevel;
  String? _selectedBreed;
  String? _selectedGender;
  bool _isLoading = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final List<String> _breeds = [
    'Domestik',
    'Himalaya',
    'Maine Coon',
    'Siam',
    'Persia',
  ];

  final List<String> _genders = ['Jantan', 'Betina'];

  @override
  void dispose() {
    _nameController.dispose();
    _foodCaloriesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDate ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.green.shade700,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<bool> _showBackConfirmation() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Kembali ke Login?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Yakin ingin kembali ke halaman login? Data yang diisi akan hilang.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Tidak', style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleBackPress() async {
    final shouldGoBack = await _showBackConfirmation();
    if (shouldGoBack && mounted) {
      // Sign out user before going back to login
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _saveCatAndContinue() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon pilih tanggal lahir kucing'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_sterilizationStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon pilih status steril'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_activityLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon pilih tingkat aktivitas'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedBreed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon pilih ras kucing'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Mohon pilih jenis kelamin kucing'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      final database = FirebaseDatabase.instance.ref();

      // Fetch default_schedule from config with timeout
      final defaultSchedule = await DefaultConfig.getDefaultSchedule().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Timeout loading default schedule');
        },
      );

      // Get food calories value, default to 3500 if empty or invalid
      double foodCalories = 3500.0;
      final caloriesText = _foodCaloriesController.text.trim();
      if (caloriesText.isNotEmpty) {
        foodCalories = double.tryParse(caloriesText) ?? 3500.0;
      }

      // Save cat data to /users/{userId}/kucing (matching IoT structure)
      final catData = {
        'nama': _nameController.text.trim(),
        'birthDate': _selectedDate?.toIso8601String(),
        'sterilizationStatus': _sterilizationStatus?.toString().split('.').last,
        'activityLevel': _activityLevel?.toString().split('.').last,
        'breed': _selectedBreed,
        'gender': _selectedGender,
        'berat_terakhir': 0,
        'rfid_uid': '',
        'jadwal': defaultSchedule,
        'food_calories_per_kg': foodCalories,
      };

      debugPrint('Saving cat data for user: ${user.uid}');

      // Save to /users/{userId}/kucing with timeout
      await database
          .child('users/${user.uid}/kucing')
          .set(catData)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Timeout saving cat data');
            },
          );

      debugPrint('Cat data saved successfully');

      // Initialize device_command with timeout
      await database
          .child('users/${user.uid}/device_command')
          .set(DefaultConfig.defaultDeviceCommand)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Timeout saving device command');
            },
          );

      debugPrint('Device command saved');

      // Set dispenser capacity with timeout
      await database
          .child('users/${user.uid}/dispenser_capacity_cm')
          .set(DefaultConfig.defaultDispenserCapacityCm)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Timeout saving dispenser capacity');
            },
          );

      debugPrint('Dispenser capacity saved');

      // Mark onboarding as complete with timeout
      await database
          .child('users/${user.uid}/onboardingComplete')
          .set(true)
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Timeout marking onboarding complete');
            },
          );

      debugPrint('Onboarding marked as complete');

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selamat datang, ${_nameController.text}! 🎉'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );

      // Small delay to show success message
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen(userId: user.uid)),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackPress();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _handleBackPress,
          ),
        ),
        extendBodyBehindAppBar: true,
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.green.shade700, Colors.green.shade400],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.pets,
                              size: 50,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Kenalkan Kucingmu!',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Isi data kucing kamu untuk memulai',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Form Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nama Kucing
                          _buildLabel('Nama Kucing'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            decoration: _inputDecoration(
                              'Masukkan nama kucing',
                            ),
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Mohon isi nama kucing';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Tanggal Lahir
                          _buildLabel('Tanggal Lahir'),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _selectedDate != null
                                        ? DateFormat(
                                            'dd MMMM yyyy',
                                            'id_ID',
                                          ).format(_selectedDate!)
                                        : 'Pilih tanggal lahir',
                                    style: TextStyle(
                                      color: _selectedDate != null
                                          ? Colors.black
                                          : Colors.grey.shade600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Icon(
                                    Icons.calendar_today,
                                    color: Colors.green.shade700,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Status Steril
                          _buildLabel('Status Steril'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<SterilizationStatus>(
                            initialValue: _sterilizationStatus,
                            decoration: _inputDecoration('Pilih status steril'),
                            items: SterilizationStatus.values.map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status == SterilizationStatus.sudah
                                      ? 'Sudah Steril'
                                      : 'Belum Steril',
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _sterilizationStatus = value;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Tingkat Aktivitas
                          _buildLabel('Tingkat Aktivitas'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<ActivityLevel>(
                            initialValue: _activityLevel,
                            decoration: _inputDecoration(
                              'Pilih tingkat aktivitas',
                            ),
                            items: ActivityLevel.values.map((level) {
                              String label;
                              switch (level) {
                                case ActivityLevel.low:
                                  label = 'Low (Tidur terus/Indoor)';
                                  break;
                                case ActivityLevel.normal:
                                  label = 'Normal (Main sesekali)';
                                  break;
                                case ActivityLevel.high:
                                  label = 'High (Aktif/Outdoor)';
                                  break;
                              }
                              return DropdownMenuItem(
                                value: level,
                                child: Text(label),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _activityLevel = value;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Ras Kucing
                          _buildLabel('Ras Kucing'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedBreed,
                            decoration: _inputDecoration('Pilih ras kucing'),
                            items: _breeds.map((breed) {
                              return DropdownMenuItem(
                                value: breed,
                                child: Text(breed),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedBreed = value;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Jenis Kelamin
                          _buildLabel('Jenis Kelamin'),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedGender,
                            decoration: _inputDecoration('Pilih jenis kelamin'),
                            items: _genders.map((gender) {
                              return DropdownMenuItem(
                                value: gender,
                                child: Text(gender),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedGender = value;
                              });
                            },
                          ),
                          const SizedBox(height: 20),

                          // Kalori Produk Pakan (opsional)
                          _buildLabel('Kalori Produk Pakan (kcal/kg)'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _foodCaloriesController,
                            decoration: _inputDecoration('Contoh: 3500')
                                .copyWith(
                                  helperText:
                                      'Default: 3500 kcal/kg (opsional)',
                                  helperStyle: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                            textInputAction: TextInputAction.done,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d{0,2}'),
                              ),
                            ],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null; // Optional field
                              }
                              final number = double.tryParse(value.trim());
                              if (number == null || number <= 0) {
                                return 'Masukkan angka valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading
                                  ? null
                                  : _saveCatAndContinue,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade700,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                disabledBackgroundColor: Colors.green.shade300,
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Lanjutkan',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ), // Container closing
      ), // Scaffold closing
    ); // PopScope closing
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade700,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.green.shade700, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
