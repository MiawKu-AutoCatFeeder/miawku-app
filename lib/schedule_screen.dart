import 'package:flutter/material.dart';
import 'package:miawku/add_schedule_screen.dart';
import 'package:miawku/config/default_config.dart';
import 'package:miawku/services/database_service.dart';
import 'package:miawku/models/schedule.dart';
import 'package:miawku/utils/app_styles.dart';

class ScheduleScreen extends StatefulWidget {
  final String userId;
  const ScheduleScreen({super.key, required this.userId});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final DatabaseService _dbService = DatabaseService();

  void _editSchedule(Schedule schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddScheduleScreen(
          userId: widget.userId,
          scheduleKey: schedule.key,
          schedule: schedule,
        ),
      ),
    );
  }

  IconData _getIconForSchedule(String waktu) {
    final parts = waktu.split(':');
    if (parts.isNotEmpty) {
      final hour = int.tryParse(parts[0]) ?? 12;
      if (hour >= 5 && hour < 10) return Icons.wb_sunny_outlined;
      if (hour >= 10 && hour < 15) return Icons.wb_sunny;
      if (hour >= 15 && hour < 18) return Icons.brightness_6_outlined;
      return Icons.nights_stay_outlined;
    }
    return Icons.timer_outlined;
  }

  String _getScheduleName(String key, String waktu) {
    final parts = waktu.split(':');
    if (parts.isNotEmpty) {
      final hour = int.tryParse(parts[0]) ?? 12;
      if (hour >= 5 && hour < 10) return 'Sarapan Pagi';
      if (hour >= 10 && hour < 15) return 'Makan Siang';
      if (hour >= 15 && hour < 18) return 'Makan Sore';
      return 'Makan Malam';
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal Makan', style: AppStyles.heading18Bold),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<Map<String, Schedule>>(
        stream: _dbService.getSchedulesStream(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat jadwal...',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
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
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final schedulesMap = snapshot.data ?? {};
          final schedules = schedulesMap.values.toList();

          // Sort schedules by waktu (time)
          schedules.sort((a, b) => a.waktu.compareTo(b.waktu));

          if (schedules.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Belum ada jadwal',
                    style: AppStyles.heading18Bold.copyWith(
                      color: AppStyles.greyText,
                    ),
                  ),
                  Text(
                    'Yuk, tambahkan jadwal makan kucingmu!',
                    style: AppStyles.body14.copyWith(
                      color: AppStyles.greyMedium,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: schedules.length,
            addAutomaticKeepAlives: true,
            cacheExtent: 100,
            itemBuilder: (context, index) {
              final schedule = schedules[index];
              return RepaintBoundary(
                key: ValueKey(schedule.key),
                child: _buildScheduleCard(schedule),
              );
            },
          );
        },
      ),
      floatingActionButton: StreamBuilder<Map<String, Schedule>>(
        stream: _dbService.getSchedulesStream(widget.userId),
        builder: (context, snapshot) {
          final scheduleCount = snapshot.data?.length ?? 0;
          if (scheduleCount >= DefaultConfig.maxScheduleSlots) {
            return const SizedBox.shrink();
          }
          return FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddScheduleScreen(userId: widget.userId),
                ),
              );
            },
            backgroundColor: AppStyles.orangeDark,
            child: const Icon(Icons.add, color: Colors.white),
          );
        },
      ),
    );
  }

  Widget _buildScheduleCard(Schedule schedule) {
    final waktu = schedule.waktu;
    final targetGram = schedule.targetGram;
    final lastExecuted = schedule.lastExecutedDate ?? 'Belum pernah';
    final scheduleName = _getScheduleName(schedule.key ?? '', waktu);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: AppStyles.radius15,
        side: BorderSide(color: AppStyles.greenBorder, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  _getIconForSchedule(waktu),
                  color: AppStyles.greenPrimary,
                  size: 30,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(scheduleName, style: AppStyles.heading18Bold),
                ),
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: AppStyles.greyText),
                  onPressed: () => _editSchedule(schedule),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(Icons.timer_outlined, waktu),
                _buildInfoChip(
                  Icons.restaurant_menu_outlined,
                  '$targetGram gram',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Terakhir: $lastExecuted',
              style: AppStyles.body12.copyWith(color: AppStyles.greyText),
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
        color: AppStyles.greyBgDark,
        borderRadius: AppStyles.radius20,
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppStyles.greyDark),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppStyles.body14.copyWith(
              fontWeight: FontWeight.w500,
              color: AppStyles.greyDark,
            ),
          ),
        ],
      ),
    );
  }
}
