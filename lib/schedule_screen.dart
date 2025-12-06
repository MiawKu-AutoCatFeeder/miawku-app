import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/add_schedule_screen.dart';

class ScheduleScreen extends StatefulWidget {
  final String catId;
  const ScheduleScreen({super.key, required this.catId});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late final DatabaseReference _scheduleRef;
  StreamSubscription<DatabaseEvent>? _scheduleSubscription;
  List<Map<String, dynamic>> _schedules = [];

  @override
  void initState() {
    super.initState();
    _scheduleRef = FirebaseDatabase.instance.ref('cats/${widget.catId}/schedule');
    _scheduleSubscription = _scheduleRef.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        final List<Map<String, dynamic>> loadedSchedules = [];
        data.forEach((key, value) {
          loadedSchedules.add({
            'key': key,
            ...Map<String, dynamic>.from(value as Map),
          });
        });
        // Sort schedules by time
        loadedSchedules.sort((a, b) => (a['time'] as String).compareTo(b['time']));
        setState(() {
          _schedules = loadedSchedules;
        });
      } else {
        setState(() {
          _schedules = [];
        });
      }
    });
  }

  void _toggleSchedule(String key, bool isActive) {
    _scheduleRef.child(key).update({'isActive': isActive});
  }

  void _editSchedule(Map<String, dynamic> schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleScreen(
          catId: widget.catId,
          schedule: schedule,
        ),
      ),
    );
  }

  IconData _getIconForSchedule(String scheduleName) {
    final name = scheduleName.toLowerCase();
    if (name.contains('pagi') || name.contains('sarapan')) {
      return Icons.wb_sunny_outlined;
    } else if (name.contains('siang')) {
      return Icons.wb_sunny;
    } else if (name.contains('sore')) {
      return Icons.brightness_6_outlined;
    } else if (name.contains('malam')) {
      return Icons.nights_stay_outlined;
    }
    return Icons.timer_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal Makan', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 1,
      ),
      body: _schedules.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  Text(
                    'Belum ada jadwal',
                    style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Yuk, tambahkan jadwal makan kucingmu!',
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _schedules.length,
              itemBuilder: (context, index) {
                final schedule = _schedules[index];
                return _buildScheduleCard(schedule);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddScheduleScreen(catId: widget.catId),
            ),
          );
        },
        backgroundColor: Colors.orange.shade700,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule) {
    final bool isActive = schedule['isActive'] ?? false;
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: isActive ? Colors.green.shade300 : Colors.grey.shade300,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(_getIconForSchedule(schedule['name']), color: isActive ? Colors.green.shade700 : Colors.grey, size: 30),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    schedule['name'],
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Switch(
                  value: isActive,
                  onChanged: (value) => _toggleSchedule(schedule['key'], value),
                  activeTrackColor: Colors.green.shade200,
                  inactiveTrackColor: Colors.grey.shade300,
                  thumbColor: WidgetStateProperty.all(isActive ? Colors.green.shade600 : Colors.grey.shade500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(Icons.timer_outlined, schedule['time']),
                _buildInfoChip(Icons.restaurant_menu_outlined, '${schedule['foodAmount']} gram'),
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: Colors.grey.shade600),
                  onPressed: () => _editSchedule(schedule),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade700),
          const SizedBox(width: 8),
          Text(
            text,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scheduleSubscription?.cancel();
    super.dispose();
  }
}
