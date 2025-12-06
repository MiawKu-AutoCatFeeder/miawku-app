import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/home_screen.dart';
import 'package:firebase_database/firebase_database.dart';

class AddCatScreen extends StatefulWidget {
  const AddCatScreen({super.key});

  @override
  State<AddCatScreen> createState() => _AddCatScreenState();
}

enum SterilizationStatus { belum, sudah }
enum ActivityLevel { low, normal, high }

class _AddCatScreenState extends State<AddCatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  DateTime? _selectedDate;
  SterilizationStatus? _sterilizationStatus;
  ActivityLevel? _activityLevel;
  String? _selectedBreed;
  final List<String> _breeds = ['Domestik', 'Himalaya', 'Maine coon', 'Siam', 'Persia'];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<String> _saveCatData() async {
    final database = FirebaseDatabase.instance.ref();
    final catData = {
      'name': _nameController.text,
      'birthDate': _selectedDate?.toIso8601String(),
      'sterilizationStatus': _sterilizationStatus?.toString().split('.').last,
      'activityLevel': _activityLevel?.toString().split('.').last,
      'breed': _selectedBreed,
    };
    final newCatRef = database.child('cats').push();
    await newCatRef.set(catData);
    return newCatRef.key!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Kucing', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.green.shade700,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(_nameController, 'Nama Kucing'),
              const SizedBox(height: 20),
              _buildDatePicker(context),
              const SizedBox(height: 20),
              _buildDropdown<SterilizationStatus>(
                value: _sterilizationStatus,
                hint: 'Status Steril',
                items: SterilizationStatus.values,
                onChanged: (value) => setState(() => _sterilizationStatus = value),
                itemToString: (item) => item.toString().split('.').last,
              ),
              const SizedBox(height: 20),
              _buildDropdown<ActivityLevel>(
                value: _activityLevel,
                hint: 'Tingkat Aktivitas',
                items: ActivityLevel.values,
                onChanged: (value) => setState(() => _activityLevel = value),
                itemToString: (item) => item.toString().split('.').last,
              ),
              const SizedBox(height: 8),
              const Text(
                'Low (Kerjaan tidur doang/Indoor).\nNormal (Main sesekali).\nHigh (Suka lari-lari/Outdoor).',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),
              _buildDropdown<String>(
                value: _selectedBreed,
                hint: 'Ras Kucing',
                items: _breeds,
                onChanged: (value) => setState(() => _selectedBreed = value),
                itemToString: (item) => item,
              ),
              const SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final navigator = Navigator.of(context);
                      final newCatId = await _saveCatData();
                      if (!mounted) return;
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => HomeScreen(catId: newCatId)),
                        (route) => false,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(
                    'Simpan',
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Mohon isi bidang ini';
        }
        return null;
      },
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tanggal Lahir', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectDate(context),
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(
              _selectedDate == null
                  ? 'Pilih Tanggal'
                  : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({T? value, required String hint, required List<T> items, required void Function(T?) onChanged, required String Function(T) itemToString}) {
  return DropdownButtonFormField<T>(
    initialValue: value,
    decoration: InputDecoration(
      labelText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    hint: Text(hint),
    isExpanded: true,
    items: items.map<DropdownMenuItem<T>>((T item) {
      return DropdownMenuItem<T>(
        value: item,
        child: Text(itemToString(item)),
      );
    }).toList(),
    onChanged: onChanged,
    validator: (value) {
        if (value == null) {
          return 'Mohon pilih salah satu';
        }
        return null;
      },
  );
}

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
