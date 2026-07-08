import 'package:flutter/material.dart';
import 'package:miawku/services/database_service.dart';
import 'package:miawku/models/schedule.dart';
import 'package:miawku/utils/app_styles.dart';

class AddScheduleScreen extends StatefulWidget {
  final String userId;
  final String? scheduleKey;
  final Schedule? schedule;

  const AddScheduleScreen({
    super.key,
    required this.userId,
    this.scheduleKey,
    this.schedule,
  });

  @override
  State<AddScheduleScreen> createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  final _foodAmountController = TextEditingController();
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    if (widget.schedule != null) {
      _foodAmountController.text = widget.schedule!.targetGram.toString();
      final waktu = widget.schedule!.waktu;
      try {
        final parts = waktu.split(':');
        if (parts.length >= 2) {
          _selectedTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      } catch (e) {
        _selectedTime = const TimeOfDay(hour: 12, minute: 0);
      }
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

  void _saveSchedule() async {
    if (_formKey.currentState!.validate() && _selectedTime != null) {
      try {
        final scheduleData = Schedule(
          key: widget.scheduleKey,
          waktu:
              '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
          targetGram: int.parse(_foodAmountController.text),
          lastExecutedDate: widget.schedule?.lastExecutedDate,
        );

        final scheduleKey =
            widget.scheduleKey ??
            'jadwal_${DateTime.now().millisecondsSinceEpoch}';

        await _dbService.setSchedule(widget.userId, scheduleKey, scheduleData);

        if (!mounted) return;
        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan jadwal: $e')));
      }
    }
  }

  void _deleteSchedule() async {
    if (widget.scheduleKey != null) {
      try {
        await _dbService.deleteSchedule(widget.userId, widget.scheduleKey!);
        if (!mounted) return;
        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus jadwal: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.schedule == null ? 'Tambah Jadwal' : 'Edit Jadwal',
          style: AppStyles.heading18Bold,
        ),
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
                      content: const Text(
                        'Apakah Anda yakin ingin menghapus jadwal ini?',
                      ),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Batal'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        TextButton(
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          ),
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
              _buildTimePicker(context),
              const SizedBox(height: 20),
              _buildTextField(
                _foodAmountController,
                'Jumlah Pakan (gram)',
                'Contoh: 50',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppStyles.greenPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppStyles.radius20,
                  ),
                ),
                child: Text('Simpan', style: AppStyles.heading16SemiBoldWhite),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
    TextInputType? keyboardType,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: AppStyles.radius12),
      ),
      validator: (value) {
        if (!isRequired) return null;
        if (value == null || value.isEmpty) {
          return 'Mohon isi bidang ini';
        }
        if (keyboardType == TextInputType.number) {
          final parsed = int.tryParse(value);
          if (parsed == null) {
            return 'Mohon masukkan angka yang valid';
          }
          if (parsed <= 0) {
            return 'Jumlah pakan harus lebih dari 0';
          }
        }
        return null;
      },
    );
  }

  Widget _buildTimePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Waktu Pemberian Pakan',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectTime(context),
          child: InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: AppStyles.radius12),
              suffixIcon: const Icon(Icons.timer_outlined),
            ),
            child: Text(
              _selectedTime == null
                  ? 'Pilih Waktu'
                  : _selectedTime!.format(context),
              style: AppStyles.body16,
            ),
          ),
        ),
        if (_selectedTime == null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Wajib diisi',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _foodAmountController.dispose();
    super.dispose();
  }
}
