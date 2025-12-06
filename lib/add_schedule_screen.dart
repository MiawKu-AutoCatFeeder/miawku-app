import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';

class AddScheduleScreen extends StatefulWidget {
  final String catId;
  final Map<String, dynamic>? schedule;

  const AddScheduleScreen({super.key, required this.catId, this.schedule});

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _foodAmountController = TextEditingController();
  TimeOfDay? _selectedTime;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      _nameController.text = widget.schedule!['name'];
      _foodAmountController.text = widget.schedule!['foodAmount'].toString();
      _selectedTime = TimeOfDay(
        hour: int.parse(widget.schedule!['time'].split(':')[0]),
        minute: int.parse(widget.schedule!['time'].split(':')[1]),
      );
      _isActive = widget.schedule!['isActive'] ?? true;
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveSchedule() {
    if (_formKey.currentState!.validate()) {
      final navigator = Navigator.of(context);
      final scheduleData = {
        'name': _nameController.text,
        'time': '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
        'foodAmount': int.parse(_foodAmountController.text),
        'isActive': _isActive,
      };

      final scheduleRef = FirebaseDatabase.instance.ref('cats/${widget.catId}/schedule');

      if (widget.schedule != null) {
        // Update existing schedule
        scheduleRef.child(widget.schedule!['key']).update(scheduleData);
      } else {
        // Add new schedule
        scheduleRef.push().set(scheduleData);
      }

      navigator.pop();
    }
  }
  
  void _deleteSchedule() {
    if (widget.schedule != null) {
      final navigator = Navigator.of(context);
      FirebaseDatabase.instance
          .ref('cats/${widget.catId}/schedule/${widget.schedule!['key']}')
          .remove()
          .then((_) => navigator.pop());
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.schedule == null ? 'Tambah Jadwal' : 'Edit Jadwal', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          if (widget.schedule != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: const Text('Hapus Jadwal'),
                      content: const Text('Apakah Anda yakin ingin menghapus jadwal ini?'),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Batal'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        TextButton(
                          child: Text('Hapus', style: TextStyle(color: Colors.red)),
                          onPressed: () {
                            final navigator = Navigator.of(context);
                            _deleteSchedule();
                            navigator.pop(); // Close the dialog
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_nameController, 'Nama Jadwal', 'Cth: Sarapan Pagi'),
              const SizedBox(height: 20),
              _buildTimePicker(context),
              const SizedBox(height: 20),
              _buildTextField(_foodAmountController, 'Jumlah Pakan (gram)', 'Cth: 50', keyboardType: TextInputType.number),
              const SizedBox(height: 20),
              SwitchListTile(
                title: Text('Jadwal Aktif', style: GoogleFonts.poppins()),
                value: _isActive,
                onChanged: (bool value) {
                  setState(() {
                    _isActive = value;
                  });
                },
                activeTrackColor: Colors.green.shade200,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: WidgetStateProperty.all(_isActive ? Colors.green.shade600 : Colors.grey.shade500),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveSchedule,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, {TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Mohon isi bidang ini';
        }
        if (keyboardType == TextInputType.number && int.tryParse(value) == null) {
          return 'Mohon masukkan angka yang valid';
        }
        return null;
      },
    );
  }

  Widget _buildTimePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Waktu Pemberian Pakan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectTime(context),
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              suffixIcon: const Icon(Icons.timer_outlined),
            ),
            child: Text(
              _selectedTime == null
                  ? 'Pilih Waktu'
                  : _selectedTime!.format(context),
               style: GoogleFonts.poppins(fontSize: 16),
            ),
          ),
        ),
         if (_selectedTime == null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Wajib diisi',
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _foodAmountController.dispose();
    super.dispose();
  }
}
