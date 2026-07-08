import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:miawku/services/database_service.dart';
import 'package:miawku/models/feeding_history.dart';
import 'package:miawku/utils/app_styles.dart';

class HistoryScreen extends StatefulWidget {
  final String userId;

  const HistoryScreen({super.key, required this.userId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Riwayat Pemberian Pakan', style: AppStyles.heading18Bold),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<List<FeedingHistory>>(
        stream: _dbService.getFeedingHistoryStream(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Memuat riwayat...',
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

          final feedingHistory = snapshot.data ?? [];

          if (feedingHistory.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 20),
                  Text(
                    'Belum ada riwayat',
                    style: AppStyles.heading18Bold.copyWith(
                      color: AppStyles.greyText,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: feedingHistory.length,
            addAutomaticKeepAlives: true,
            cacheExtent: 100,
            itemBuilder: (context, index) {
              final item = feedingHistory[index];
              return RepaintBoundary(
                key: ValueKey(item.timestampUnix),
                child: _buildHistoryCard(item),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(FeedingHistory historyItem) {
    // Parse timestamp from IoT format
    final timestampReadable = historyItem.timestampReadable;
    String formattedDate = timestampReadable;
    String formattedTime = '';

    if (timestampReadable.isNotEmpty) {
      try {
        final dateTime = DateFormat(
          'yyyy-MM-dd HH:mm:ss',
        ).parse(timestampReadable);
        formattedDate = DateFormat('EEEE, d MMMM y', 'id_ID').format(dateTime);
        formattedTime = DateFormat('HH:mm').format(dateTime);
      } catch (e) {
        // Use raw string if parsing fails
      }
    }

    // Get values from IoT format (in grams)
    final catWeightKg = historyItem.catWeightKg;
    final actualGram = historyItem.actualGram;
    final targetGram = historyItem.targetGram;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: AppStyles.radius15),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$formattedDate${formattedTime.isNotEmpty ? ' - $formattedTime' : ''}',
              style: AppStyles.body12Medium.copyWith(color: AppStyles.greyText),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoChip(
                  Icons.monitor_weight_outlined,
                  '${catWeightKg.toStringAsFixed(2)} kg',
                  Colors.blue,
                ),
                _buildInfoChip(
                  Icons.restaurant_menu,
                  '${actualGram.toStringAsFixed(0)} gr',
                  Colors.orange,
                ),
              ],
            ),
            if (targetGram > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Target: ${targetGram.toStringAsFixed(0)} gr',
                style: AppStyles.body12.copyWith(color: AppStyles.greyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Text(text, style: AppStyles.heading18Bold),
      ],
    );
  }
}
