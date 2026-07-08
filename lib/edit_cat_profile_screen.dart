import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:miawku/utils/app_styles.dart';

class EditCatProfileScreen extends StatefulWidget {
  final String userId;
  final Map<String, dynamic> catData;

  const EditCatProfileScreen({
    super.key,
    required this.userId,
    required this.catData,
  });

  @override
  State<EditCatProfileScreen> createState() => _EditCatProfileScreenState();
}

enum SterilizationStatus { belum, sudah }

enum ActivityLevel { low, normal, high }

class _EditCatProfileScreenState extends State<EditCatProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  // Controllers
  late TextEditingController _nameController;
  late TextEditingController _foodCaloriesController;

  // State variables
  DateTime? _selectedDate;
  SterilizationStatus? _sterilizationStatus;
  ActivityLevel? _activityLevel;
  String? _selectedBreed;
  String? _selectedGender;

  // Loading state
  final ValueNotifier<bool> _isLoading = ValueNotifier(false);

  // FocusNodes & Keys for Auto-Scroll
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _caloriesFocusNode = FocusNode();
  final GlobalKey _nameFieldKey = GlobalKey();
  final GlobalKey _caloriesFieldKey = GlobalKey();

  // Dropdown Items (Initialized once)
  late final List<DropdownMenuItem<SterilizationStatus>> _sterilItems;
  late final List<DropdownMenuItem<ActivityLevel>> _activityItems;
  late final List<DropdownMenuItem<String>> _breedItems;
  late final List<DropdownMenuItem<String>> _genderItems;

  // Input Decorations
  late final InputDecoration _nameDecoration;
  late final InputDecoration _sterilDecoration;
  late final InputDecoration _activityDecoration;
  late final InputDecoration _breedDecoration;
  late final InputDecoration _genderDecoration;
  late final InputDecoration _caloriesDecoration;

  // Styles & Formatters
  static final TextStyle _labelStyle = AppStyles.formLabel.copyWith(
    color: AppStyles.greyDark,
  );

  static final _caloriesFormatter = FilteringTextInputFormatter.allow(
    RegExp(r'^\d*\.?\d{0,2}'),
  );

  static const List<String> _breeds = [
    'Domestik',
    'Himalaya',
    'Maine Coon',
    'Siam',
    'Persia',
  ];

  static const List<String> _genders = ['Jantan', 'Betina'];

  @override
  void initState() {
    super.initState();
    // Inisialisasi data form
    _initializeFormData();
    _buildDropdownItems();
    _buildDecorations();

    // Listener untuk auto-scroll saat field difokuskan
    _nameFocusNode.addListener(
      () => _scrollToField(_nameFocusNode, _nameFieldKey),
    );
    _caloriesFocusNode.addListener(
      () => _scrollToField(_caloriesFocusNode, _caloriesFieldKey),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _foodCaloriesController.dispose();
    _isLoading.dispose();
    _nameFocusNode.dispose();
    _caloriesFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Fungsi ajaib buat scroll otomatis ke field yang lagi diketik
  void _scrollToField(FocusNode node, GlobalKey key) {
    if (node.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final context = key.currentContext;
        if (context == null) return;
        Scrollable.ensureVisible(
          context,
          alignment: 0.5,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void _buildDecorations() {
    _nameDecoration = AppStyles.inputDecoration('Masukkan nama kucing');
    _sterilDecoration = AppStyles.inputDecoration('Pilih status steril');
    _activityDecoration = AppStyles.inputDecoration('Pilih tingkat aktivitas');
    _breedDecoration = AppStyles.inputDecoration('Pilih ras kucing');
    _genderDecoration = AppStyles.inputDecoration('Pilih jenis kelamin');
    _caloriesDecoration = AppStyles.inputDecoration('Contoh: 3500').copyWith(
      helperText: 'Default: 3500 kcal/kg (opsional)',
      helperStyle: TextStyle(fontSize: 12, color: AppStyles.greyText),
    );
  }

  void _buildDropdownItems() {
    _sterilItems = SterilizationStatus.values.map((status) {
      return DropdownMenuItem(
        value: status,
        child: Text(
          status == SterilizationStatus.sudah ? 'Sudah Steril' : 'Belum Steril',
          style: AppStyles.body14,
        ),
      );
    }).toList();

    _activityItems = ActivityLevel.values.map((level) {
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
        child: Text(label, style: AppStyles.body14),
      );
    }).toList();

    _breedItems = _breeds.map((breed) {
      return DropdownMenuItem(
        value: breed,
        child: Text(breed, style: AppStyles.body14),
      );
    }).toList();

    _genderItems = _genders.map((gender) {
      return DropdownMenuItem(
        value: gender,
        child: Text(gender, style: AppStyles.body14),
      );
    }).toList();
  }

  void _initializeFormData() {
    _nameController = TextEditingController(
      text: widget.catData['nama']?.toString() ?? '',
    );

    final foodCals = widget.catData['food_calories_per_kg'];
    _foodCaloriesController = TextEditingController(
      text: (foodCals ?? 3500.0).toString(),
    );

    if (widget.catData['birthDate'] != null) {
      try {
        _selectedDate = DateTime.parse(widget.catData['birthDate'].toString());
      } catch (e) {
        _selectedDate = null;
      }
    }

    final sterilStatus = widget.catData['sterilizationStatus']?.toString();
    if (sterilStatus == 'sudah') {
      _sterilizationStatus = SterilizationStatus.sudah;
    } else if (sterilStatus == 'belum') {
      _sterilizationStatus = SterilizationStatus.belum;
    }

    final actLevel = widget.catData['activityLevel']?.toString();
    if (actLevel == 'low') {
      _activityLevel = ActivityLevel.low;
    } else if (actLevel == 'normal') {
      _activityLevel = ActivityLevel.normal;
    } else if (actLevel == 'high') {
      _activityLevel = ActivityLevel.high;
    }

    _selectedBreed = widget.catData['breed']?.toString();
    _selectedGender = widget.catData['gender']?.toString();
  }

  Future<void> _selectDate(BuildContext context) async {
    // Tutup keyboard dulu biar ga ganggu date picker
    FocusManager.instance.primaryFocus?.unfocus();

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
              primary: AppStyles.greenPrimary,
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

  Future<void> _saveChanges() async {
    // 1. Tutup keyboard
    FocusManager.instance.primaryFocus?.unfocus();

    // 2. Delay sebentar biar animasi keyboard selesai (PENTING BUAT MENGHINDARI LAG)
    await Future.delayed(const Duration(milliseconds: 300));

    if (!_formKey.currentState!.validate()) return;

    // Validasi manual
    if (_selectedDate == null ||
        _sterilizationStatus == null ||
        _activityLevel == null ||
        _selectedBreed == null ||
        _selectedGender == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mohon lengkapi semua data profil'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    _isLoading.value = true;

    try {
      final database = FirebaseDatabase.instance.ref();

      double foodCalories = 3500.0;
      final caloriesText = _foodCaloriesController.text.trim();
      if (caloriesText.isNotEmpty) {
        foodCalories = double.tryParse(caloriesText) ?? 3500.0;
      }

      final updates = {
        'nama': _nameController.text.trim(),
        'birthDate': _selectedDate?.toIso8601String(),
        'sterilizationStatus': _sterilizationStatus?.toString().split('.').last,
        'activityLevel': _activityLevel?.toString().split('.').last,
        'breed': _selectedBreed,
        'gender': _selectedGender,
        'food_calories_per_kg': foodCalories,
      };

      await database.child('users/${widget.userId}/kucing').update(updates);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil kucing berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        _isLoading.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ini kuncinya: Biarkan Scaffold yang ngatur padding saat keyboard muncul
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          'Edit Profil Kucing',
          style: AppStyles.heading18Bold.copyWith(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: AppStyles.greenPrimary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(24),
          // Menggunakan RepaintBoundary untuk optimasi rendering saat ngetik
          child: RepaintBoundary(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Kucing
                  Text('Nama Kucing', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: _nameFieldKey,
                    focusNode: _nameFocusNode,
                    controller: _nameController,
                    decoration: _nameDecoration,
                    style: AppStyles.body14,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'Mohon isi nama kucing'
                        : null,
                  ),
                  const SizedBox(height: 20),

                  // Tanggal Lahir
                  Text('Tanggal Lahir', style: _labelStyle),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppStyles.greyBorder),
                        borderRadius: AppStyles.radius12,
                        color: AppStyles.greyBg,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedDate != null
                                ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                : 'Pilih tanggal lahir',
                            style: TextStyle(
                              color: _selectedDate != null
                                  ? Colors.black
                                  : AppStyles.greyText,
                              fontSize: 16,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today,
                            color: AppStyles.greenPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Status Steril
                  Text('Status Steril', style: _labelStyle),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<SterilizationStatus>(
                    initialValue: _sterilizationStatus,
                    decoration: _sterilDecoration,
                    items: _sterilItems,
                    onChanged: (value) =>
                        setState(() => _sterilizationStatus = value),
                  ),
                  const SizedBox(height: 20),

                  // Tingkat Aktivitas
                  Text('Tingkat Aktivitas', style: _labelStyle),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ActivityLevel>(
                    initialValue: _activityLevel,
                    decoration: _activityDecoration,
                    items: _activityItems,
                    onChanged: (value) =>
                        setState(() => _activityLevel = value),
                  ),
                  const SizedBox(height: 20),

                  // Ras Kucing
                  Text('Ras Kucing', style: _labelStyle),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedBreed,
                    decoration: _breedDecoration,
                    items: _breedItems,
                    onChanged: (value) =>
                        setState(() => _selectedBreed = value),
                  ),
                  const SizedBox(height: 20),

                  // Jenis Kelamin
                  Text('Jenis Kelamin', style: _labelStyle),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedGender,
                    decoration: _genderDecoration,
                    items: _genderItems,
                    onChanged: (value) =>
                        setState(() => _selectedGender = value),
                  ),
                  const SizedBox(height: 20),

                  // Kalori Produk Pakan
                  Text('Kalori Produk Pakan (kcal/kg)', style: _labelStyle),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: _caloriesFieldKey,
                    focusNode: _caloriesFocusNode,
                    controller: _foodCaloriesController,
                    decoration: _caloriesDecoration,
                    style: AppStyles.body14,
                    textInputAction: TextInputAction.done,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [_caloriesFormatter],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final number = double.tryParse(value.trim());
                      if (number == null || number <= 0) {
                        return 'Masukkan angka valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _isLoading,
                      builder: (context, loading, _) {
                        return ElevatedButton(
                          onPressed: loading ? null : _saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppStyles.greenPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppStyles.radius12,
                            ),
                          ),
                          child: loading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Simpan Perubahan',
                                  style: AppStyles.heading16SemiBoldWhite,
                                ),
                        );
                      },
                    ),
                  ),
                  // Tambahan padding bawah agar tidak terlalu mepet saat scroll mentok
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
